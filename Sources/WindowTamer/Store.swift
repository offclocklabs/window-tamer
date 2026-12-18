import Foundation
import Combine
import AppKit
import ApplicationServices

private struct WindowTamerDocument: Codable {
    var version: Int = 4
    var selectedWorkspaceId: UUID?
    var workspaces: [Workspace] = []
    var apps: [AppDefinition] = []
}

enum AppEditorMode: Equatable {
    case new(addToWorkspace: Bool)
    case edit(UUID)
}

/// Navigation stack of the floating management window. The whole setup and
/// panel editing flow happens in-window (no full-screen modal overlays).
enum ManagementPage: Equatable {
    case setups
    case setup(UUID)
    case pane(UUID)
    case apps
    case appEditor(AppEditorMode)
}

final class WindowTamerStore: ObservableObject {
    @Published var workspaces: [Workspace] = []
    @Published var selectedWorkspaceId: UUID = UUID()
    @Published var apps: [AppDefinition] = []
    @Published var selectedPaneId: UUID?
    @Published var managementPage: ManagementPage = .setups
    @Published var sidebarVisible: Bool = true
    /// Runtime state (not persisted): current physical displays, whether the
    /// assigned setups are actively tiling, and Accessibility permission.
    @Published var screens: [DisplayInfo] = []
    @Published var isRunning: Bool = false
    @Published var accessibilityTrusted: Bool = AXIsProcessTrusted()

    let configURL: URL
    private var saveWorkItem: DispatchWorkItem?
    /// Called when a pane disappears or changes what it runs, so hidden
    /// external app windows can be given back.
    var onPaneRemoved: ((UUID) -> Void)?

    init(configURL: URL? = nil) {
        if let configURL {
            self.configURL = configURL
        } else if let env = ProcessInfo.processInfo.environment["WINDOW_TAMER_CONFIG"], !env.isEmpty {
            self.configURL = URL(fileURLWithPath: (env as NSString).expandingTildeInPath)
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
            self.configURL = base.appendingPathComponent("Window Tamer", isDirectory: true)
                .appendingPathComponent("workspaces.json")
        }
        load()
    }

    // MARK: - Persistence

    private func load() {
        // Version 1 was the external-window prototype (it moved real app
        // windows around). Keep a backup, then start with a clean, empty
        // organization instead of resurrecting panes that touched other apps.
        var rawVersion: Int?
        var legacy = false
        if let data = try? Data(contentsOf: configURL),
           let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let version = object["version"] as? Int {
            rawVersion = version
            legacy = version < 2
        }

        var needsSave = false
        if !legacy,
           let data = try? Data(contentsOf: configURL),
           let document = try? JSONDecoder().decode(WindowTamerDocument.self, from: data),
           !document.workspaces.isEmpty {
            workspaces = document.workspaces
            apps = document.apps
            selectedWorkspaceId = document.selectedWorkspaceId.flatMap { id in
                workspaces.first(where: { $0.id == id })?.id
            } ?? workspaces[0].id
            if (rawVersion ?? document.version) < 3 {
                seedDefaultAppsIfMissing()
                needsSave = true
            }
            if (rawVersion ?? document.version) < 4 {
                needsSave = true
            }
        } else {
            if legacy {
                backupLegacyConfig()
            }
            workspaces = [WindowTamerStore.defaultWorkspace()]
            apps = WindowTamerStore.defaultApps()
            selectedWorkspaceId = workspaces[0].id
            if legacy { needsSave = true }
        }

        if apps.isEmpty {
            apps = WindowTamerStore.defaultApps()
            needsSave = true
        }

        selectedPaneId = workspaces.first(where: { $0.id == selectedWorkspaceId })?.root.firstPaneLeafId()
        if needsSave {
            saveNow()
        } else {
            scheduleSave(delay: 0.1)
        }
    }

    private func seedDefaultAppsIfMissing() {
        for app in WindowTamerStore.defaultApps() {
            let exists = apps.contains { existing in
                if app.kind == .app {
                    return existing.kind == .app && existing.bundleId == app.bundleId
                }
                return existing.kind == app.kind && existing.name == app.name
            }
            if !exists {
                apps.append(app)
            }
        }
    }

    private func backupLegacyConfig() {
        let backup = configURL.deletingLastPathComponent()
            .appendingPathComponent("workspaces.v1.backup.json")
        do {
            if FileManager.default.fileExists(atPath: configURL.path),
               !FileManager.default.fileExists(atPath: backup.path) {
                try FileManager.default.copyItem(at: configURL, to: backup)
            }
        } catch {
            NSLog("WindowTamer: could not back up old config: \(error)")
        }
    }

    private func scheduleSave(delay: TimeInterval = 0.35) {
        saveWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in self?.saveNow() }
        saveWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    func saveNow() {
        saveWorkItem?.cancel()
        saveWorkItem = nil
        let document = WindowTamerDocument(version: 4,
                                         selectedWorkspaceId: selectedWorkspaceId,
                                         workspaces: workspaces,
                                         apps: apps)
        do {
            let dir = configURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(document)
            try data.write(to: configURL, options: .atomic)
        } catch {
            NSLog("WindowTamer: could not save workspaces: \(error)")
        }
    }

    private func changed(persist: Bool = true) {
        objectWillChange.send()
        if persist { scheduleSave() }
    }

    static func defaultWorkspace() -> Workspace {
        Workspace(name: "Setup 1", root: .empty())
    }

    static func defaultApps() -> [AppDefinition] {
        var result: [AppDefinition] = [
            AppDefinition(name: "Terminal", kind: .terminal)
        ]
        for path in ["/System/Applications/Calculator.app",
                     "/System/Applications/TextEdit.app"] {
            if let app = InstalledApp.info(at: path) {
                result.append(AppDefinition(name: app.name,
                                            kind: .app,
                                            bundleId: app.bundleId,
                                            appPath: app.path))
            }
        }
        return result
    }

    // MARK: - Displays / setups per screen

    func updateScreens(_ list: [DisplayInfo]) {
        guard screens != list else { return }
        screens = list
    }

    func workspace(for display: DisplayInfo) -> Workspace? {
        if let direct = workspaces.first(where: { $0.displayUUID == display.id }) {
            return direct
        }
        return workspaces.first(where: {
            $0.displayUUID == nil && $0.displayName == display.name
        })
    }

    func screen(for workspace: Workspace) -> DisplayInfo? {
        if let uuid = workspace.displayUUID,
           let match = screens.first(where: { $0.id == uuid }) {
            return match
        }
        if let name = workspace.displayName {
            return screens.first(where: { $0.name == name })
        }
        return nil
    }

    /// Assigns one setup to one display. Clears the previous setup on that
    /// display and any previous display of that setup, so the mapping stays
    /// one-to-one.
    func assignWorkspace(_ workspaceId: UUID?, to display: DisplayInfo?) {
        guard let display else {
            if let workspaceId, let index = workspaces.firstIndex(where: { $0.id == workspaceId }) {
                workspaces[index].displayUUID = nil
                workspaces[index].displayName = nil
                changed()
            }
            return
        }
        for index in workspaces.indices {
            if workspaces[index].id == workspaceId {
                continue
            }
            if workspaces[index].displayUUID == display.id ||
                (workspaces[index].displayUUID == nil && workspaces[index].displayName == display.name) {
                workspaces[index].displayUUID = nil
                workspaces[index].displayName = nil
            }
        }
        guard let workspaceId, let index = workspaces.firstIndex(where: { $0.id == workspaceId }) else {
            changed()
            return
        }
        workspaces[index].displayUUID = display.id
        workspaces[index].displayName = display.name
        changed()
    }

    func requestAccessibility() {
        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
        accessibilityTrusted = AXIsProcessTrusted()
    }

    func refreshAccessibility() {
        let trusted = AXIsProcessTrusted()
        if accessibilityTrusted != trusted {
            accessibilityTrusted = trusted
        }
    }

    // MARK: - Lookup helpers

    var selectedWorkspaceIndex: Int? {
        workspaces.firstIndex(where: { $0.id == selectedWorkspaceId })
    }

    var selectedWorkspace: Workspace {
        if let index = selectedWorkspaceIndex { return workspaces[index] }
        return workspaces[0]
    }

    var selectedPaneNode: LayoutNode? {
        guard let id = selectedPaneId else { return nil }
        guard let node = findNode(id), node.isLeaf else { return nil }
        return node
    }

    var selectedPaneConfig: PaneConfig? {
        selectedPaneNode?.pane
    }

    func findNode(_ id: UUID, in node: LayoutNode? = nil) -> LayoutNode? {
        let root = node ?? selectedWorkspace.root
        if root.id == id { return root }
        for child in root.children {
            if let found = findNode(id, in: child) { return found }
        }
        return nil
    }

    func findNodeAnywhere(_ id: UUID) -> LayoutNode? {
        for workspace in workspaces {
            if let node = findNode(id, in: workspace.root) { return node }
        }
        return nil
    }

    func paneConfig(for paneId: UUID) -> PaneConfig? {
        for workspace in workspaces {
            if let node = findNode(paneId, in: workspace.root), node.isLeaf {
                return node.pane
            }
        }
        return nil
    }

    func leafNodes(in node: LayoutNode? = nil) -> [LayoutNode] {
        let root = node ?? selectedWorkspace.root
        if root.children.isEmpty { return [root] }
        return root.children.flatMap { leafNodes(in: $0) }
    }

    func paneNodes(in node: LayoutNode? = nil) -> [LayoutNode] {
        leafNodes(in: node).filter { $0.pane != nil }
    }

    // MARK: - Selection

    func selectWorkspace(_ id: UUID) {
        guard workspaces.contains(where: { $0.id == id }), id != selectedWorkspaceId else { return }
        selectedWorkspaceId = id
        selectedPaneId = selectedWorkspace.root.firstPaneLeafId()
        changed()
    }

    // MARK: - Management navigation

    func openSetupsPage() {
        managementPage = .setups
    }

    func openSetup(_ id: UUID) {
        guard let workspace = workspaces.first(where: { $0.id == id }) else {
            managementPage = .setups
            return
        }
        let needsSelection = selectedWorkspaceId != id
        if needsSelection {
            selectedWorkspaceId = id
            selectedPaneId = workspace.root.firstPaneLeafId()
        }
        managementPage = .setup(id)
        if needsSelection {
            changed()
        }
    }

    func openPaneEditor(_ paneId: UUID) {
        guard let workspace = workspaceContaining(paneId),
              let node = findNode(paneId, in: workspace.root),
              node.isLeaf, node.pane != nil else { return }
        let needsSelection = selectedWorkspaceId != workspace.id || selectedPaneId != paneId
        if needsSelection {
            selectedWorkspaceId = workspace.id
            selectedPaneId = paneId
        }
        managementPage = .pane(paneId)
        if needsSelection {
            changed(persist: false)
        }
    }

    func openSelectedPaneEditor() {
        guard let id = selectedPaneId,
              let node = findNodeAnywhere(id), node.isLeaf, node.pane != nil else { return }
        managementPage = .pane(id)
    }

    func openAppsPage() {
        managementPage = .apps
    }

    func openAppEditor(_ mode: AppEditorMode) {
        managementPage = .appEditor(mode)
    }

    func workspaceContaining(_ paneId: UUID) -> Workspace? {
        for workspace in workspaces where findNode(paneId, in: workspace.root) != nil {
            return workspace
        }
        return nil
    }

    func selectPane(_ id: UUID) {
        guard selectedPaneId != id else { return }
        guard let node = findNode(id), node.isLeaf, node.pane != nil else { return }
        selectedPaneId = id
        changed(persist: false)
    }

    // MARK: - Workspaces (organizations)

    func addWorkspace() {
        let workspace = Workspace(name: "New Setup", root: .empty())
        workspaces.append(workspace)
        selectedWorkspaceId = workspace.id
        selectedPaneId = nil
        managementPage = .setup(workspace.id)
        changed()
    }

    func duplicateWorkspace(_ id: UUID) {
        guard let original = workspaces.first(where: { $0.id == id }) else { return }
        let copy = Workspace(name: "\(original.name) copy", root: original.root.deepCopy())
        workspaces.append(copy)
        selectedWorkspaceId = copy.id
        selectedPaneId = copy.root.firstPaneLeafId()
        managementPage = .setup(copy.id)
        changed()
    }

    func deleteWorkspace(_ id: UUID) {
        guard workspaces.count > 1 else { return }
        guard let index = workspaces.firstIndex(where: { $0.id == id }) else { return }
        let removedPanes = Set(paneNodes(in: workspaces[index].root).map { $0.id })
        workspaces.remove(at: index)
        for paneId in removedPanes {
            onPaneRemoved?(paneId)
        }
        if selectedWorkspaceId == id {
            let nextIndex = min(index, workspaces.count - 1)
            selectedWorkspaceId = workspaces[nextIndex].id
            selectedPaneId = workspaces[nextIndex].root.firstPaneLeafId()
        }
        switch managementPage {
        case .setup(let pageId) where pageId == id:
            managementPage = .setups
        case .pane(let paneId) where removedPanes.contains(paneId):
            managementPage = .setups
        default:
            break
        }
        changed()
    }

    func renameWorkspace(_ id: UUID, to name: String) {
        guard let index = workspaces.firstIndex(where: { $0.id == id }) else { return }
        guard workspaces[index].name != name else { return }
        workspaces[index].name = name
        changed()
    }

    // MARK: - Apps catalog

    func app(with id: UUID) -> AppDefinition? {
        apps.first(where: { $0.id == id })
    }

    func addApp(_ app: AppDefinition, toWorkspaceID: UUID? = nil) {
        let targetWorkspaceId = toWorkspaceID ?? selectedWorkspaceId
        guard let index = workspaces.firstIndex(where: { $0.id == targetWorkspaceId }) else { return }
        let pane = app.makePaneConfig()

        if workspaces[index].root.isEmptyOrganization {
            // Empty organization: the app becomes the organization's first pane.
            let leaf = LayoutNode.leaf(pane)
            workspaces[index].root = leaf
            if targetWorkspaceId == selectedWorkspaceId {
                selectedPaneId = leaf.id
            }
            changed()
            return
        }

        let targetId: UUID
        if targetWorkspaceId == selectedWorkspaceId,
           let selected = selectedPaneId,
           let node = findNode(selected, in: workspaces[index].root),
           node.isLeaf, node.pane != nil {
            targetId = selected
        } else if let first = workspaces[index].root.firstPaneLeafId() {
            targetId = first
        } else {
            targetId = workspaces[index].root.id
        }
        insertPane(pane, splitting: targetId, axis: .horizontal, inWorkspaceAt: index)
    }

    /// Adds an explicit pane config to the current organization (used by the
    /// pane editor when turning an empty split into a real pane).
    @discardableResult
    func addPane(_ pane: PaneConfig, toNodeId targetId: UUID? = nil, axis: SplitAxis = .horizontal) -> UUID? {
        guard let index = selectedWorkspaceIndex else { return nil }
        let root = workspaces[index].root
        if root.isEmptyOrganization {
            let leaf = LayoutNode.leaf(pane)
            workspaces[index].root = leaf
            selectedPaneId = leaf.id
            changed()
            return leaf.id
        }
        guard let target = targetId ?? selectedPaneId ?? root.firstLeafId(),
              let node = findNode(target, in: root) else { return nil }
        return insertPane(pane, splitting: node.id, axis: axis, inWorkspaceAt: index)
    }

    @discardableResult
    func splitPane(paneId: UUID, axis: SplitAxis, with config: PaneConfig? = nil) -> UUID? {
        guard let index = selectedWorkspaceIndex else { return nil }
        guard let target = findNode(paneId, in: workspaces[index].root), target.isLeaf else { return nil }
        return insertPane(config ?? PaneConfig(title: "Terminal", kind: .terminal),
                          splitting: paneId,
                          axis: axis,
                          inWorkspaceAt: index)
    }

    @discardableResult
    private func insertPane(_ pane: PaneConfig,
                            splitting paneId: UUID,
                            axis: SplitAxis,
                            inWorkspaceAt index: Int) -> UUID? {
        let oldRoot = workspaces[index].root
        guard let target = findNode(paneId, in: oldRoot) else { return nil }

        if target.isEmptySlot && oldRoot.id == target.id {
            let leaf = LayoutNode.leaf(pane)
            workspaces[index].root = leaf
            if index == selectedWorkspaceIndex {
                selectedPaneId = leaf.id
            }
            changed()
            return leaf.id
        }

        if target.isEmptySlot {
            // Split placeholder leaf: just fill it instead of nesting again.
            target.pane = pane
            target.normalize()
            if index == selectedWorkspaceIndex {
                selectedPaneId = target.id
            }
            changed()
            return target.id
        }

        let newLeaf = LayoutNode.leaf(pane)
        let newSplit = LayoutNode.split(axis, children: [target, newLeaf], ratios: [0.5, 0.5])
        if oldRoot.id == paneId {
            workspaces[index].root = newSplit
        } else if !oldRoot.replaceNode(targetId: paneId, with: newSplit) {
            return nil
        }
        if index == selectedWorkspaceIndex {
            selectedPaneId = newLeaf.id
        }
        changed()
        return newLeaf.id
    }

    func closePane(_ paneId: UUID) {
        guard let index = selectedWorkspaceIndex else { return }
        let workspaceId = workspaces[index].id
        let root = workspaces[index].root
        if root.id == paneId && root.isLeaf {
            workspaces[index].root = .empty()
            selectedPaneId = nil
            if managementPage == .pane(paneId) { managementPage = .setup(workspaceId) }
            changed()
            return
        }

        let result = root.removeNode(paneId)
        guard result.found else { return }
        onPaneRemoved?(paneId)
        if let replacement = result.replacement {
            workspaces[index].root = replacement
        } else {
            workspaces[index].root = .empty()
        }
        if selectedPaneId == paneId || findNode(paneId) == nil {
            selectedPaneId = workspaces[index].root.firstPaneLeafId()
        }
        if managementPage == .pane(paneId) { managementPage = .setup(workspaceId) }
        changed()
    }

    func updatePane(_ paneId: UUID, config: PaneConfig) {
        guard let node = findNode(paneId), node.isLeaf else { return }
        var normalized = config
        normalized.normalizeAppStack()
        node.pane = normalized
        node.normalize()
        // App panes are reconciled in place by WindowManager: an app stack
        // swap only minimizes/raises its controllers, without tearing down
        // the surrounding panel or restoring unrelated windows.
        changed()
    }

    /// Makes the next app in a stacked pane's active list visible. The
    /// runtime reconciles the real app windows through Accessibility.
    func cycleAppStack(_ paneId: UUID) {
        guard let node = findNodeAnywhere(paneId), node.isLeaf, var pane = node.pane else { return }
        guard pane.kind == .app else { return }
        pane.normalizeAppStack()
        guard pane.appStack.count > 1 else { return }
        pane.appStackIndex = (pane.appStackIndex + 1) % pane.appStack.count
        pane.normalizeAppStack()
        node.pane = pane
        changed()
    }

    func setRatios(_ splitId: UUID, ratios: [Double], persist: Bool) {
        guard let node = findNodeAnywhere(splitId), node.children.count == 2 else { return }
        node.ratios = ratios
        changed(persist: persist)
    }

    func resetRatios(_ splitId: UUID) {
        setRatios(splitId, ratios: [0.5, 0.5], persist: true)
    }

    // MARK: - App catalog mutations

    @discardableResult
    func addAppDefinition(name: String,
                          kind: PaneKind,
                          command: String,
                          cwd: String,
                          url: String,
                          bundleId: String = "",
                          appPath: String = "",
                          windowTitle: String = "",
                          addToWorkspace: Bool) -> AppDefinition {
        let normalizedKind: PaneKind
        switch kind {
        case .web: normalizedKind = .web
        case .app: normalizedKind = .app
        default: normalizedKind = .terminal
        }
        let definition = AppDefinition(name: name,
                                       kind: normalizedKind,
                                       command: normalizedKind == .terminal ? command : "",
                                       cwd: normalizedKind == .terminal ? cwd : "",
                                       url: normalizedKind == .web ? url : "",
                                       bundleId: normalizedKind == .app ? bundleId : "",
                                       appPath: normalizedKind == .app ? appPath : "",
                                       windowTitle: normalizedKind == .app ? windowTitle : "")
        apps.append(definition)
        changed()
        if addToWorkspace {
            addApp(definition)
        }
        return definition
    }

    func updateAppDefinition(_ id: UUID,
                             name: String,
                             kind: PaneKind,
                             command: String,
                             cwd: String,
                             url: String,
                             bundleId: String = "",
                             appPath: String = "",
                             windowTitle: String = "") {
        guard let index = apps.firstIndex(where: { $0.id == id }) else { return }
        let normalizedKind: PaneKind
        switch kind {
        case .web: normalizedKind = .web
        case .app: normalizedKind = .app
        default: normalizedKind = .terminal
        }
        apps[index].name = name
        apps[index].kind = normalizedKind
        apps[index].command = normalizedKind == .terminal ? command : ""
        apps[index].cwd = normalizedKind == .terminal ? cwd : ""
        apps[index].url = normalizedKind == .web ? url : ""
        apps[index].bundleId = normalizedKind == .app ? bundleId : ""
        apps[index].appPath = normalizedKind == .app ? appPath : ""
        apps[index].windowTitle = normalizedKind == .app ? windowTitle : ""
        changed()
    }

    func deleteAppDefinition(_ id: UUID) {
        guard let index = apps.firstIndex(where: { $0.id == id }) else { return }
        apps.remove(at: index)
        if case .appEditor(.edit(let editingId)) = managementPage, editingId == id {
            managementPage = .apps
        }
        changed()
    }
}

extension LayoutNode {
    /// First leaf that actually hosts a pane.
    func firstPaneLeafId() -> UUID? {
        if children.isEmpty { return pane == nil ? nil : id }
        for child in children {
            if let id = child.firstPaneLeafId() { return id }
        }
        return nil
    }

    func firstLeafId() -> UUID? {
        if children.isEmpty { return id }
        for child in children {
            if let id = child.firstLeafId() { return id }
        }
        return nil
    }

    /// Replaces a descendant node (or self) with `replacement`, returning true when found.
    @discardableResult
    func replaceNode(targetId: UUID, with replacement: LayoutNode) -> Bool {
        for index in children.indices {
            if children[index].id == targetId {
                children[index] = replacement
                return true
            }
            if children[index].replaceNode(targetId: targetId, with: replacement) {
                return true
            }
        }
        return false
    }

    struct RemoveResult {
        let replacement: LayoutNode?
        let found: Bool
    }

    /// Removes a node from the tree. A split with one remaining child collapses into it.
    func removeNode(_ targetId: UUID) -> RemoveResult {
        if id == targetId {
            return RemoveResult(replacement: nil, found: true)
        }
        for index in children.indices {
            let child = children[index]
            if child.id == targetId {
                children.remove(at: index)
                if index < ratios.count { ratios.remove(at: index) }
                if children.isEmpty {
                    return RemoveResult(replacement: nil, found: true)
                }
                if children.count == 1 {
                    return RemoveResult(replacement: children[0], found: true)
                }
                normalize()
                return RemoveResult(replacement: self, found: true)
            }
            let childResult = child.removeNode(targetId)
            if childResult.found {
                if let replacement = childResult.replacement {
                    children[index] = replacement
                    if children.count == 1 {
                        return RemoveResult(replacement: children[0], found: true)
                    }
                    normalize()
                    return RemoveResult(replacement: self, found: true)
                } else {
                    children.remove(at: index)
                    if index < ratios.count { ratios.remove(at: index) }
                    if children.isEmpty {
                        return RemoveResult(replacement: nil, found: true)
                    }
                    if children.count == 1 {
                        return RemoveResult(replacement: children[0], found: true)
                    }
                    normalize()
                    return RemoveResult(replacement: self, found: true)
                }
            }
        }
        return RemoveResult(replacement: self, found: false)
    }
}

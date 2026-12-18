import Foundation
import Combine

enum PaneKind: String, Codable, CaseIterable, Identifiable {
    case terminal
    case web
    /// Legacy pane from the old external-window prototype. Kept so old
    /// workspace files still decode, but it is never used by the app.
    case app

    var id: String { rawValue }

    var label: String {
        switch self {
        case .terminal: return "Terminal"
        case .web: return "Web"
        case .app: return "macOS App"
        }
    }

    var symbol: String {
        switch self {
        case .terminal: return "terminal"
        case .web: return "globe"
        case .app: return "macwindow"
        }
    }

    static let selectable: [PaneKind] = [.terminal, .web, .app]
}

/// One real macOS app inside a stacked pane. A pane with two or more items
/// shows one app at a time and offers a swap button in its top-right corner.
struct AppStackItem: Codable, Identifiable, Equatable, Hashable {
    var id: UUID = UUID()
    var name: String = ""
    var bundleId: String = ""
    var appPath: String = ""
    var windowTitle: String = ""

    init(id: UUID = UUID(),
         name: String = "",
         bundleId: String = "",
         appPath: String = "",
         windowTitle: String = "") {
        self.id = id
        self.name = name
        self.bundleId = bundleId
        self.appPath = appPath
        self.windowTitle = windowTitle
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, bundleId, appPath, windowTitle
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        bundleId = try c.decodeIfPresent(String.self, forKey: .bundleId) ?? ""
        appPath = try c.decodeIfPresent(String.self, forKey: .appPath) ?? ""
        windowTitle = try c.decodeIfPresent(String.self, forKey: .windowTitle) ?? ""
    }

    /// Stable identity of the real window target inside a pane.
    var signature: String {
        "\(bundleId)|\(appPath)|\(windowTitle)"
    }

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        if !bundleId.isEmpty { return bundleId }
        return "App"
    }
}

struct PaneConfig: Codable, Equatable {
    var title: String = ""
    var kind: PaneKind = .terminal

    // Terminal
    var command: String = ""
    var cwd: String = ""

    // Web
    var url: String = ""

    // Legacy external-app pane
    var appName: String = ""
    var bundleId: String = ""
    var appPath: String = ""
    var windowTitle: String = ""

    // Stacked apps: when kind == .app, `appStack` always contains at least
    // one item after normalization. `appStackIndex` is the visible app.
    var appStack: [AppStackItem] = []
    var appStackIndex: Int = 0

    init(title: String = "",
         kind: PaneKind = .terminal,
         command: String = "",
         cwd: String = "",
         url: String = "",
         appName: String = "",
         bundleId: String = "",
         appPath: String = "",
         windowTitle: String = "",
         appStack: [AppStackItem] = [],
         appStackIndex: Int = 0) {
        self.title = title
        self.kind = kind
        self.command = command
        self.cwd = cwd
        self.url = url
        self.appName = appName
        self.bundleId = bundleId
        self.appPath = appPath
        self.windowTitle = windowTitle
        self.appStack = appStack
        self.appStackIndex = appStackIndex
    }

    private enum CodingKeys: String, CodingKey {
        case title, kind, command, cwd, url, appName, bundleId, appPath, windowTitle
        case appStack, appStackIndex
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        kind = try c.decodeIfPresent(PaneKind.self, forKey: .kind) ?? .terminal
        command = try c.decodeIfPresent(String.self, forKey: .command) ?? ""
        cwd = try c.decodeIfPresent(String.self, forKey: .cwd) ?? ""
        url = try c.decodeIfPresent(String.self, forKey: .url) ?? ""
        appName = try c.decodeIfPresent(String.self, forKey: .appName) ?? ""
        bundleId = try c.decodeIfPresent(String.self, forKey: .bundleId) ?? ""
        appPath = try c.decodeIfPresent(String.self, forKey: .appPath) ?? ""
        windowTitle = try c.decodeIfPresent(String.self, forKey: .windowTitle) ?? ""
        appStack = try c.decodeIfPresent([AppStackItem].self, forKey: .appStack) ?? []
        appStackIndex = try c.decodeIfPresent(Int.self, forKey: .appStackIndex) ?? 0
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(title, forKey: .title)
        try c.encode(kind, forKey: .kind)
        try c.encode(command, forKey: .command)
        try c.encode(cwd, forKey: .cwd)
        try c.encode(url, forKey: .url)
        try c.encode(appName, forKey: .appName)
        try c.encode(bundleId, forKey: .bundleId)
        try c.encode(appPath, forKey: .appPath)
        try c.encode(windowTitle, forKey: .windowTitle)
        if !appStack.isEmpty {
            try c.encode(appStack, forKey: .appStack)
            try c.encode(appStackIndex, forKey: .appStackIndex)
        }
    }

    /// Fills `appStack` for app panes and mirrors the active stack item into
    /// the legacy app fields (`appName`, `bundleId`, `appPath`, `windowTitle`)
    /// so previews, the sidebar and the window controller all agree.
    mutating func normalizeAppStack() {
        guard kind == .app else {
            appStack = []
            appStackIndex = 0
            return
        }

        if appStack.isEmpty {
            let fallbackName: String
            if !appName.isEmpty {
                fallbackName = appName
            } else if !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                fallbackName = title
            } else {
                fallbackName = "App"
            }
            appStack = [AppStackItem(name: fallbackName,
                                     bundleId: bundleId,
                                     appPath: appPath,
                                     windowTitle: windowTitle)]
            appStackIndex = 0
        }

        if appStackIndex < 0 || appStackIndex >= appStack.count {
            appStackIndex = 0
        }

        let active = appStack[appStackIndex]
        let previousAppName = appName
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let genericTitles: Set<String> = ["", "App", "macOS App", "External App", "Application", "Web", "Website"]
        let titleWasAuto = genericTitles.contains(trimmedTitle) || trimmedTitle == previousAppName
        appName = active.name
        bundleId = active.bundleId
        appPath = active.appPath
        windowTitle = active.windowTitle
        if titleWasAuto {
            title = active.displayName
        }
    }

    /// Returns a standalone config for one stack item (no nested stack).
    func paneConfig(for item: AppStackItem) -> PaneConfig {
        var config = self
        config.kind = .app
        config.title = item.name
        config.appName = item.name
        config.bundleId = item.bundleId
        config.appPath = item.appPath
        config.windowTitle = item.windowTitle
        config.appStack = []
        config.appStackIndex = 0
        return config
    }

    var hasMultipleStackedApps: Bool {
        kind == .app && appStack.count > 1
    }

    var nextStackItem: AppStackItem? {
        guard kind == .app, appStack.count > 1 else { return nil }
        let index = min(max(0, appStackIndex), appStack.count - 1)
        return appStack[(index + 1) % appStack.count]
    }

    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        switch kind {
        case .terminal:
            return command.isEmpty ? "Terminal" : command
        case .web:
            return url.isEmpty ? "Web" : url
        case .app:
            return appName.isEmpty ? "App" : appName
        }
    }

    var subtitle: String {
        switch kind {
        case .terminal:
            return command.isEmpty ? "interactive shell" : command
        case .web:
            return url.isEmpty ? "no URL" : url
        case .app:
            if !appPath.isEmpty { return appName.isEmpty ? appPath : appName }
            return appName.isEmpty ? "app not configured" : appName
        }
    }

    /// Changing any of these values recreates the underlying terminal/web view.
    var restartKey: String {
        switch kind {
        case .terminal: return "terminal|\(command)|\(cwd)"
        case .web: return "web|\(url)"
        case .app: return "app|\(bundleId)|\(appPath)|\(windowTitle)"
        }
    }
}

/// An app the user can run inside an organization. Apps are self-contained
/// presets (a terminal command or an embedded website), never external windows.
struct AppDefinition: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var kind: PaneKind = .terminal
    var command: String = ""
    var cwd: String = ""
    var url: String = ""
    var bundleId: String = ""
    var appPath: String = ""
    var windowTitle: String = ""

    init(id: UUID = UUID(),
         name: String,
         kind: PaneKind = .terminal,
         command: String = "",
         cwd: String = "",
         url: String = "",
         bundleId: String = "",
         appPath: String = "",
         windowTitle: String = "") {
        self.id = id
        self.name = name
        self.kind = kind
        self.command = command
        self.cwd = cwd
        self.url = url
        self.bundleId = bundleId
        self.appPath = appPath
        self.windowTitle = windowTitle
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, kind, command, cwd, url, bundleId, appPath, windowTitle
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "App"
        kind = try c.decodeIfPresent(PaneKind.self, forKey: .kind) ?? .terminal
        command = try c.decodeIfPresent(String.self, forKey: .command) ?? ""
        cwd = try c.decodeIfPresent(String.self, forKey: .cwd) ?? ""
        url = try c.decodeIfPresent(String.self, forKey: .url) ?? ""
        bundleId = try c.decodeIfPresent(String.self, forKey: .bundleId) ?? ""
        appPath = try c.decodeIfPresent(String.self, forKey: .appPath) ?? ""
        windowTitle = try c.decodeIfPresent(String.self, forKey: .windowTitle) ?? ""
    }

    var subtitle: String {
        switch kind {
        case .terminal:
            return command.isEmpty ? "interactive shell" : command
        case .web:
            return url.isEmpty ? "no URL" : url
        case .app:
            if !appPath.isEmpty { return appPath }
            return bundleId.isEmpty ? "macOS app" : bundleId
        }
    }

    var symbol: String {
        kind.symbol
    }

    func makePaneConfig() -> PaneConfig {
        PaneConfig(title: name,
                   kind: kind,
                   command: command,
                   cwd: cwd,
                   url: url,
                   appName: name,
                   bundleId: bundleId,
                   appPath: appPath,
                   windowTitle: windowTitle)
    }
}

/// A macOS app discovered in /Applications (or elsewhere) that Window Tamer can
/// mirror inside a pane.
struct InstalledApp: Identifiable, Hashable {
    let name: String
    let bundleId: String
    let path: String

    var id: String { "\(bundleId)|\(path)" }

    static func info(at path: String) -> InstalledApp? {
        let plistPath = (path as NSString).appendingPathComponent("Contents/Info.plist")
        guard let info = NSDictionary(contentsOfFile: plistPath) else { return nil }
        let bundleId = (info["CFBundleIdentifier"] as? String) ?? ""
        guard !bundleId.isEmpty else { return nil }
        let name = (info["CFBundleDisplayName"] as? String)
            ?? (info["CFBundleName"] as? String)
            ?? ((path as NSString).lastPathComponent.replacingOccurrences(of: ".app", with: ""))
        return InstalledApp(name: name, bundleId: bundleId, path: path)
    }

    static func discover() -> [InstalledApp] {
        let fm = FileManager.default
        let roots = [
            "/Applications",
            "\(NSHomeDirectory())/Applications",
            "/System/Applications"
        ]

        var byBundle: [String: InstalledApp] = [:]
        var order: [String] = []

        func scan(_ directory: String, depth: Int) {
            guard let entries = try? fm.contentsOfDirectory(atPath: directory) else { return }
            for entry in entries {
                if entry.hasPrefix(".") { continue }
                let full = (directory as NSString).appendingPathComponent(entry)
                if entry.hasSuffix(".app") {
                    if let app = InstalledApp.info(at: full), byBundle[app.bundleId] == nil {
                        byBundle[app.bundleId] = app
                        order.append(app.bundleId)
                    }
                } else if depth > 0 {
                    var isDir: ObjCBool = false
                    if fm.fileExists(atPath: full, isDirectory: &isDir), isDir.boolValue {
                        scan(full, depth: depth - 1)
                    }
                }
            }
        }

        for root in roots {
            scan(root, depth: 1)
        }
        return order.compactMap { byBundle[$0] }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}

enum SplitAxis: String, Codable {
    /// Children sit side by side, separated by a vertical gutter.
    case horizontal
    /// Children are stacked, separated by a horizontal gutter.
    case vertical
}

final class LayoutNode: ObservableObject, Identifiable {
    let id: UUID
    @Published var pane: PaneConfig?
    @Published var axis: SplitAxis?
    @Published var children: [LayoutNode]
    @Published var ratios: [Double]

    init(id: UUID = UUID(),
         pane: PaneConfig? = nil,
         axis: SplitAxis? = nil,
         children: [LayoutNode] = [],
         ratios: [Double] = []) {
        self.id = id
        self.pane = pane
        self.axis = axis
        self.children = children
        self.ratios = ratios
        normalize()
    }

    static func empty(id: UUID = UUID()) -> LayoutNode {
        LayoutNode(id: id, pane: nil, axis: nil, children: [], ratios: [])
    }

    static func leaf(_ pane: PaneConfig, id: UUID = UUID()) -> LayoutNode {
        LayoutNode(id: id, pane: pane)
    }

    static func split(_ axis: SplitAxis, children: [LayoutNode], ratios: [Double]? = nil) -> LayoutNode {
        let defaults = ratios ?? Array(repeating: 1.0 / Double(max(1, children.count)), count: children.count)
        return LayoutNode(axis: axis, children: children, ratios: defaults)
    }

    /// Any node without children is a leaf; a leaf with `pane == nil` is an
    /// empty slot (an empty organization or a newly split placeholder).
    var isLeaf: Bool { children.isEmpty }
    var hasPane: Bool { children.isEmpty && pane != nil }
    var isEmptySlot: Bool { children.isEmpty && pane == nil }
    var isEmptyOrganization: Bool { children.isEmpty && pane == nil }

    func normalize() {
        if children.isEmpty {
            axis = nil
            ratios = []
            return
        }
        // A split node never carries a pane of its own.
        pane = nil
        axis = axis ?? .horizontal
        if ratios.count != children.count || ratios.contains(where: { !$0.isFinite || $0 <= 0 }) {
            ratios = Array(repeating: 1.0 / Double(children.count), count: children.count)
        } else {
            let total = ratios.reduce(0, +)
            if total <= 0 {
                ratios = Array(repeating: 1.0 / Double(children.count), count: children.count)
            } else {
                ratios = ratios.map { $0 / total }
            }
        }
    }

    func normalizedRatios() -> [Double] {
        guard !children.isEmpty else { return [] }
        if ratios.count != children.count || ratios.contains(where: { !$0.isFinite || $0 <= 0 }) {
            return Array(repeating: 1.0 / Double(children.count), count: children.count)
        }
        let total = ratios.reduce(0, +)
        guard total > 0 else { return Array(repeating: 1.0 / Double(children.count), count: children.count) }
        return ratios.map { $0 / total }
    }

    func deepCopy() -> LayoutNode {
        if children.isEmpty {
            return LayoutNode(pane: pane)
        }
        return LayoutNode.split(axis ?? .horizontal,
                                children: children.map { $0.deepCopy() },
                                ratios: normalizedRatios())
    }
}

extension LayoutNode: Codable {
    private enum CodingKeys: String, CodingKey {
        case id, pane, axis, children, ratios
    }

    convenience init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        let pane = try c.decodeIfPresent(PaneConfig.self, forKey: .pane)
        let axis = try c.decodeIfPresent(SplitAxis.self, forKey: .axis)
        let children = try c.decodeIfPresent([LayoutNode].self, forKey: .children) ?? []
        let ratios = try c.decodeIfPresent([Double].self, forKey: .ratios) ?? []
        self.init(id: id, pane: pane, axis: axis, children: children, ratios: ratios)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        if children.isEmpty {
            if let pane {
                try c.encode(pane, forKey: .pane)
            }
        } else {
            try c.encode(axis ?? .horizontal, forKey: .axis)
            try c.encode(children, forKey: .children)
            try c.encode(normalizedRatios(), forKey: .ratios)
        }
    }
}

struct Workspace: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var root: LayoutNode
    /// Physical display this setup is assigned to (CGDisplay UUID).
    var displayUUID: String?
    var displayName: String?

    init(id: UUID = UUID(),
         name: String,
         root: LayoutNode,
         displayUUID: String? = nil,
         displayName: String? = nil) {
        self.id = id
        self.name = name
        self.root = root
        self.displayUUID = displayUUID
        self.displayName = displayName
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, root, displayUUID, displayName
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Setup"
        root = try c.decodeIfPresent(LayoutNode.self, forKey: .root) ?? .empty()
        displayUUID = try c.decodeIfPresent(String.self, forKey: .displayUUID)
        displayName = try c.decodeIfPresent(String.self, forKey: .displayName)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(root, forKey: .root)
        try c.encodeIfPresent(displayUUID, forKey: .displayUUID)
        try c.encodeIfPresent(displayName, forKey: .displayName)
    }
}

/// A physical display as seen by AppKit, with a stable CoreGraphics UUID.
struct DisplayInfo: Identifiable, Equatable {
    let id: String
    let name: String
    let frame: CGRect
    let visibleFrame: CGRect
    let isBuiltIn: Bool
    let isMain: Bool
}

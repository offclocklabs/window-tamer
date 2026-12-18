import SwiftUI
import AppKit
import UniformTypeIdentifiers

// MARK: - Pane editor page (inside the floating management window)

struct PaneEditorPage: View {
    let paneId: UUID
    @ObservedObject var store: WindowTamerStore
    let onClose: () -> Void
    @State private var draft: PaneConfig
    @State private var apps: [InstalledApp]

    init(paneId: UUID, initial: PaneConfig, store: WindowTamerStore, onClose: @escaping () -> Void) {
        self.paneId = paneId
        self.store = store
        self.onClose = onClose
        var normalized = initial
        normalized.normalizeAppStack()
        _draft = State(initialValue: normalized)
        _apps = State(initialValue: InstalledApp.discover())
    }

    private var workspace: Workspace? {
        store.workspaceContaining(paneId)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ManagementHeader(
                title: "Edit Pane",
                subtitle: workspace.map { "Setup: \($0.name)" } ?? "Configure what this space shows.",
                icon: draft.kind.symbol,
                backLabel: "Setup",
                onBack: { cancel() },
                onClose: onClose
            )
            Rectangle().fill(WTTheme.border).frame(height: 1)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ManagementField("Title") {
                        TextField("", text: $draft.title, prompt: Text(draft.kind.label))
                            .textFieldStyle(.roundedBorder)
                    }

                    ManagementField("Type") {
                        Picker("", selection: $draft.kind) {
                            ForEach(PaneKind.selectable) { kind in
                                Label(kind.label, systemImage: kind.symbol).tag(kind)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                        .onChange(of: draft.kind) { _, newKind in
                            let genericTitles = ["Terminal", "Web", "Site", "App", "macOS App", "External App", ""]
                            if genericTitles.contains(draft.title.trimmingCharacters(in: .whitespacesAndNewlines)) {
                                draft.title = newKind.label
                            }
                        }
                    }

                    kindFields
                }
                .padding(14)
            }

            Rectangle().fill(WTTheme.border).frame(height: 1)

            HStack(spacing: 8) {
                Button(role: .destructive) {
                    store.closePane(paneId)
                } label: {
                    Label("Remove", systemImage: "trash")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .tint(.red)
                .help("Remove this pane from the setup")

                Spacer()

                Button("Cancel") {
                    cancel()
                }
                .keyboardShortcut(.cancelAction)

                Button("Save") {
                    save()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WTTheme.sidebar)
    }

    @ViewBuilder
    private var kindFields: some View {
        switch draft.kind {
        case .terminal:
            ManagementField("Command") {
                TextField("", text: $draft.command, prompt: Text("Empty = interactive shell"))
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 12, design: .monospaced))
            }
            ManagementField("Working Directory") {
                HStack(spacing: 8) {
                    TextField("", text: $draft.cwd, prompt: Text("~"))
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 12, design: .monospaced))
                    Button("Choose…") { chooseDirectory() }
                }
            }
            ManagementHint("The command runs in a login shell (`-l -i -c`), so your PATH and shell aliases apply here.")
        case .web:
            ManagementField("URL") {
                TextField("", text: $draft.url, prompt: Text("https://example.com"))
                    .textFieldStyle(.roundedBorder)
            }
            ManagementHint("Any website or local dashboard, for example http://localhost:3000.")
        case .app:
            ManagementField("Apps in this Space") {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(draft.appStack.enumerated()), id: \.element.id) { index, item in
                        appStackRow(index: index, item: item)
                    }

                    HStack(spacing: 10) {
                        Menu {
                            let candidates = availableAppsForAdding()
                            if candidates.isEmpty {
                                Button("No other app installed") {}
                                    .disabled(true)
                            } else {
                                ForEach(candidates) { app in
                                    Button(app.name) { addStackApp(app) }
                                }
                            }
                        } label: {
                            Label("Add App", systemImage: "plus")
                                .font(.system(size: 11.5, weight: .medium))
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()

                        Button("Choose Another App…") { chooseStackApplication() }
                            .buttonStyle(.link)
                            .font(.system(size: 11.5))
                        Spacer()
                    }
                    .padding(.top, 2)
                }
            }
            ManagementHint("With two or more apps in this space, a ⇄ button appears in the pane’s top-right corner. When you switch, the previous app is minimized and returns instantly the next time you swap. Window Tamer positions the app’s real window; interaction is native (no capture or mirroring) and requires Accessibility.")
        }
    }

    private func appStackRow(index: Int, item: AppStackItem) -> some View {
        let isActive = draft.appStackIndex == index
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Button {
                    if draft.appStack.indices.contains(index) {
                        draft.appStackIndex = index
                    }
                } label: {
                    Image(systemName: isActive ? "largecircle.fill.circle" : "circle")
                        .font(.system(size: 13))
                        .foregroundStyle(isActive ? Color.accentColor : Color.secondary)
                }
                .buttonStyle(.plain)
                .help("App shown in this space on start / apply")

                VStack(alignment: .leading, spacing: 1) {
                    Text(item.displayName)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                    Text(item.appPath.isEmpty
                         ? (item.bundleId.isEmpty ? "No app selected" : item.bundleId)
                         : item.appPath)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 4)

                Menu {
                    ForEach(availableAppsForReplacing(at: index)) { app in
                        Button(app.name) { replaceStackItem(at: index, with: app) }
                    }
                    if !availableAppsForReplacing(at: index).isEmpty {
                        Divider()
                    }
                    Button("Choose Another App…") { chooseReplacementApplication(at: index) }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .frame(width: 22)
                .help("Change the app for this item")

                if draft.appStack.count > 1 {
                    Button {
                        removeStackItem(at: index)
                    } label: {
                        Image(systemName: "minus.circle")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Remove the app from this space")
                }
            }

            TextField("",
                      text: Binding(
                        get: {
                            draft.appStack.indices.contains(index) ? draft.appStack[index].windowTitle : ""
                        },
                        set: { newValue in
                            if draft.appStack.indices.contains(index) {
                                draft.appStack[index].windowTitle = newValue
                            }
                        }),
                      prompt: Text("Window title (optional) — for apps with multiple windows"))
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 11))
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isActive ? Color.accentColor.opacity(0.09) : Color.white.opacity(0.035))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isActive ? Color.accentColor.opacity(0.38) : WTTheme.border, lineWidth: 1)
        )
    }

    private func availableAppsForAdding() -> [InstalledApp] {
        let used = Set(draft.appStack.map { $0.bundleId }.filter { !$0.isEmpty })
        return apps.filter { !used.contains($0.bundleId) }
    }

    private func availableAppsForReplacing(at index: Int) -> [InstalledApp] {
        let otherBundleIds = Set(draft.appStack.enumerated()
            .filter { $0.offset != index }
            .map { $0.element.bundleId }
            .filter { !$0.isEmpty })
        return apps.filter { !otherBundleIds.contains($0.bundleId) }
    }

    private func addStackApp(_ app: InstalledApp) {
        guard !draft.appStack.contains(where: { $0.bundleId == app.bundleId }) else { return }
        let item = AppStackItem(name: app.name,
                                bundleId: app.bundleId,
                                appPath: app.path,
                                windowTitle: "")
        if draft.appStack.count == 1,
           draft.appStack[0].bundleId.isEmpty,
           draft.appStack[0].appPath.isEmpty {
            draft.appStack[0] = item
        } else {
            draft.appStack.append(item)
        }
    }

    private func replaceStackItem(at index: Int, with app: InstalledApp) {
        guard draft.appStack.indices.contains(index) else { return }
        let existing = draft.appStack[index]
        draft.appStack[index] = AppStackItem(id: existing.id,
                                             name: app.name,
                                             bundleId: app.bundleId,
                                             appPath: app.path,
                                             windowTitle: "")
    }

    private func removeStackItem(at index: Int) {
        guard draft.appStack.count > 1, draft.appStack.indices.contains(index) else { return }
        let wasActive = draft.appStackIndex == index
        draft.appStack.remove(at: index)
        if draft.appStackIndex > index {
            draft.appStackIndex -= 1
        }
        if draft.appStackIndex >= draft.appStack.count {
            draft.appStackIndex = max(0, draft.appStack.count - 1)
        }
        if wasActive {
            draft.appStackIndex = min(index, max(0, draft.appStack.count - 1))
        }
    }

    private func pickApplication(completion: @escaping (InstalledApp) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        if panel.runModal() == .OK, let url = panel.url, let app = InstalledApp.info(at: url.path) {
            if let idx = apps.firstIndex(where: { $0.bundleId == app.bundleId }) {
                apps[idx] = app
            } else {
                apps.append(app)
                apps.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            }
            completion(app)
        }
    }

    private func chooseStackApplication() {
        pickApplication { app in
            addStackApp(app)
        }
    }

    private func chooseReplacementApplication(at index: Int) {
        pickApplication { app in
            replaceStackItem(at: index, with: app)
        }
    }

    private func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.directoryURL = URL(fileURLWithPath: (draft.cwd as NSString).expandingTildeInPath.isEmpty
            ? NSHomeDirectory()
            : (draft.cwd as NSString).expandingTildeInPath)
        if panel.runModal() == .OK, let url = panel.url {
            draft.cwd = url.path
        }
    }

    private func cancel() {
        if let workspaceId = store.workspaceContaining(paneId)?.id {
            store.openSetup(workspaceId)
        } else {
            store.openSetupsPage()
        }
    }

    private func save() {
        let returnWorkspaceId = store.workspaceContaining(paneId)?.id
        var config = draft
        config.title = config.title.trimmingCharacters(in: .whitespacesAndNewlines)
        config.command = config.command.trimmingCharacters(in: .whitespacesAndNewlines)
        config.cwd = config.cwd.trimmingCharacters(in: .whitespacesAndNewlines)
        config.url = config.url.trimmingCharacters(in: .whitespacesAndNewlines)
        config.appName = config.appName.trimmingCharacters(in: .whitespacesAndNewlines)
        config.bundleId = config.bundleId.trimmingCharacters(in: .whitespacesAndNewlines)
        config.appPath = config.appPath.trimmingCharacters(in: .whitespacesAndNewlines)
        config.windowTitle = config.windowTitle.trimmingCharacters(in: .whitespacesAndNewlines)

        for index in config.appStack.indices {
            config.appStack[index].name = config.appStack[index].name.trimmingCharacters(in: .whitespacesAndNewlines)
            config.appStack[index].bundleId = config.appStack[index].bundleId.trimmingCharacters(in: .whitespacesAndNewlines)
            config.appStack[index].appPath = config.appStack[index].appPath.trimmingCharacters(in: .whitespacesAndNewlines)
            config.appStack[index].windowTitle = config.appStack[index].windowTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        if config.kind == .app {
            config.normalizeAppStack()
        } else {
            config.appName = ""
            config.bundleId = ""
            config.appPath = ""
            config.windowTitle = ""
            config.appStack = []
            config.appStackIndex = 0
        }
        if config.title.isEmpty { config.title = config.kind.label }
        store.updatePane(paneId, config: config)
        if let returnWorkspaceId {
            store.openSetup(returnWorkspaceId)
        } else {
            store.openSetupsPage()
        }
    }
}

// MARK: - App catalog editor page (inside the floating management window)

struct AppEditorPage: View {
    let mode: AppEditorMode
    @ObservedObject var store: WindowTamerStore
    let onClose: () -> Void
    @State private var name: String
    @State private var kind: PaneKind
    @State private var command: String
    @State private var cwd: String
    @State private var url: String
    @State private var bundleId: String
    @State private var appPath: String
    @State private var windowTitle: String
    @State private var installedApps: [InstalledApp]

    init(mode: AppEditorMode, store: WindowTamerStore, onClose: @escaping () -> Void) {
        self.mode = mode
        self.store = store
        self.onClose = onClose
        _installedApps = State(initialValue: InstalledApp.discover())
        if case .edit(let id) = mode, let app = store.app(with: id) {
            _name = State(initialValue: app.name)
            _kind = State(initialValue: app.kind)
            _command = State(initialValue: app.command)
            _cwd = State(initialValue: app.cwd)
            _url = State(initialValue: app.url)
            _bundleId = State(initialValue: app.bundleId)
            _appPath = State(initialValue: app.appPath)
            _windowTitle = State(initialValue: app.windowTitle)
        } else {
            _name = State(initialValue: "")
            _kind = State(initialValue: .terminal)
            _command = State(initialValue: "")
            _cwd = State(initialValue: "")
            _url = State(initialValue: "")
            _bundleId = State(initialValue: "")
            _appPath = State(initialValue: "")
            _windowTitle = State(initialValue: "")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ManagementHeader(
                title: isEditing ? "Edit App" : "New App",
                subtitle: "Terminal command, website, or macOS app managed by Window Tamer.",
                icon: kind.symbol,
                backLabel: "Apps",
                onBack: { store.openAppsPage() },
                onClose: onClose
            )
            Rectangle().fill(WTTheme.border).frame(height: 1)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ManagementField("Name") {
                        TextField("", text: $name, prompt: Text("e.g. Notes, build monitor, local dashboard"))
                            .textFieldStyle(.roundedBorder)
                    }

                    ManagementField("Type") {
                        Picker("", selection: $kind) {
                            ForEach(PaneKind.selectable) { item in
                                Label(item.label, systemImage: item.symbol).tag(item)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                        .onChange(of: kind) { _, newKind in
                            let generic = ["Terminal", "Web", "Site", "App", "macOS App", ""]
                            if generic.contains(name.trimmingCharacters(in: .whitespacesAndNewlines)) {
                                name = newKind.label
                            }
                        }
                    }

                    if kind == .terminal {
                        ManagementField("Command") {
                            TextField("", text: $command, prompt: Text("Empty = interactive shell"))
                                .textFieldStyle(.roundedBorder)
                                .font(.system(size: 12, design: .monospaced))
                        }
                        ManagementField("Working Directory") {
                            HStack(spacing: 8) {
                                TextField("", text: $cwd, prompt: Text("~"))
                                    .textFieldStyle(.roundedBorder)
                                    .font(.system(size: 12, design: .monospaced))
                                Button("Choose…") { chooseDirectory() }
                            }
                        }
                    } else if kind == .web {
                        ManagementField("URL") {
                            TextField("", text: $url, prompt: Text("https://example.com"))
                                .textFieldStyle(.roundedBorder)
                        }
                    } else {
                        ManagementField("macOS Application") {
                            Picker("", selection: Binding(get: { bundleId }, set: { selectApp(bundleId: $0) })) {
                                Text("Choose an app…").tag("")
                                ForEach(availableApps) { app in
                                    Text(app.name).tag(app.bundleId)
                                }
                            }
                            .labelsHidden()
                        }
                        HStack(spacing: 8) {
                            Text(appPath.isEmpty ? "No app selected" : appPath)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            Spacer()
                            Button("Choose Another App…") { chooseApplication() }
                        }
                        ManagementField("Window Title (optional)") {
                            TextField("", text: $windowTitle, prompt: Text("Title snippet, for apps with multiple windows"))
                                .textFieldStyle(.roundedBorder)
                        }
                        ManagementHint("Window Tamer positions the app’s real window in the pane; interaction is native. Requires Accessibility permission.")
                    }
                }
                .padding(14)
            }

            Rectangle().fill(WTTheme.border).frame(height: 1)

            HStack(spacing: 8) {
                if !isEditing && addToWorkspace {
                    Text("When saved, the app is also added to the current setup.")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Button("Cancel") {
                    store.openAppsPage()
                }
                .keyboardShortcut(.cancelAction)
                Button("Save") {
                    save()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WTTheme.sidebar)
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private var addToWorkspace: Bool {
        if case .new(let add) = mode { return add }
        return false
    }

    private var availableApps: [InstalledApp] {
        if bundleId.isEmpty || installedApps.contains(where: { $0.bundleId == bundleId }) {
            return installedApps
        }
        let current = InstalledApp(name: name.isEmpty ? bundleId : "\(name) (current)",
                                   bundleId: bundleId,
                                   path: appPath)
        return ([current] + installedApps).sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func selectApp(bundleId: String) {
        guard let app = installedApps.first(where: { $0.bundleId == bundleId }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed == "macOS App" || trimmed == "App" {
            name = app.name
        }
        self.bundleId = app.bundleId
        appPath = app.path
    }

    private func chooseApplication() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        if panel.runModal() == .OK, let url = panel.url, let app = InstalledApp.info(at: url.path) {
            if !installedApps.contains(where: { $0.bundleId == app.bundleId }) {
                installedApps.append(app)
                installedApps.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            }
            if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || name == "macOS App" || name == "App" {
                name = app.name
            }
            bundleId = app.bundleId
            appPath = app.path
        }
    }

    private func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.directoryURL = URL(fileURLWithPath: (cwd as NSString).expandingTildeInPath.isEmpty
            ? NSHomeDirectory()
            : (cwd as NSString).expandingTildeInPath)
        if panel.runModal() == .OK, let url = panel.url {
            cwd = url.path
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        let trimmedCommand = command.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCwd = cwd.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBundle = bundleId.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPath = appPath.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedWindow = windowTitle.trimmingCharacters(in: .whitespacesAndNewlines)

        switch mode {
        case .new:
            store.addAppDefinition(name: trimmedName,
                                   kind: kind,
                                   command: trimmedCommand,
                                   cwd: trimmedCwd,
                                   url: trimmedURL,
                                   bundleId: trimmedBundle,
                                   appPath: trimmedPath,
                                   windowTitle: trimmedWindow,
                                   addToWorkspace: addToWorkspace)
        case .edit(let id):
            store.updateAppDefinition(id,
                                      name: trimmedName,
                                      kind: kind,
                                      command: trimmedCommand,
                                      cwd: trimmedCwd,
                                      url: trimmedURL,
                                      bundleId: trimmedBundle,
                                      appPath: trimmedPath,
                                      windowTitle: trimmedWindow)
        }
        store.openAppsPage()
    }
}

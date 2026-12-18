import SwiftUI

// MARK: - Home: choose a setup

struct SetupsHomeView: View {
    @ObservedObject var store: WindowTamerStore
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ManagementHeader(
                title: "Window Tamer",
                subtitle: "Choose a setup to edit its layout and panes.",
                icon: "rectangle.split.2x1",
                onClose: onClose
            )
            Rectangle().fill(WTTheme.border).frame(height: 1)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            ManagementSectionTitle("SETUPS")
                            Text("\(store.workspaces.count)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.tertiary)
                            Spacer()
                            Button {
                                store.addWorkspace()
                            } label: {
                                Label("New", systemImage: "plus")
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .buttonStyle(.borderless)
                            .help("Create an empty setup")
                        }

                        VStack(spacing: 6) {
                            ForEach(store.workspaces) { workspace in
                                workspaceCard(workspace)
                            }
                        }

                        ManagementHint("Each setup can be assigned to one display. Displays without a setup stay free.")
                    }

                    Rectangle().fill(WTTheme.border).frame(height: 1)

                    Button {
                        store.openAppsPage()
                    } label: {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(Color.white.opacity(0.06))
                                    .frame(width: 32, height: 32)
                                Image(systemName: "square.stack.3d.up")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Color.accentColor)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("App Catalog")
                                    .font(.system(size: 12.5, weight: .semibold))
                                Text("\(store.apps.count) presets for terminal, web, and macOS apps")
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 4)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color.white.opacity(0.035))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(WTTheme.border, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("Manage reusable pane presets")
                }
                .padding(14)
            }

            Rectangle().fill(WTTheme.border).frame(height: 1)
            HStack {
                Text("Menu bar icon · manages per-display setups")
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WTTheme.sidebar)
    }

    private func workspaceCard(_ workspace: Workspace) -> some View {
        let assigned = store.screen(for: workspace)
        let paneCount = store.paneNodes(in: workspace.root).count
        return HStack(spacing: 8) {
            Button {
                store.openSetup(workspace.id)
            } label: {
                HStack(spacing: 10) {
                    setupPreview(workspace)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(workspace.name.isEmpty ? "Untitled" : workspace.name)
                            .font(.system(size: 12.5, weight: .semibold))
                            .lineLimit(1)
                        HStack(spacing: 4) {
                            Image(systemName: assigned == nil ? "minus.circle" : (assigned?.isBuiltIn == true ? "laptopcomputer" : "display"))
                                .font(.system(size: 9, weight: .medium))
                            Text(assigned?.name ?? "Free")
                                .lineLimit(1)
                            Text("·")
                            Text(paneCount == 1 ? "1 pane" : "\(paneCount) panes")
                        }
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    }
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Edit this setup")

            Menu {
                Button("Duplicate") { store.duplicateWorkspace(workspace.id) }
                Button("Delete", role: .destructive) { store.deleteWorkspace(workspace.id) }
                    .disabled(store.workspaces.count <= 1)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .opacity(0.7)
            .help("More setup actions")
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(WTTheme.border, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func setupPreview(_ workspace: Workspace) -> some View {
        ZStack {
            Color.black.opacity(0.30)
            if workspace.root.isEmptyOrganization {
                Image(systemName: "rectangle.dashed")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(.tertiary)
            } else {
                LayoutMiniPreview(root: workspace.root)
            }
        }
        .frame(width: 64, height: 38)
        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(WTTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Setup detail: edit what is inside the setup

struct SetupDetailView: View {
    @ObservedObject var store: WindowTamerStore
    let workspaceId: UUID
    let onClose: () -> Void
    @State private var name: String

    init(workspaceId: UUID, store: WindowTamerStore, onClose: @escaping () -> Void) {
        self.workspaceId = workspaceId
        self.store = store
        self.onClose = onClose
        _name = State(initialValue: store.workspaces.first(where: { $0.id == workspaceId })?.name ?? "")
    }

    var body: some View {
        if let workspace = store.workspaces.first(where: { $0.id == workspaceId }) {
            content(workspace)
        } else {
            SetupsHomeView(store: store, onClose: onClose)
        }
    }

    private func content(_ workspace: Workspace) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ManagementHeader(
                title: "Setup",
                subtitle: "Edit this setup’s name, display, and panes.",
                icon: "square.grid.2x2",
                backLabel: "Setups",
                onBack: {
                    commitName(workspace)
                    store.openSetupsPage()
                },
                onClose: {
                    commitName(workspace)
                    onClose()
                }
            )
            Rectangle().fill(WTTheme.border).frame(height: 1)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ManagementField("Setup Name") {
                        TextField("Setup Name", text: $name)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit { commitName(workspace) }
                    }

                    screenSection(workspace)
                    previewSection(workspace)
                    panesSection(workspace)
                    actionsSection(workspace)
                }
                .padding(14)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WTTheme.sidebar)
    }

    private func commitName(_ workspace: Workspace) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolved = trimmed.isEmpty ? "Setup" : trimmed
        if resolved != workspace.name {
            store.renameWorkspace(workspace.id, to: resolved)
        }
        if name != resolved {
            name = resolved
        }
    }

    // MARK: Screen assignment

    private func screenSection(_ workspace: Workspace) -> some View {
        let assigned = store.screen(for: workspace)
        return VStack(alignment: .leading, spacing: 6) {
            ManagementSectionTitle("DISPLAY")
            VStack(alignment: .leading, spacing: 6) {
                Menu {
                    Button {
                        store.assignWorkspace(workspace.id, to: nil)
                    } label: {
                        if assigned == nil {
                            Label("Free — no setup", systemImage: "checkmark")
                        } else {
                            Text("Free — no setup")
                        }
                    }
                    Divider()
                    ForEach(store.screens) { screen in
                        Button {
                            store.assignWorkspace(workspace.id, to: screen)
                        } label: {
                            let title = "\(screen.name) — \(Int(screen.frame.width)) × \(Int(screen.frame.height))"
                            if assigned?.id == screen.id {
                                Label(title, systemImage: "checkmark")
                            } else {
                                Text(title)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: assigned == nil ? "minus.circle" : (assigned?.isBuiltIn == true ? "laptopcomputer" : "display"))
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(assigned == nil ? Color.secondary : Color.accentColor)
                            .frame(width: 22)
                        Text(assigned?.name ?? "Free")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .help("Choose the display assigned to this setup")

                Text(assigned == nil
                     ? "Window Tamer won’t move any windows on this display."
                     : "\(Int(assigned?.frame.width ?? 0)) × \(Int(assigned?.frame.height ?? 0)) · this setup fills the display when started.")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.white.opacity(0.045))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(WTTheme.border, lineWidth: 1)
            )
        }
    }

    // MARK: Preview

    private func previewSection(_ workspace: Workspace) -> some View {
        let nodes = store.paneNodes(in: workspace.root)
        return HStack(alignment: .center, spacing: 12) {
            ZStack {
                Color.black.opacity(0.28)
                if workspace.root.isEmptyOrganization {
                    Image(systemName: "rectangle.dashed")
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(.tertiary)
                } else {
                    LayoutMiniPreview(root: workspace.root)
                }
            }
            .frame(width: 132, height: 74)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(WTTheme.border, lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text("Layout Preview")
                    .font(.system(size: 12, weight: .semibold))
                Text("\(nodes.count) \(nodes.count == 1 ? "pane" : "panes") in this setup.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                Text("Choose a pane below to edit what it shows.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.white.opacity(0.025))
        )
    }

    // MARK: Panes

    private func panesSection(_ workspace: Workspace) -> some View {
        let nodes = store.paneNodes(in: workspace.root)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                ManagementSectionTitle("PANES")
                Text("\(nodes.count)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
                Spacer()
                Menu {
                    let apps = store.apps
                    if apps.isEmpty {
                        Button("Catalog Empty") { store.openAppsPage() }
                    } else {
                        ForEach(apps) { app in
                            Button {
                                commitName(workspace)
                                store.addApp(app, toWorkspaceID: workspace.id)
                            } label: {
                                Label(app.name, systemImage: app.symbol)
                            }
                        }
                        Divider()
                        Button("Open App Catalog…") {
                            commitName(workspace)
                            store.openAppsPage()
                        }
                    }
                } label: {
                    Label("Add", systemImage: "plus")
                        .font(.system(size: 11, weight: .medium))
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .help("Add a pane from the app catalog")
            }

            if nodes.isEmpty {
                emptyPanes(workspace)
            } else {
                VStack(spacing: 5) {
                    ForEach(nodes, id: \.id) { node in
                        if let pane = node.pane {
                            paneDetailRow(workspace: workspace, node: node, pane: pane)
                        }
                    }
                }
            }
        }
    }

    private func emptyPanes(_ workspace: Workspace) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "rectangle.dashed")
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(.tertiary)
            Text("No Panes in This Setup")
                .font(.system(size: 12, weight: .semibold))
            ManagementHint("Use Add to choose an app from the catalog, or open the catalog to create a new preset.")
                .multilineTextAlignment(.center)
            Button("Open App Catalog") {
                commitName(workspace)
                store.openAppsPage()
            }
            .buttonStyle(.link)
            .font(.system(size: 11, weight: .medium))
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.white.opacity(0.025))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(WTTheme.border, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
        )
    }

    private func paneDetailRow(workspace: Workspace, node: LayoutNode, pane: PaneConfig) -> some View {
        HStack(spacing: 8) {
            Button {
                commitName(workspace)
                store.openPaneEditor(node.id)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: pane.kind.symbol)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.accentColor.opacity(0.9))
                        .frame(width: 16)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(pane.displayTitle)
                                .font(.system(size: 12, weight: .medium))
                                .lineLimit(1)
                            if pane.hasMultipleStackedApps {
                                HStack(spacing: 2) {
                                    Image(systemName: "rectangle.stack")
                                        .font(.system(size: 8, weight: .semibold))
                                    Text("\(pane.appStack.count)")
                                        .font(.system(size: 8.5, weight: .semibold))
                                }
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(Color.white.opacity(0.08)))
                            }
                        }
                        Text(pane.subtitle)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Edit this pane")

            Menu {
                splitMenu(workspace: workspace, node: node, pane: pane)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .opacity(0.7)
            .help("Split, swap app, or remove pane")
        }
        .padding(.vertical, 7)
        .padding(.horizontal, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.white.opacity(0.035))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(WTTheme.border, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func splitMenu(workspace: Workspace, node: LayoutNode, pane: PaneConfig) -> some View {
        Section("Split Right") {
            if store.apps.isEmpty {
                Text("Catalog Empty")
            } else {
                ForEach(store.apps) { app in
                    Button(app.name) {
                        commitName(workspace)
                        store.selectPane(node.id)
                        _ = store.splitPane(paneId: node.id, axis: .horizontal, with: app.makePaneConfig())
                    }
                }
            }
        }
        Section("Split Bottom") {
            if store.apps.isEmpty {
                Text("Catalog Empty")
            } else {
                ForEach(store.apps) { app in
                    Button(app.name) {
                        commitName(workspace)
                        store.selectPane(node.id)
                        _ = store.splitPane(paneId: node.id, axis: .vertical, with: app.makePaneConfig())
                    }
                }
            }
        }
        Divider()
        if pane.hasMultipleStackedApps {
            Button("Swap App in This Space") {
                store.cycleAppStack(node.id)
            }
            Divider()
        }
        Button("Remove Pane", role: .destructive) {
            commitName(workspace)
            store.closePane(node.id)
        }
    }

    private func actionsSection(_ workspace: Workspace) -> some View {
        HStack(spacing: 8) {
            Button {
                commitName(workspace)
                store.duplicateWorkspace(workspace.id)
            } label: {
                Label("Duplicate Setup", systemImage: "plus.square.on.square")
                    .font(.system(size: 11, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help("Create a copy of this setup")

            Spacer()

            Button(role: .destructive) {
                store.deleteWorkspace(workspace.id)
            } label: {
                Label("Delete Setup", systemImage: "trash")
                    .font(.system(size: 11, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .tint(.red)
            .disabled(store.workspaces.count <= 1)
            .help("Delete this setup")
        }
        .padding(.top, 4)
    }
}

// MARK: - App catalog page

struct AppsCatalogPage: View {
    @ObservedObject var store: WindowTamerStore
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ManagementHeader(
                title: "App Catalog",
                subtitle: "Reusable presets for terminals, websites, and macOS apps.",
                icon: "square.stack.3d.up",
                backLabel: "Setups",
                onBack: { store.openSetupsPage() },
                onClose: onClose
            )
            Rectangle().fill(WTTheme.border).frame(height: 1)

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        ManagementSectionTitle("APPS")
                        Text("\(store.apps.count)")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.tertiary)
                        Spacer()
                        Button {
                            store.openAppEditor(.new(addToWorkspace: true))
                        } label: {
                            Label("New", systemImage: "plus")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .buttonStyle(.borderless)
                        .help("Create a new app and add it to the selected setup")
                    }

                    ManagementHint("The + button adds to the selected setup: \(store.selectedWorkspace.name). The ⋯ menu edits or removes the preset.")
                        .fixedSize(horizontal: false, vertical: true)

                    if store.apps.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "square.stack.3d.up")
                                .font(.system(size: 22, weight: .light))
                                .foregroundStyle(.tertiary)
                            Text("No Apps in the Catalog")
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(20)
                    } else {
                        VStack(spacing: 5) {
                            ForEach(store.apps) { app in
                                appRow(app)
                            }
                        }
                    }
                }
                .padding(14)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WTTheme.sidebar)
    }

    private func appRow(_ app: AppDefinition) -> some View {
        HStack(spacing: 8) {
            Button {
                store.openAppEditor(.edit(app.id))
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: app.symbol)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.accentColor.opacity(0.9))
                        .frame(width: 15)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(app.name)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                        Text(app.subtitle)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer(minLength: 2)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Edit preset")

            Button {
                store.addApp(app)
            } label: {
                Image(systemName: "plus.circle")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 20, height: 20)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Add \(app.name) to the selected setup")

            Menu {
                Button("Edit…") { store.openAppEditor(.edit(app.id)) }
                Button("Delete", role: .destructive) { store.deleteAppDefinition(app.id) }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .opacity(0.7)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Color.white.opacity(0.035)))
        .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(WTTheme.border, lineWidth: 1))
    }
}

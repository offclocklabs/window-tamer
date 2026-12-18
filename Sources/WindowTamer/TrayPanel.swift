import SwiftUI
import AppKit

struct TrayPanelView: View {
    @ObservedObject var store: WindowTamerStore
    let onManage: () -> Void
    let onStart: () -> Void
    let onStop: () -> Void
    let onQuit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Rectangle().fill(WTTheme.border).frame(height: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("DISPLAYS")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                    if store.screens.isEmpty {
                        Text("No displays detected.")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        ForEach(store.screens) { screen in
                            screenCard(screen)
                        }
                    }
                    Text("Displays without a setup stay free — Window Tamer never touches their windows.")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
                .padding(12)
            }
            Rectangle().fill(WTTheme.border).frame(height: 1)
            footer
        }
        .frame(width: 420, height: 580)
        .background(WTTheme.sidebar)
        .preferredColorScheme(.dark)
        .onAppear { store.refreshAccessibility() }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.accentColor.opacity(0.18))
                    .frame(width: 32, height: 32)
                Image(systemName: "rectangle.split.2x1")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.accentColor)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Window Tamer")
                    .font(.system(size: 16, weight: .bold))
                HStack(spacing: 5) {
                    Circle()
                        .fill(store.isRunning ? Color.green : Color.secondary.opacity(0.6))
                        .frame(width: 6, height: 6)
                    Text(store.isRunning ? "Active on assigned displays" : "Stopped")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button {
                store.openSetupsPage()
                onManage()
            } label: {
                Label("Manage…", systemImage: "slider.horizontal.3")
                    .font(.system(size: 11, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help("Open the setup, app, and pane manager")
        }
        .padding(14)
    }

    private func screenCard(_ screen: DisplayInfo) -> some View {
        let workspace = store.workspace(for: screen)
        return HStack(alignment: .center, spacing: 12) {
            Button {
                if let workspace {
                    store.openSetup(workspace.id)
                } else {
                    store.openSetupsPage()
                }
                onManage()
            } label: {
                Group {
                    if let workspace, !workspace.root.isEmptyOrganization {
                        LayoutMiniPreview(root: workspace.root)
                    } else {
                        miniEmpty
                    }
                }
                .frame(width: 150, height: 86)
                .background(Color.black.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(WTTheme.strongBorder, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .help("Click to manage this setup")

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 5) {
                    Image(systemName: screen.isBuiltIn ? "laptopcomputer" : "display")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(screen.name)
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                }
                Text("\(Int(screen.frame.width)) × \(Int(screen.frame.height))")
                    .font(.system(size: 9.5))
                    .foregroundStyle(.tertiary)

                Menu {
                    Button("Free — no setup") {
                        store.assignWorkspace(nil, to: screen)
                    }
                    Divider()
                    ForEach(store.workspaces) { item in
                        Button {
                            store.assignWorkspace(item.id, to: screen)
                        } label: {
                            if item.id == workspace?.id {
                                Label(item.name, systemImage: "checkmark")
                            } else {
                                Text(item.name)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: workspace == nil ? "minus.circle" : "rectangle.stack")
                            .font(.system(size: 10, weight: .medium))
                        Text(workspace?.name ?? "Free")
                            .font(.system(size: 11, weight: .medium))
                            .lineLimit(1)
                        Spacer(minLength: 2)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 8, weight: .semibold))
                    }
                    .foregroundStyle(workspace == nil ? Color.secondary : Color.white.opacity(0.9))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color.white.opacity(0.06))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(WTTheme.border, lineWidth: 1)
                    )
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize(horizontal: false, vertical: true)
                .help("Choose this display’s setup")

                Text(cardSubtitle(workspace))
                    .font(.system(size: 9.5))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.035))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(WTTheme.border, lineWidth: 1)
        )
    }

    private var miniEmpty: some View {
        ZStack {
            Color.clear
            VStack(spacing: 4) {
                Image(systemName: "display")
                    .font(.system(size: 18, weight: .light))
                    .foregroundStyle(.secondary)
                Text("No Setup")
                    .font(.system(size: 9.5))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func cardSubtitle(_ workspace: Workspace?) -> String {
        guard let workspace else { return "Free — Window Tamer won’t touch this display" }
        if workspace.root.isEmptyOrganization { return "Empty setup" }
        let count = store.paneNodes(in: workspace.root).count
        return count == 1 ? "1 pane" : "\(count) panes"
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !store.accessibilityTrusted {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text("Accessibility permission is required to move app windows.")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    Button("Permissions…") {
                        store.requestAccessibility()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .padding(9)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.orange.opacity(0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color.orange.opacity(0.3), lineWidth: 1)
                )
            }

            HStack(spacing: 8) {
                Button(action: onStart) {
                    Label(store.isRunning ? "Start / Apply" : "Start",
                          systemImage: "play.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .help(store.isRunning
                      ? "Reapply setups and open any missing apps"
                      : "Open missing apps and position each window on its display")

                if store.isRunning {
                    Button(action: onStop) {
                        Label("Stop", systemImage: "stop.fill")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .help("Return app windows to their original positions")
                }
            }

            HStack(alignment: .center) {
                Text(store.isRunning
                     ? "Active. Click Start / Apply to reapply layouts and open missing apps."
                     : "Starts assigned setups, opens missing apps, and positions each window on its display.")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Button("Quit") { onQuit() }
                    .buttonStyle(.link)
                    .font(.system(size: 10.5))
            }
        }
        .padding(14)
    }
}

// MARK: - Miniature layout preview

struct LayoutMiniPreview: View {
    let root: LayoutNode

    var body: some View {
        GeometryReader { proxy in
            mini(root, size: proxy.size)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .padding(4)
    }

    private func mini(_ node: LayoutNode, size: CGSize) -> AnyView {
        if let pane = node.pane {
            return AnyView(
                ZStack {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(paneColor(pane.kind))
                    VStack(spacing: 2) {
                        Image(systemName: pane.kind.symbol)
                            .font(.system(size: min(13, max(8, size.height * 0.24)), weight: .medium))
                        if size.width > 58 {
                            Text(pane.displayTitle)
                                .font(.system(size: 7.5, weight: .semibold))
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .padding(.horizontal, 2)
                        }
                    }
                    .foregroundStyle(Color.white.opacity(0.92))
                    .padding(2)
                }
            )
        }
        let children = node.children
        if children.count == 2 {
            let weights = node.normalizedRatios()
            let first = CGFloat(weights.first ?? 0.5)
            let gap: CGFloat = 2
            if (node.axis ?? .horizontal) == .horizontal {
                let available = max(0, size.width - gap)
                let firstW = available * first
                let secondW = max(0, available - firstW)
                return AnyView(
                    HStack(spacing: gap) {
                        mini(children[0], size: CGSize(width: firstW, height: size.height))
                            .frame(width: firstW, height: size.height)
                        mini(children[1], size: CGSize(width: secondW, height: size.height))
                            .frame(width: secondW, height: size.height)
                    }
                    .frame(width: size.width, height: size.height, alignment: .leading)
                )
            } else {
                let available = max(0, size.height - gap)
                let firstH = available * first
                let secondH = max(0, available - firstH)
                return AnyView(
                    VStack(spacing: gap) {
                        mini(children[0], size: CGSize(width: size.width, height: firstH))
                            .frame(width: size.width, height: firstH)
                        mini(children[1], size: CGSize(width: size.width, height: secondH))
                            .frame(width: size.width, height: secondH)
                    }
                    .frame(width: size.width, height: size.height, alignment: .top)
                )
            }
        } else if children.count == 1 {
            return mini(children[0], size: size)
        }
        return AnyView(
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .strokeBorder(Color.white.opacity(0.18), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                .frame(width: size.width, height: size.height)
        )
    }

    private func paneColor(_ kind: PaneKind) -> Color {
        switch kind {
        case .app: return Color(red: 0.24, green: 0.43, blue: 0.80).opacity(0.72)
        case .terminal: return Color(red: 0.18, green: 0.55, blue: 0.38).opacity(0.72)
        case .web: return Color(red: 0.43, green: 0.35, blue: 0.80).opacity(0.72)
        }
    }
}

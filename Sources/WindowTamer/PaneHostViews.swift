import SwiftUI
import AppKit

// MARK: - Host window content for Terminal / Site panes

struct PaneHostRoot: View {
    @ObservedObject var node: LayoutNode

    var body: some View {
        if let pane = node.pane {
            PaneChromeView(node: node, pane: pane)
        } else {
            WTTheme.paneBody
        }
    }
}

struct PaneChromeView: View {
    @ObservedObject var node: LayoutNode
    @EnvironmentObject var store: WindowTamerStore
    let pane: PaneConfig

    private var isSelected: Bool { store.selectedPaneId == node.id }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(WTTheme.paneBody)
            .overlay(
                Rectangle()
                    .strokeBorder(isSelected ? Color.accentColor.opacity(0.75) : Color.clear,
                                  lineWidth: 1)
            )
    }

    @ViewBuilder
    private var content: some View {
        switch pane.kind {
        case .terminal:
            TerminalPaneView(command: pane.command, cwd: pane.cwd)
                .id(pane.restartKey)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .web:
            WebPaneContent(urlString: pane.url)
                .id(pane.restartKey)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .app:
            Color.black
        }
    }
}

// MARK: - Stacked app pane backing model

/// Observable bridge between the pane controller and the SwiftUI backdrop /
/// swap button. `controller` is always the visible stack item.
final class ExternalBackdropModel: ObservableObject {
    @Published var controller: ExternalAppController
    @Published var pane: PaneConfig

    init(controller: ExternalAppController, pane: PaneConfig) {
        self.controller = controller
        self.pane = pane
    }
}

struct ExternalPlaceholderView: View {
    @ObservedObject var model: ExternalBackdropModel

    var body: some View {
        ExternalPlaceholderContent(controller: model.controller)
    }
}

private struct ExternalPlaceholderContent: View {
    @ObservedObject var controller: ExternalAppController

    var body: some View {
        ZStack {
            WTTheme.paneBody
            switch controller.status {
            case .launching, .waiting:
                VStack(spacing: 10) {
                    ProgressView()
                        .controlSize(.small)
                    Text(controller.statusText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text("The app’s real window will be placed in this space.")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.tertiary)
                }
            case .failed(let message):
                VStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 24, weight: .light))
                        .foregroundStyle(.orange)
                    Text(message)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 360)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Try Again") {
                        controller.retry()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .padding(20)
            case .running:
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Stack swap button (floating in the pane's top-right corner)

struct AppStackSwapButton: View {
    @ObservedObject var model: ExternalBackdropModel
    let paneId: UUID
    @EnvironmentObject var store: WindowTamerStore
    @State private var hovering = false

    private var pane: PaneConfig { model.pane }
    private var stack: [AppStackItem] { pane.appStack }
    private var currentIndex: Int {
        guard !stack.isEmpty else { return 0 }
        return min(max(0, pane.appStackIndex), stack.count - 1)
    }
    private var currentItem: AppStackItem? {
        stack.isEmpty ? nil : stack[currentIndex]
    }
    private var nextItem: AppStackItem? {
        guard stack.count > 1 else { return nil }
        return stack[(currentIndex + 1) % stack.count]
    }

    var body: some View {
        if stack.count > 1 {
            Button {
                store.cycleAppStack(paneId)
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(hovering ? 1 : 0.92))
                    .frame(width: 30, height: 30)
                    .background(
                        Circle()
                            .fill(Color.black.opacity(hovering ? 0.78 : 0.58))
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(hovering ? 0.38 : 0.18), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .onHover { hovering = $0 }
            .help(helpText)
            .accessibilityLabel("Swap app in this space")
            .accessibilityValue(accessibilityValue)
        }
    }

    private var helpText: String {
        guard let next = nextItem else { return "" }
        return "Switch to \(next.displayName) — app \(currentIndex + 1) of \(stack.count)"
    }

    private var accessibilityValue: String {
        let current = currentItem?.displayName ?? "App"
        return "\(current), \(currentIndex + 1) of \(stack.count)"
    }
}

// MARK: - Empty organization

struct EmptyOrganizationView: View {
    @ObservedObject var store: WindowTamerStore
    let workspace: Workspace

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 58, height: 58)
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 24, weight: .light))
                    .foregroundStyle(Color.white.opacity(0.65))
            }

            VStack(spacing: 5) {
                Text("Empty Setup")
                    .font(.system(size: 18, weight: .semibold))
                Text("Choose an app to fill \(workspace.name). Terminals and websites live in Window Tamer panes; macOS apps are real windows positioned in the space — 100% native interaction.")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 440)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 6) {
                ForEach(store.apps) { app in
                    Button {
                        store.addApp(app, toWorkspaceID: workspace.id)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: app.symbol)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 20)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(app.name)
                                    .font(.system(size: 12.5, weight: .semibold))
                                Text(app.subtitle)
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            }
                            Spacer(minLength: 16)
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(Color.accentColor)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(width: 360)
                        .background(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color.white.opacity(0.055))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(WTTheme.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    store.openAppEditor(.new(addToWorkspace: true))
                } label: {
                    Label("Create New App…", systemImage: "plus")
                        .font(.system(size: 11.5, weight: .medium))
                }
                .buttonStyle(.link)
                .padding(.top, 2)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(WTTheme.windowBackground)
    }
}

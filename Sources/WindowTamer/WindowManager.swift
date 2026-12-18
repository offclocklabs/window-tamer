import AppKit
import SwiftUI
import Combine

// MARK: - Window helpers

final class KeyableWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

/// Borderless, non-activating panel floating just above the active app
/// window to host the stacked-app swap button.
final class SwapButtonPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

final class PaneHostWindowController: NSObject, NSWindowDelegate {
    let nodeId: UUID
    let restartKey: String
    let node: LayoutNode
    private let window: KeyableWindow
    private let store: WindowTamerStore

    init(node: LayoutNode, pane: PaneConfig, store: WindowTamerStore) {
        self.nodeId = node.id
        self.restartKey = pane.restartKey
        self.node = node
        self.store = store
        window = KeyableWindow(contentRect: .zero,
                               styleMask: [.borderless],
                               backing: .buffered,
                               defer: false)
        super.init()
        window.isOpaque = true
        window.backgroundColor = WTTheme.nsWindowBackground
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        window.isRestorable = false
        window.delegate = self

        let hosting = NSHostingView(rootView: PaneHostRoot(node: node).environmentObject(store))
        hosting.autoresizingMask = [.width, .height]
        hosting.sizingOptions = []
        window.contentView = hosting
    }

    func setFrame(_ rect: CGRect) {
        guard window.frame != rect else { return }
        window.setFrame(rect, display: true)
        window.contentView?.frame = CGRect(origin: .zero, size: rect.size)
    }

    func show() {
        if !window.isVisible {
            window.orderFront(nil)
        }
    }

    func hide() {
        window.orderOut(nil)
    }

    func close() {
        window.delegate = nil
        window.orderOut(nil)
        window.close()
    }

    func windowDidBecomeKey(_ notification: Notification) {
        store.selectPane(nodeId)
    }
}

// MARK: - Gutter

final class GutterWindowController: NSObject {
    private let splitId: UUID
    private let window: GutterWindow
    private let view: GutterView

    init(splitId: UUID, axis: SplitAxis, rect: CGRect, contentLength: CGFloat, store: WindowTamerStore) {
        self.splitId = splitId
        window = GutterWindow(contentRect: rect,
                              styleMask: [.borderless],
                              backing: .buffered,
                              defer: false)
        view = GutterView(frame: CGRect(origin: .zero, size: rect.size),
                          axis: axis,
                          contentLength: contentLength)
        super.init()
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        window.isRestorable = false
        window.ignoresMouseEvents = false
        view.autoresizingMask = [.width, .height]
        window.contentView = view

        view.initialRatio = { [weak store] in
            store?.findNodeAnywhere(splitId)?.normalizedRatios().first ?? 0.5
        }
        view.onRatio = { [weak store] ratio in
            store?.setRatios(splitId, ratios: [ratio, 1 - ratio], persist: false)
        }
        view.onEnd = { [weak store] in
            guard let store, let node = store.findNodeAnywhere(splitId) else { return }
            store.setRatios(splitId, ratios: node.normalizedRatios(), persist: true)
        }
        view.onReset = { [weak store] in
            store?.resetRatios(splitId)
        }
    }

    func update(rect: CGRect, contentLength: CGFloat, axis: SplitAxis) {
        view.axis = axis
        view.contentLength = contentLength
        view.needsDisplay = true
        if window.frame != rect {
            window.setFrame(rect, display: true)
            view.frame = CGRect(origin: .zero, size: rect.size)
        }
    }

    func show() {
        if !window.isVisible {
            window.orderFront(nil)
        }
    }

    func hide() {
        window.orderOut(nil)
    }

    func close() {
        window.orderOut(nil)
        window.close()
    }
}

final class GutterWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class GutterView: NSView {
    var axis: SplitAxis
    var contentLength: CGFloat
    var initialRatio: (() -> Double)?
    var onRatio: ((Double) -> Void)?
    var onEnd: (() -> Void)?
    var onReset: (() -> Void)?

    private var hovering = false
    private var dragging = false
    private var dragStartPoint: CGPoint?
    private var dragStartRatio: Double = 0.5
    private var trackingArea: NSTrackingArea?

    init(frame: NSRect, axis: SplitAxis, contentLength: CGFloat) {
        self.axis = axis
        self.contentLength = contentLength
        super.init(frame: frame)
        wantsLayer = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var acceptsFirstResponder: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(rect: bounds,
                                  options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                  owner: self,
                                  userInfo: nil)
        addTrackingArea(area)
        trackingArea = area
    }

    override func resetCursorRects() {
        let cursor: NSCursor = axis == .horizontal ? .resizeLeftRight : .resizeUpDown
        addCursorRect(bounds, cursor: cursor)
    }

    override func mouseEntered(with event: NSEvent) {
        hovering = true
        needsDisplay = true
    }

    override func mouseExited(with event: NSEvent) {
        hovering = false
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        WTTheme.nsGap.setFill()
        bounds.fill()
        let active = hovering || dragging
        let handle: NSRect
        if axis == .horizontal {
            handle = NSRect(x: bounds.midX - 1.5, y: bounds.midY - 22, width: 3, height: 44)
        } else {
            handle = NSRect(x: bounds.midX - 22, y: bounds.midY - 1.5, width: 44, height: 3)
        }
        let path = NSBezierPath(roundedRect: handle, xRadius: 1.5, yRadius: 1.5)
        NSColor.white.withAlphaComponent(active ? 0.5 : 0.18).setFill()
        path.fill()
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 {
            onReset?()
            return
        }
        dragging = true
        dragStartPoint = NSEvent.mouseLocation
        dragStartRatio = initialRatio?() ?? 0.5
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard dragging, let start = dragStartPoint, contentLength > 1 else { return }
        let point = NSEvent.mouseLocation
        let delta = axis == .horizontal ? (point.x - start.x) : -(point.y - start.y)
        let proposed = dragStartRatio + Double(delta / contentLength)
        let minFraction = max(0.05, min(0.42, Double(110.0 / contentLength)))
        let clamped = min(1 - minFraction, max(minFraction, proposed))
        onRatio?(clamped)
    }

    override func mouseUp(with event: NSEvent) {
        guard dragging else { return }
        dragging = false
        dragStartPoint = nil
        needsDisplay = true
        onEnd?()
    }
}

// MARK: - External app pane

final class ExternalPaneUIController {
    let paneId: UUID
    private let store: WindowTamerStore
    private(set) var pane: PaneConfig
    private let backdropModel: ExternalBackdropModel
    private let backdropWindow: KeyableWindow
    private var swapPanel: SwapButtonPanel?
    private var controllers: [String: ExternalAppController] = [:]
    private var activeKey: String = ""
    private var lastPaneRect: CGRect = .zero
    private(set) var isShown = false

    init(node: LayoutNode, pane: PaneConfig, store: WindowTamerStore) {
        self.paneId = node.id
        self.store = store

        var normalized = pane
        normalized.normalizeAppStack()
        self.pane = normalized

        let items = normalized.appStack
        var initialControllers: [String: ExternalAppController] = [:]
        for item in items where initialControllers[item.signature] == nil {
            initialControllers[item.signature] = ExternalAppController(
                paneId: node.id,
                config: normalized.paneConfig(for: item)
            )
        }
        let index = min(max(0, normalized.appStackIndex), max(0, items.count - 1))
        let initialKey = items[index].signature
        self.controllers = initialControllers
        self.activeKey = initialKey

        let active = initialControllers[initialKey]!
        self.backdropModel = ExternalBackdropModel(controller: active, pane: normalized)

        let backdrop = KeyableWindow(contentRect: .zero,
                                     styleMask: [.borderless],
                                     backing: .buffered,
                                     defer: false)
        self.backdropWindow = backdrop
        backdrop.isOpaque = true
        backdrop.backgroundColor = WTTheme.nsWindowBackground
        backdrop.hasShadow = false
        backdrop.isReleasedWhenClosed = false
        backdrop.tabbingMode = .disallowed
        backdrop.isRestorable = false
        let hosting = NSHostingView(rootView: ExternalPlaceholderView(model: backdropModel).environmentObject(store))
        hosting.autoresizingMask = [.width, .height]
        hosting.sizingOptions = []
        backdrop.contentView = hosting

        for (key, controller) in controllers {
            controller.onStateChange = { [weak self, weak controller] in
                guard let self, let controller,
                      self.activeKey == key,
                      self.backdropModel.controller === controller else { return }
                self.refreshBackdrop()
            }
        }
    }

    // MARK: Reconciliation

    func update(pane newPane: PaneConfig, paneRect: CGRect, toAX: @escaping (CGRect) -> CGRect) {
        var normalized = newPane
        normalized.normalizeAppStack()
        let items = normalized.appStack
        let desiredKeys = Set(items.map(\.signature))

        for (key, controller) in Array(controllers) where !desiredKeys.contains(key) {
            controller.onStateChange = nil
            controller.stop(restore: true)
            controllers.removeValue(forKey: key)
        }

        var createdKeys = Set<String>()
        for item in items {
            let key = item.signature
            if controllers[key] == nil {
                let controller = ExternalAppController(
                    paneId: paneId,
                    config: normalized.paneConfig(for: item)
                )
                controllers[key] = controller
                createdKeys.insert(key)
                controller.onStateChange = { [weak self, weak controller] in
                    guard let self, let controller,
                          self.activeKey == key,
                          self.backdropModel.controller === controller else { return }
                    self.refreshBackdrop()
                }
            }
        }

        let index = min(max(0, normalized.appStackIndex), max(0, items.count - 1))
        normalized.appStackIndex = index
        normalized.normalizeAppStack()
        let activeItem = normalized.appStack[index]
        let newActiveKey = activeItem.signature
        guard let newActive = controllers[newActiveKey] else { return }

        let wasShown = isShown
        let previousActiveKey: String? = wasShown ? activeKey : nil
        let previousRect = lastPaneRect
        let rectChanged = !wasShown || previousRect != paneRect

        self.pane = normalized
        self.activeKey = newActiveKey
        self.isShown = true
        self.lastPaneRect = paneRect
        backdropModel.pane = normalized
        if backdropModel.controller !== newActive {
            backdropModel.controller = newActive
        }

        if !wasShown || previousRect != paneRect {
            setBackdropFrame(paneRect)
        }
        if !backdropWindow.isVisible {
            backdropWindow.orderFront(nil)
        }
        refreshBackdrop()
        updateSwapPanel(paneRect: paneRect)

        let axRect = toAX(paneRect)
        let activeChanged = wasShown && activeKeyChanged(previous: previousActiveKey, current: newActiveKey)

        // Put away / warm up the non-visible apps in this space first.
        for item in items {
            let key = item.signature
            guard key != newActiveKey, let controller = controllers[key] else { continue }
            if !wasShown || createdKeys.contains(key) || previousActiveKey == key {
                controller.present(bodyAXRect: axRect, visible: false)
            }
        }

        let activeIsNew = !wasShown || createdKeys.contains(newActiveKey) || previousActiveKey != newActiveKey
        if activeIsNew {
            // Only explicit swaps / active-app changes steal focus.
            newActive.present(bodyAXRect: axRect, visible: true, activate: activeChanged)
        } else if rectChanged {
            // Gutter drags resize the visible app without raising it over
            // the gutter window.
            newActive.updateBodyRect(axRect)
        }
    }

    private func activeKeyChanged(previous: String?, current: String) -> Bool {
        guard let previous else { return false }
        return previous != current
    }

    private func setBackdropFrame(_ rect: CGRect) {
        if backdropWindow.frame != rect {
            backdropWindow.setFrame(rect, display: true)
            backdropWindow.contentView?.frame = CGRect(origin: .zero, size: rect.size)
        }
    }

    private func ensureSwapPanel() -> SwapButtonPanel {
        if let swapPanel { return swapPanel }
        let panel = SwapButtonPanel(contentRect: CGRect(x: 0, y: 0, width: 34, height: 34),
                                    styleMask: [.borderless, .nonactivatingPanel],
                                    backing: .buffered,
                                    defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.tabbingMode = .disallowed
        panel.isRestorable = false
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.normal.rawValue + 1)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.animationBehavior = .none

        let hosting = NSHostingView(rootView: AppStackSwapButton(model: backdropModel, paneId: paneId)
            .environmentObject(store))
        hosting.frame = CGRect(x: 0, y: 0, width: 34, height: 34)
        hosting.autoresizingMask = [.width, .height]
        hosting.sizingOptions = []
        panel.contentView = hosting
        swapPanel = panel
        return panel
    }

    private func updateSwapPanel(paneRect: CGRect) {
        guard isShown, pane.appStack.count > 1 else {
            swapPanel?.orderOut(nil)
            return
        }
        let size = CGSize(width: 34, height: 34)
        let margin: CGFloat = 6
        guard paneRect.width >= size.width + margin * 2,
              paneRect.height >= size.height + margin * 2 else {
            swapPanel?.orderOut(nil)
            return
        }
        let panel = ensureSwapPanel()
        let frame = CGRect(x: paneRect.maxX - size.width - margin,
                           y: paneRect.maxY - size.height - margin,
                           width: size.width,
                           height: size.height)
        if panel.frame != frame {
            panel.setFrame(frame, display: true)
        }
        panel.contentView?.frame = CGRect(origin: .zero, size: frame.size)
        if !panel.isVisible {
            panel.orderFront(nil)
        }
    }

    func refreshBackdrop() {
        guard isShown else {
            backdropWindow.orderOut(nil)
            return
        }
        if backdropModel.controller.status == .running {
            // While the real app is running, keep the backdrop BELOW normal
            // windows. Ordering a normal-level backdrop to the front would
            // cover the app window (and look like a black screen) whenever a
            // store change triggers a reconcile.
            backdropWindow.level = NSWindow.Level(rawValue: NSWindow.Level.normal.rawValue - 1)
            backdropWindow.orderFront(nil)
        } else {
            // Loading / error state: show the placeholder above other windows
            // so the message/retry button is visible inside the pane.
            backdropWindow.level = .normal
            backdropWindow.orderFront(nil)
        }
    }

    func retryIfFailed() {
        for controller in controllers.values {
            if case .failed = controller.status {
                controller.retry()
            }
        }
    }

    func pauseForSystemLock() {
        for controller in controllers.values {
            controller.pauseForSystemLock()
        }
    }

    func resumeAfterSystemUnlock() {
        for controller in controllers.values {
            controller.resumeAfterSystemUnlock()
        }
    }

    func stop(restore: Bool) {
        isShown = false
        for controller in controllers.values {
            controller.onStateChange = nil
            controller.stop(restore: restore)
        }
        controllers.removeAll()
        swapPanel?.orderOut(nil)
        swapPanel?.close()
        swapPanel = nil
        backdropWindow.orderOut(nil)
        backdropWindow.close()
    }
}

// MARK: - Empty setup window

final class EmptyWorkspaceWindowController: NSObject {
    let workspaceId: UUID
    private let window: KeyableWindow

    init(store: WindowTamerStore, workspace: Workspace) {
        workspaceId = workspace.id
        window = KeyableWindow(contentRect: .zero,
                               styleMask: [.borderless],
                               backing: .buffered,
                               defer: false)
        super.init()
        window.isOpaque = true
        window.backgroundColor = WTTheme.nsWindowBackground
        window.hasShadow = true
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        window.isRestorable = false
        let hosting = NSHostingView(rootView: EmptyOrganizationView(store: store, workspace: workspace).environmentObject(store))
        hosting.autoresizingMask = [.width, .height]
        hosting.sizingOptions = []
        window.contentView = hosting
    }

    func show(centeredIn workspaceRect: CGRect) {
        let width = min(640, max(360, workspaceRect.width - 40))
        let height = min(500, max(280, workspaceRect.height - 40))
        let frame = CGRect(x: workspaceRect.midX - width / 2,
                           y: workspaceRect.midY - height / 2,
                           width: width,
                           height: height)
        if window.frame != frame {
            window.setFrame(frame, display: true)
            window.contentView?.frame = CGRect(origin: .zero, size: frame.size)
        }
        if !window.isVisible {
            window.orderFront(nil)
        }
    }

    func hide() {
        window.orderOut(nil)
    }

    func close() {
        window.orderOut(nil)
        window.close()
    }
}

// MARK: - Window manager / layout engine

final class WindowManager: NSObject, ObservableObject {
    let store: WindowTamerStore
    private let paneGap: CGFloat = 10

    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var managementWindow: KeyableWindow?

    private var paneHosts: [UUID: PaneHostWindowController] = [:]
    private var externalPanes: [UUID: ExternalPaneUIController] = [:]
    private var gutters: [UUID: GutterWindowController] = [:]
    private var emptyWindows: [UUID: EmptyWorkspaceWindowController] = [:]

    private var reconciling = false
    private var pendingReconcile = false
    private var retryFailedOnce = false
    private var shuttingDown = false
    private var systemSuspended = false
    private var workspaceLifecycleObservers: [NSObjectProtocol] = []
    private var distributedLifecycleObservers: [NSObjectProtocol] = []
    private var cancellables = Set<AnyCancellable>()

    deinit {
        for token in workspaceLifecycleObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(token)
        }
        for token in distributedLifecycleObservers {
            DistributedNotificationCenter.default().removeObserver(token)
        }
    }

    init(store: WindowTamerStore) {
        self.store = store
        super.init()
    }

    // MARK: Setup

    func start() {
        refreshDisplays()
        buildMenuBarItem()
        observeSystemLifecycle()

        store.onPaneRemoved = { [weak self] paneId in
            self?.handlePaneRemoved(paneId)
        }
        store.objectWillChange
            .sink { [weak self] _ in
                DispatchQueue.main.async { self?.reconcile() }
            }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    guard let self, !self.systemSuspended else { return }
                    self.refreshDisplays()
                    self.reconcile()
                }
            }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.store.refreshAccessibility()
            }
            .store(in: &cancellables)
        store.$managementPage
            .dropFirst()
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    guard let self, self.managementWindow?.isVisible != true else { return }
                    self.showManagementWindow()
                }
            }
            .store(in: &cancellables)

        reconcile()

        // Show the new menu bar panel once after upgrading from the old
        // sidebar-based version so the change is easy to discover.
        let introKey = "WindowTamer.didShowMenuBarIntro.v1"
        if !UserDefaults.standard.bool(forKey: introKey) {
            UserDefaults.standard.set(true, forKey: introKey)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                self?.togglePopover(nil)
            }
        }
    }

    // MARK: System lifecycle (lock / sleep / wake)

    private func observeSystemLifecycle() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        let suspendNames: [Notification.Name] = [
            NSWorkspace.willSleepNotification,
            NSWorkspace.screensDidSleepNotification,
            NSWorkspace.sessionDidResignActiveNotification,
        ]
        let resumeNames: [Notification.Name] = [
            NSWorkspace.didWakeNotification,
            NSWorkspace.screensDidWakeNotification,
            NSWorkspace.sessionDidBecomeActiveNotification,
        ]
        for name in suspendNames {
            let token = workspaceCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.systemDidSuspend()
            }
            workspaceLifecycleObservers.append(token)
        }
        for name in resumeNames {
            let token = workspaceCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.systemDidResume()
            }
            workspaceLifecycleObservers.append(token)
        }
        let distributed = DistributedNotificationCenter.default()
        let lockToken = distributed.addObserver(forName: Notification.Name("com.apple.screenIsLocked"),
                                                object: nil,
                                                queue: .main) { [weak self] _ in
            self?.systemDidSuspend()
        }
        distributedLifecycleObservers.append(lockToken)
        let unlockToken = distributed.addObserver(forName: Notification.Name("com.apple.screenIsUnlocked"),
                                                  object: nil,
                                                  queue: .main) { [weak self] _ in
            self?.systemDidResume()
        }
        distributedLifecycleObservers.append(unlockToken)
    }

    private func systemDidSuspend() {
        guard !shuttingDown else { return }
        guard !systemSuspended else { return }
        systemSuspended = true
        for external in externalPanes.values {
            external.pauseForSystemLock()
        }
    }

    private func systemDidResume() {
        guard !shuttingDown else { return }
        // Wake notifications can arrive while the lock screen is still up.
        // Wait for the actual unlock/session-active notification.
        guard !isSystemScreenLocked() else { return }
        systemSuspended = false
        for external in externalPanes.values {
            external.resumeAfterSystemUnlock()
        }
        refreshDisplays()
        reconcile()
    }

    private func refreshDisplays() {
        let infos: [DisplayInfo] = NSScreen.screens.map { screen in
            let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
            let displayID = number?.uint32Value ?? 0
            let cf = CGDisplayCreateUUIDFromDisplayID(displayID)?.takeRetainedValue()
            let uuid = cf.flatMap { CFUUIDCreateString(nil, $0) as String? } ?? "display-\(displayID)"
            return DisplayInfo(id: uuid,
                               name: screen.localizedName,
                               frame: screen.frame,
                               visibleFrame: screen.visibleFrame,
                               isBuiltIn: CGDisplayIsBuiltin(displayID) != 0,
                               isMain: screen === NSScreen.main)
        }
        store.updateScreens(infos)
    }

    // MARK: Menu bar

    private func buildMenuBarItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            let image = NSImage(systemSymbolName: "rectangle.split.2x1", accessibilityDescription: "Window Tamer")
            image?.isTemplate = true
            button.image = image
            button.toolTip = "Window Tamer"
            button.target = self
            button.action = #selector(togglePopover(_:))
        }
        statusItem = item

        let pop = NSPopover()
        pop.behavior = .transient
        pop.animates = true
        pop.appearance = NSAppearance(named: .darkAqua)
        popover = pop
    }

    @objc private func togglePopover(_ sender: Any?) {
        guard let popover, let button = statusItem?.button else { return }
        if popover.isShown {
            popover.performClose(sender)
            return
        }
        store.refreshAccessibility()
        let root = TrayPanelView(
            store: store,
            onManage: { [weak self] in
                self?.popover?.performClose(nil)
                self?.showManagementWindow()
            },
            onStart: { [weak self] in self?.startAll() },
            onStop: { [weak self] in self?.stopAll() },
            onQuit: { NSApp.terminate(nil) }
        )
        let controller = NSHostingController(rootView: root)
        controller.view.frame = NSRect(x: 0, y: 0, width: 420, height: 580)
        popover.contentViewController = controller
        popover.contentSize = NSSize(width: 420, height: 580)
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    // MARK: Start / stop

    func startAll() {
        store.refreshAccessibility()
        if !AXIsProcessTrusted() {
            store.requestAccessibility()
        }
        retryFailedOnce = true
        if !store.isRunning {
            store.isRunning = true
        }
        reconcile()
    }

    func stopAll() {
        if store.isRunning {
            store.isRunning = false
        }
        reconcile()
    }

    // MARK: Geometry

    private var primaryScreenHeight: CGFloat {
        let screen = NSScreen.screens.first(where: { abs($0.frame.origin.x) < 0.5 && abs($0.frame.origin.y) < 0.5 })
            ?? NSScreen.screens.first
        return screen?.frame.height ?? 0
    }

    private func toAX(_ rect: CGRect) -> CGRect {
        CGRect(x: rect.minX,
               y: primaryScreenHeight - rect.maxY,
               width: rect.width,
               height: rect.height)
    }

    private struct LeafPlacement {
        let node: LayoutNode
        let rect: CGRect
    }

    private struct GutterPlacement {
        let splitId: UUID
        let rect: CGRect
        let contentLength: CGFloat
        let axis: SplitAxis
    }

    private func computeLayout(node: LayoutNode,
                               in rect: CGRect,
                               leaves: inout [LeafPlacement],
                               gutters: inout [GutterPlacement]) {
        let children = node.children
        if children.count == 2 {
            let weights = node.normalizedRatios()
            let first = CGFloat(weights.first ?? 0.5)
            let axis = node.axis ?? .horizontal
            if axis == .horizontal {
                let available = max(1, rect.width - paneGap)
                let firstWidth = available * first
                let firstRect = CGRect(x: rect.minX, y: rect.minY, width: firstWidth, height: rect.height)
                let gutterRect = CGRect(x: rect.minX + firstWidth, y: rect.minY, width: paneGap, height: rect.height)
                let secondRect = CGRect(x: rect.minX + firstWidth + paneGap,
                                        y: rect.minY,
                                        width: available - firstWidth,
                                        height: rect.height)
                gutters.append(GutterPlacement(splitId: node.id,
                                               rect: gutterRect,
                                               contentLength: available,
                                               axis: .horizontal))
                computeLayout(node: children[0], in: firstRect, leaves: &leaves, gutters: &gutters)
                computeLayout(node: children[1], in: secondRect, leaves: &leaves, gutters: &gutters)
            } else {
                let available = max(1, rect.height - paneGap)
                let firstHeight = available * first
                let firstRect = CGRect(x: rect.minX, y: rect.maxY - firstHeight, width: rect.width, height: firstHeight)
                let gutterRect = CGRect(x: rect.minX,
                                        y: rect.maxY - firstHeight - paneGap,
                                        width: rect.width,
                                        height: paneGap)
                let secondRect = CGRect(x: rect.minX,
                                        y: rect.minY,
                                        width: rect.width,
                                        height: available - firstHeight)
                gutters.append(GutterPlacement(splitId: node.id,
                                               rect: gutterRect,
                                               contentLength: available,
                                               axis: .vertical))
                computeLayout(node: children[0], in: firstRect, leaves: &leaves, gutters: &gutters)
                computeLayout(node: children[1], in: secondRect, leaves: &leaves, gutters: &gutters)
            }
        } else if children.count == 1 {
            computeLayout(node: children[0], in: rect, leaves: &leaves, gutters: &gutters)
        } else if node.pane != nil {
            leaves.append(LeafPlacement(node: node, rect: rect))
        }
    }

    // MARK: Reconcile

    private func reconcile() {
        guard !shuttingDown, !systemSuspended else { return }
        if reconciling {
            pendingReconcile = true
            return
        }
        reconciling = true
        defer {
            reconciling = false
            if pendingReconcile {
                pendingReconcile = false
                reconcile()
            }
        }

        guard store.isRunning else {
            stopManaged(restore: true)
            return
        }

        var leaves: [LeafPlacement] = []
        var gutterPlacements: [GutterPlacement] = []
        var emptyPlacements: [(workspace: Workspace, rect: CGRect)] = []

        for display in store.screens {
            guard let workspace = store.workspace(for: display) else { continue }
            let screenRect = display.visibleFrame
            guard screenRect.width > 80, screenRect.height > 80 else { continue }
            if workspace.root.isEmptyOrganization {
                emptyPlacements.append((workspace, screenRect))
                continue
            }
            computeLayout(node: workspace.root, in: screenRect, leaves: &leaves, gutters: &gutterPlacements)
        }

        let shouldRetry = retryFailedOnce
        retryFailedOnce = false

        syncHostPanes(leaves: leaves)
        syncGutters(gutterPlacements)
        syncExternalPanes(leaves: leaves, retryFailed: shouldRetry)
        syncEmptyWindows(emptyPlacements)
    }

    private func handlePaneRemoved(_ paneId: UUID) {
        if let external = externalPanes.removeValue(forKey: paneId) {
            external.stop(restore: true)
        }
        if let host = paneHosts.removeValue(forKey: paneId) {
            host.close()
        }
    }

    // MARK: Host panels (Terminal / Site)

    private func syncHostPanes(leaves: [LeafPlacement]) {
        var desired: [UUID: (node: LayoutNode, pane: PaneConfig, rect: CGRect)] = [:]
        for leaf in leaves {
            guard let pane = leaf.node.pane, pane.kind == .terminal || pane.kind == .web else { continue }
            desired[leaf.node.id] = (leaf.node, pane, leaf.rect)
        }

        for (id, host) in paneHosts {
            let matches = desired[id].map { $0.pane.restartKey == host.restartKey } ?? false
            if !matches {
                host.close()
                paneHosts.removeValue(forKey: id)
            }
        }

        for (id, item) in desired {
            if let host = paneHosts[id], host.restartKey == item.pane.restartKey {
                host.setFrame(item.rect)
                host.show()
            } else {
                let host = PaneHostWindowController(node: item.node, pane: item.pane, store: store)
                paneHosts[id] = host
                host.setFrame(item.rect)
                host.show()
            }
        }
    }

    // MARK: Gutters

    private func syncGutters(_ placements: [GutterPlacement]) {
        let desiredIds = Set(placements.map { $0.splitId })
        for (id, gutter) in gutters where !desiredIds.contains(id) {
            gutter.close()
            gutters.removeValue(forKey: id)
        }
        for placement in placements {
            if let gutter = gutters[placement.splitId] {
                gutter.update(rect: placement.rect, contentLength: placement.contentLength, axis: placement.axis)
                gutter.show()
            } else {
                let gutter = GutterWindowController(splitId: placement.splitId,
                                                    axis: placement.axis,
                                                    rect: placement.rect,
                                                    contentLength: placement.contentLength,
                                                    store: store)
                gutters[placement.splitId] = gutter
                gutter.show()
            }
        }
    }

    // MARK: External app panels

    private func syncExternalPanes(leaves: [LeafPlacement], retryFailed: Bool) {
        var desired: [UUID: (node: LayoutNode, pane: PaneConfig, rect: CGRect)] = [:]
        for leaf in leaves {
            guard let pane = leaf.node.pane, pane.kind == .app else { continue }
            desired[leaf.node.id] = (leaf.node, pane, leaf.rect)
        }

        for (id, external) in Array(externalPanes) where desired[id] == nil {
            external.stop(restore: true)
            externalPanes.removeValue(forKey: id)
        }

        for (id, item) in desired {
            if let existing = externalPanes[id] {
                existing.update(pane: item.pane, paneRect: item.rect, toAX: toAX)
                if retryFailed {
                    existing.retryIfFailed()
                }
            } else {
                let external = ExternalPaneUIController(node: item.node, pane: item.pane, store: store)
                externalPanes[id] = external
                external.update(pane: item.pane, paneRect: item.rect, toAX: toAX)
                if retryFailed {
                    external.retryIfFailed()
                }
            }
        }
    }

    // MARK: Empty setups

    private func syncEmptyWindows(_ placements: [(workspace: Workspace, rect: CGRect)]) {
        let desiredIds = Set(placements.map { $0.workspace.id })
        for (id, window) in emptyWindows where !desiredIds.contains(id) {
            window.close()
            emptyWindows.removeValue(forKey: id)
        }
        for item in placements {
            if let existing = emptyWindows[item.workspace.id] {
                existing.show(centeredIn: item.rect)
            } else {
                let window = EmptyWorkspaceWindowController(store: store, workspace: item.workspace)
                emptyWindows[item.workspace.id] = window
                window.show(centeredIn: item.rect)
            }
        }
    }

    // MARK: Management window

    func showManagementWindow() {
        if managementWindow == nil {
            buildManagementWindow()
        }
        guard let window = managementWindow else { return }
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    func hideManagementWindow() {
        managementWindow?.orderOut(nil)
    }

    func showMainWindow() {
        showManagementWindow()
    }

    private func buildManagementWindow() {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
            ?? NSScreen.main
            ?? NSScreen.screens.first
        let visible = screen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        let width: CGFloat = 420
        let height = min(860, max(560, visible.height - 60))
        let frame = CGRect(x: visible.minX + 24,
                           y: visible.midY - height / 2,
                           width: width,
                           height: height)
        let window = KeyableWindow(contentRect: frame,
                                   styleMask: [.borderless],
                                   backing: .buffered,
                                   defer: false)
        window.isOpaque = true
        window.backgroundColor = WTTheme.nsWindowBackground
        window.hasShadow = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        window.isRestorable = false
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let host = NSHostingView(rootView: SidebarRoot(store: store, onClose: { [weak self] in
            self?.hideManagementWindow()
        }).environmentObject(store))
        host.frame = CGRect(origin: .zero, size: frame.size)
        host.autoresizingMask = [.width, .height]
        host.sizingOptions = []
        window.contentView = host
        managementWindow = window
    }

    // MARK: Stop / shutdown

    private func stopManaged(restore: Bool) {
        for (_, external) in externalPanes {
            external.stop(restore: restore)
        }
        externalPanes.removeAll()
        for (_, host) in paneHosts {
            host.close()
        }
        paneHosts.removeAll()
        for (_, gutter) in gutters {
            gutter.close()
        }
        gutters.removeAll()
        for (_, empty) in emptyWindows {
            empty.close()
        }
        emptyWindows.removeAll()
        retryFailedOnce = false
    }

    func shutdown() {
        shuttingDown = true
        store.onPaneRemoved = nil
        cancellables.removeAll()
        for token in workspaceLifecycleObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(token)
        }
        workspaceLifecycleObservers.removeAll()
        for token in distributedLifecycleObservers {
            DistributedNotificationCenter.default().removeObserver(token)
        }
        distributedLifecycleObservers.removeAll()
        popover?.performClose(nil)
        popover = nil
        if let statusItem {
            NSStatusBar.system.removeStatusItem(statusItem)
        }
        statusItem = nil
        stopManaged(restore: true)
        managementWindow?.orderOut(nil)
        managementWindow?.close()
        managementWindow = nil
    }
}

struct SidebarRoot: View {
    @ObservedObject var store: WindowTamerStore
    let onClose: () -> Void

    var body: some View {
        Group {
            switch store.managementPage {
            case .setups:
                SetupsHomeView(store: store, onClose: onClose)
            case .setup(let workspaceId):
                SetupDetailView(workspaceId: workspaceId, store: store, onClose: onClose)
                    .id(workspaceId)
            case .pane(let paneId):
                if let pane = store.paneConfig(for: paneId) {
                    PaneEditorPage(paneId: paneId, initial: pane, store: store, onClose: onClose)
                        .id(paneId)
                } else {
                    SetupsHomeView(store: store, onClose: onClose)
                }
            case .apps:
                AppsCatalogPage(store: store, onClose: onClose)
            case .appEditor(let mode):
                AppEditorPage(mode: mode, store: store, onClose: onClose)
                    .id(appEditorIdentity(mode))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(WTTheme.sidebar)
    }

    private func appEditorIdentity(_ mode: AppEditorMode) -> String {
        switch mode {
        case .new(let add): return "new-\(add)"
        case .edit(let id): return "edit-\(id.uuidString)"
        }
    }
}

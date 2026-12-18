import Foundation
import AppKit
import ApplicationServices
import Combine

enum ExternalAppStatus: Equatable {
    case launching
    case waiting
    case running
    case failed(String)
}

/// Owns one real macOS app window for an `.app` pane and tiles it into the
/// pane's body rectangle using Accessibility. The app keeps running natively;
/// Window Tamer never captures or mirrors its pixels.
final class ExternalAppController: ObservableObject {
    let paneId: UUID
    let config: PaneConfig

    @Published private(set) var status: ExternalAppStatus = .launching {
        didSet {
            if status != oldValue { onStateChange?() }
        }
    }

    var onStateChange: (() -> Void)?

    private struct Target {
        let app: NSRunningApplication
        let window: AXUIElement
        let originalFrame: CGRect
        let originalMinimized: Bool
        let originalHidden: Bool
    }

    private var target: Target?
    private var active = false
    private var visible = true
    private var activatePending = false
    private var hasStartedResolve = false
    private var bodyRect: CGRect?
    private var expectedAXFrame: CGRect?
    private var verifyWorkItem: DispatchWorkItem?
    private var resolveGeneration = 0
    private var resolveWorkItem: DispatchWorkItem?
    private var snapTimer: Timer?
    private var attempts = 0
    /// While the screen is locked / the session is asleep, Accessibility can
    /// temporarily stop reporting frames. Treat that as a pause, never as
    /// the user closing the window.
    private var systemPaused = false
    private var missingFrameChecks = 0

    init(paneId: UUID, config: PaneConfig) {
        self.paneId = paneId
        self.config = config
    }

    // MARK: Public control

    /// Shows or hides this app inside its pane. Inactive apps stay open in
    /// their own process with their real window minimized so switching is
    /// instant and does not relaunch or restore the original frame.
    func present(bodyAXRect: CGRect, visible: Bool, activate: Bool = false) {
        guard !systemPaused else { return }
        active = true
        self.visible = visible
        bodyRect = bodyAXRect

        if visible {
            if activate { activatePending = true }
            if let target {
                if !target.app.isTerminated, axFrame(target.window) != nil {
                    applyFrame(bodyAXRect, raise: true)
                    if activatePending {
                        activatePending = false
                        focusTarget(target)
                    }
                    startSnapTimer()
                } else {
                    // The window/app vanished while this stack item was in
                    // the background: drop the stale target and reopen it.
                    self.target = nil
                    expectedAXFrame = nil
                    hasStartedResolve = false
                    resolve(forceOpen: false)
                }
            } else if !hasStartedResolve {
                resolve(forceOpen: false)
            } else if case .failed = status {
                // Explicitly switching back to an app that failed retries it.
                resolve(forceOpen: false)
            }
            // While launching/waiting, waitForWindow tiles it using the
            // current bodyRect and visible flag once the window appears.
        } else {
            activatePending = false
            stopSnapTimer()
            verifyWorkItem?.cancel()
            verifyWorkItem = nil
            if let target {
                _ = axSetBool(target.window, kAXMinimizedAttribute, true)
            } else if !hasStartedResolve {
                // Launch the alternate app too, then minimize its window as
                // soon as it is found; it stays warm for the swap button.
                resolve(forceOpen: false)
            }
        }
    }

    /// Called when the pane is part of the selected organization.
    func activate(bodyAXRect: CGRect) {
        present(bodyAXRect: bodyAXRect, visible: true)
    }

    func updateBodyRect(_ rect: CGRect) {
        bodyRect = rect
        guard active, visible, let _ = target else { return }
        applyFrame(rect, raise: false)
    }

    /// Called when the organization is no longer selected: puts the real
    /// window away (minimized) without losing its original frame.
    func deactivate() {
        active = false
        visible = false
        activatePending = false
        cancelResolve()
        stopSnapTimer()
        if let target {
            _ = axSetBool(target.window, kAXMinimizedAttribute, true)
        }
    }

    /// Called when the pane disappears or its config changes.
    func stop(restore: Bool) {
        active = false
        visible = false
        activatePending = false
        systemPaused = false
        missingFrameChecks = 0
        hasStartedResolve = false
        cancelResolve()
        stopSnapTimer()
        verifyWorkItem?.cancel()
        verifyWorkItem = nil
        if restore, let target {
            if target.originalHidden {
                _ = target.app.hide()
            } else {
                if target.app.isHidden { _ = target.app.unhide() }
                _ = axSetSize(target.window, target.originalFrame.size)
                _ = axSetPosition(target.window, target.originalFrame.origin)
                _ = axSetBool(target.window, kAXMinimizedAttribute, target.originalMinimized)
            }
        }
        target = nil
        bodyRect = nil
        expectedAXFrame = nil
        verifyWorkItem?.cancel()
        verifyWorkItem = nil
    }

    func retry() {
        guard active, !systemPaused else { return }
        target = nil
        missingFrameChecks = 0
        resolveGeneration += 1
        resolve(forceOpen: true)
    }

    /// Stops all frame polling and pending verification before the display
    /// sleeps or the screen locks. The current target is kept so the app can
    /// be tiled again as soon as the session is active.
    func pauseForSystemLock() {
        systemPaused = true
        missingFrameChecks = 0
        verifyWorkItem?.cancel()
        verifyWorkItem = nil
        stopSnapTimer()
    }

    /// Re-acquires the real window (AX element references can be invalidated
    /// by sleep/lock) while preserving the original frame/minimized/hidden
    /// state, then re-applies the pane geometry. If the app or its window
    /// disappeared during the pause, reopen/re-resolve from scratch.
    func resumeAfterSystemUnlock() {
        systemPaused = false
        missingFrameChecks = 0
        guard active else { return }

        if visible {
            if let target {
                if !target.app.isTerminated,
                   let window = findWindow(pid: target.app.processIdentifier) {
                    let refreshed = Target(app: target.app,
                                           window: window,
                                           originalFrame: target.originalFrame,
                                           originalMinimized: target.originalMinimized,
                                           originalHidden: target.originalHidden)
                    self.target = refreshed
                    if !refreshed.originalHidden, refreshed.app.isHidden {
                        _ = refreshed.app.unhide()
                    }
                    if let rect = bodyRect {
                        applyFrame(rect, raise: true)
                    }
                    startSnapTimer()
                } else {
                    self.target = nil
                    expectedAXFrame = nil
                    hasStartedResolve = false
                    resolve(forceOpen: false)
                }
            } else {
                expectedAXFrame = nil
                hasStartedResolve = false
                resolve(forceOpen: false)
            }
        } else if let target {
            _ = axSetBool(target.window, kAXMinimizedAttribute, true)
        }
    }

    /// Re-asserts the tiled frame and brings the real window forward without
    /// stealing activation from Window Tamer.
    func bringToFront() {
        guard active, visible, let target, let rect = bodyRect else { return }
        if axBool(target.window, kAXMinimizedAttribute) == true {
            applyFrame(rect, raise: true)
        } else {
            _ = AXUIElementPerformAction(target.window, kAXRaiseAction as CFString)
        }
    }

    private func focusTarget(_ target: Target) {
        _ = target.app.activate(options: [])
    }

    var statusText: String {
        switch status {
        case .launching: return "Opening \(displayName)…"
        case .waiting: return "Looking for the \(displayName) window…"
        case .running: return displayName
        case .failed(let message): return message
        }
    }

    // MARK: Resolve / launch

    private var displayName: String {
        let name = config.appName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !name.isEmpty { return name }
        if !config.bundleId.isEmpty { return config.bundleId }
        return "App"
    }

    private func cancelResolve() {
        resolveGeneration += 1
        resolveWorkItem?.cancel()
        resolveWorkItem = nil
    }

    private func resolve(forceOpen: Bool) {
        cancelResolve()
        hasStartedResolve = true
        let generation = resolveGeneration
        attempts = 0
        setStatus(.launching)

        guard AXIsProcessTrusted() else {
            fail("Accessibility permission required: enable Window Tamer in System Settings → Privacy & Security → Accessibility, then click Try Again.")
            return
        }

        if !forceOpen, let app = runningApplication() {
            waitForWindow(app: app, generation: generation)
            return
        }

        guard let url = applicationURL() else {
            fail("Application not found: \(config.appPath.isEmpty ? (config.bundleId.isEmpty ? displayName : config.bundleId) : config.appPath)")
            return
        }
        setStatus(.waiting)
        let openConfig = NSWorkspace.OpenConfiguration()
        openConfig.activates = false
        openConfig.createsNewApplicationInstance = false
        openConfig.addsToRecentItems = false
        NSWorkspace.shared.openApplication(at: url, configuration: openConfig) { [weak self] app, error in
            DispatchQueue.main.async {
                guard let self, self.active, self.resolveGeneration == generation else { return }
                if let app {
                    self.waitForWindow(app: app, generation: generation)
                } else if let error {
                    self.fail("Could not open \(self.displayName): \(error.localizedDescription)")
                } else {
                    self.fail("Could not open \(self.displayName).")
                }
            }
        }
    }

    private func runningApplication() -> NSRunningApplication? {
        let apps = NSWorkspace.shared.runningApplications.filter { !$0.isTerminated }
        if !config.bundleId.isEmpty,
           let app = apps.first(where: { $0.bundleIdentifier == config.bundleId }) {
            return app
        }
        if !config.appPath.isEmpty {
            let wanted = URL(fileURLWithPath: config.appPath).standardizedFileURL.path
            if let app = apps.first(where: { $0.bundleURL?.standardizedFileURL.path == wanted }) {
                return app
            }
        }
        return nil
    }

    private func applicationURL() -> URL? {
        if !config.appPath.isEmpty {
            let url = URL(fileURLWithPath: config.appPath)
            if FileManager.default.fileExists(atPath: url.path) { return url }
        }
        if !config.bundleId.isEmpty {
            return NSWorkspace.shared.urlForApplication(withBundleIdentifier: config.bundleId)
        }
        return nil
    }

    private func waitForWindow(app: NSRunningApplication, generation: Int) {
        guard active, !systemPaused, target == nil, resolveGeneration == generation, !app.isTerminated else { return }
        if let window = findWindow(pid: app.processIdentifier) {
            let frame = axFrame(window) ?? .zero
            let minimized = axBool(window, kAXMinimizedAttribute) ?? false
            let hidden = app.isHidden
            let newTarget = Target(app: app,
                                   window: window,
                                   originalFrame: frame,
                                   originalMinimized: minimized,
                                   originalHidden: hidden)
            target = newTarget
            expectedAXFrame = nil
            setStatus(.running)
            if visible {
                if hidden { _ = app.unhide() }
                startSnapTimer()
                if let rect = bodyRect {
                    applyFrame(rect, raise: true)
                }
                if activatePending {
                    activatePending = false
                    focusTarget(newTarget)
                }
            } else {
                // Alternate app in a stacked pane: keep it warm in the
                // background, minimized and out of the way.
                stopSnapTimer()
                if !hidden {
                    _ = axSetBool(window, kAXMinimizedAttribute, true)
                }
            }
            return
        }

        attempts += 1
        if attempts > 44 {
            fail("No window found for \(displayName).")
            return
        }
        let item = DispatchWorkItem { [weak self] in
            self?.waitForWindow(app: app, generation: generation)
        }
        resolveWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: item)
    }

    private func findWindow(pid: pid_t) -> AXUIElement? {
        let appElement = AXUIElementCreateApplication(pid)
        guard let windows = axWindows(appElement) else { return nil }
        var candidates: [(window: AXUIElement, frame: CGRect, title: String, standard: Bool)] = []
        for window in windows {
            guard let frame = axFrame(window), frame.width >= 160, frame.height >= 120 else { continue }
            let title = axString(window, kAXTitleAttribute) ?? ""
            let subrole = axString(window, kAXSubroleAttribute) ?? ""
            candidates.append((window, frame, title, subrole == "AXStandardWindow"))
        }
        guard !candidates.isEmpty else { return nil }
        // Prefer real standard windows over transient panels/sheets, then
        // honor an optional title filter, then the largest window.
        let standard = candidates.filter { $0.standard }
        let pool = standard.isEmpty ? candidates : standard
        let filter = config.windowTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !filter.isEmpty {
            let matching = pool.filter { $0.title.localizedCaseInsensitiveContains(filter) }
            if let best = matching.max(by: { ($0.frame.width * $0.frame.height) < ($1.frame.width * $1.frame.height) }) {
                return best.window
            }
        }
        return pool.max(by: { ($0.frame.width * $0.frame.height) < ($1.frame.width * $1.frame.height) })?.window
    }

    private func fail(_ message: String) {
        cancelResolve()
        missingFrameChecks = 0
        stopSnapTimer()
        verifyWorkItem?.cancel()
        verifyWorkItem = nil
        target = nil
        setStatus(.failed(message))
    }

    private func setStatus(_ newStatus: ExternalAppStatus) {
        if status != newStatus {
            status = newStatus
        }
    }

    // MARK: Frame syncing

    private func applyFrame(_ rect: CGRect, raise: Bool, verify: Bool = true) {
        guard !systemPaused, let target else { return }
        if target.app.isHidden { _ = target.app.unhide() }
        _ = axSetBool(target.window, kAXMinimizedAttribute, false)

        // Always try to fit the real window to the pane. Do not latch a
        // "fixed size" flag: an app can temporarily refuse a size while a
        // split is narrow, then resize normally once the pane grows again.
        _ = axSetSize(target.window, rect.size)
        var observed = axFrame(target.window) ?? CGRect(origin: rect.origin, size: rect.size)
        if abs(observed.width - rect.width) > 2.0 || abs(observed.height - rect.height) > 2.0 {
            // Some apps ignore a resize until they are moved once; retry.
            _ = axSetPosition(target.window, rect.origin)
            _ = axSetSize(target.window, rect.size)
            observed = axFrame(target.window) ?? observed
        }
        let fits = abs(observed.width - rect.width) <= 2.0 && abs(observed.height - rect.height) <= 2.0
        let finalSize = fits ? rect.size : observed.size
        let origin: CGPoint
        if fits {
            origin = rect.origin
        } else {
            // Fixed-size apps (Calculator) or minimum-size apps: center the
            // real window inside the available space.
            origin = CGPoint(x: rect.midX - finalSize.width / 2,
                             y: rect.midY - finalSize.height / 2)
        }
        _ = axSetPosition(target.window, origin)
        expectedAXFrame = CGRect(origin: origin, size: finalSize)
        if raise {
            _ = AXUIElementPerformAction(target.window, kAXRaiseAction as CFString)
        }

        verifyWorkItem?.cancel()
        guard verify else { return }
        let generation = resolveGeneration
        let item = DispatchWorkItem { [weak self] in
            guard let self, !self.systemPaused, self.active, self.visible,
                  self.resolveGeneration == generation,
                  let currentTarget = self.target, self.bodyRect == rect else { return }
            if axBool(currentTarget.window, kAXMinimizedAttribute) == true { return }
            guard let frame = axFrame(currentTarget.window) else { return }
            let expected = self.expectedAXFrame ?? rect
            let tolerance: CGFloat = 3.0
            if abs(frame.minX - expected.minX) > tolerance ||
                abs(frame.minY - expected.minY) > tolerance ||
                abs(frame.width - expected.width) > tolerance ||
                abs(frame.height - expected.height) > tolerance {
                self.applyFrame(rect, raise: false, verify: false)
            }
        }
        verifyWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: item)
    }

    private func startSnapTimer() {
        stopSnapTimer()
        let timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.snapIfNeeded()
        }
        RunLoop.main.add(timer, forMode: .common)
        snapTimer = timer
    }

    private func stopSnapTimer() {
        snapTimer?.invalidate()
        snapTimer = nil
    }

    private func snapIfNeeded() {
        guard active, visible, !systemPaused, !isSystemScreenLocked(),
              let target, let rect = bodyRect else { return }
        if axBool(target.window, kAXMinimizedAttribute) == true {
            missingFrameChecks = 0
            return
        }
        guard let frame = axFrame(target.window) else {
            handleMissingTargetFrame(target, rect: rect)
            return
        }
        missingFrameChecks = 0
        let expected = expectedAXFrame ?? rect
        let tolerance: CGFloat = 3.0
        if abs(frame.minX - expected.minX) > tolerance ||
            abs(frame.minY - expected.minY) > tolerance ||
            abs(frame.width - expected.width) > tolerance ||
            abs(frame.height - expected.height) > tolerance {
            applyFrame(rect, raise: false)
        }
    }

    /// A missing frame can be transient (screen lock, wake, an app briefly
    /// replacing its AX window). Try to re-acquire the real window first and
    /// only report "window was closed" after several failed checks.
    private func handleMissingTargetFrame(_ target: Target, rect: CGRect) {
        guard !systemPaused, !isSystemScreenLocked() else { return }
        if !target.app.isTerminated,
           let window = findWindow(pid: target.app.processIdentifier) {
            self.target = Target(app: target.app,
                                 window: window,
                                 originalFrame: target.originalFrame,
                                 originalMinimized: target.originalMinimized,
                                 originalHidden: target.originalHidden)
            missingFrameChecks = 0
            applyFrame(rect, raise: true)
            return
        }
        missingFrameChecks += 1
        guard missingFrameChecks >= 4 else { return }
        missingFrameChecks = 0
        // The real window was closed by the user.
        fail("The \(displayName) window was closed.")
    }
}

// MARK: - Session state

/// True while the macOS login session is locked. AX calls may temporarily
/// return no window frames in this state; callers must not treat that as a
/// closed window.
func isSystemScreenLocked() -> Bool {
    guard let session = CGSessionCopyCurrentDictionary() as? [String: Any],
          let locked = session["CGSSessionScreenIsLocked"] as? NSNumber else {
        return false
    }
    return locked.boolValue
}

// MARK: - AX helpers

func axFrame(_ element: AXUIElement) -> CGRect? {
    guard let position = axPoint(element, kAXPositionAttribute),
          let size = axSize(element, kAXSizeAttribute) else { return nil }
    return CGRect(origin: position, size: size)
}

func axPoint(_ element: AXUIElement, _ attribute: String) -> CGPoint? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success,
          let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
    var point = CGPoint.zero
    guard AXValueGetValue(value as! AXValue, .cgPoint, &point) else { return nil }
    return point
}

func axSize(_ element: AXUIElement, _ attribute: String) -> CGSize? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success,
          let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
    var size = CGSize.zero
    guard AXValueGetValue(value as! AXValue, .cgSize, &size) else { return nil }
    return size
}

func axString(_ element: AXUIElement, _ attribute: String) -> String? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success,
          let value else { return nil }
    return value as? String
}

func axBool(_ element: AXUIElement, _ attribute: String) -> Bool? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success,
          let value else { return nil }
    if let number = value as? NSNumber { return number.boolValue }
    return value as? Bool
}

func axSetBool(_ element: AXUIElement, _ attribute: String, _ bool: Bool) -> Bool {
    AXUIElementSetAttributeValue(element, attribute as CFString, bool ? kCFBooleanTrue : kCFBooleanFalse) == .success
}

func axSetPosition(_ element: AXUIElement, _ point: CGPoint) -> Bool {
    var p = point
    guard let value = AXValueCreate(.cgPoint, &p) else { return false }
    return AXUIElementSetAttributeValue(element, kAXPositionAttribute as CFString, value) == .success
}

func axSetSize(_ element: AXUIElement, _ size: CGSize) -> Bool {
    var s = size
    guard let value = AXValueCreate(.cgSize, &s) else { return false }
    return AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, value) == .success
}

func axWindows(_ appElement: AXUIElement) -> [AXUIElement]? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(appElement, kAXWindowsAttribute as CFString, &value) == .success else {
        return nil
    }
    return value as? [AXUIElement]
}

import AppKit
import SwiftUI
import ApplicationServices

@main
struct WindowTamerMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var store: WindowTamerStore!
    private var windowManager: WindowManager!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSWindow.allowsAutomaticWindowTabbing = false
        NSApp.appearance = NSAppearance(named: .darkAqua)

        store = WindowTamerStore()
        if !AXIsProcessTrusted() {
            let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
            _ = AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)
        }
        windowManager = WindowManager(store: store)
        setupMenu()
        windowManager.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        windowManager?.shutdown()
        store?.saveNow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        windowManager?.showMainWindow()
        return true
    }

    // MARK: - Menu actions

    @objc private func newOrganization() {
        store.addWorkspace()
        windowManager?.showManagementWindow()
    }

    @objc private func newApp() {
        store.openAppEditor(.new(addToWorkspace: true))
        windowManager?.showManagementWindow()
    }

    @objc private func editSelectedPane() {
        guard store.selectedPaneId != nil else { return }
        store.openSelectedPaneEditor()
        windowManager?.showManagementWindow()
    }

    @objc private func closeSelectedPane() {
        if let id = store.selectedPaneId {
            store.closePane(id)
        }
    }

    @objc private func showManagement() {
        store.openSetupsPage()
        windowManager?.showManagementWindow()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    // MARK: - Menu

    private func setupMenu() {
        let mainMenu = NSMenu()

        // App menu
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "About Window Tamer",
                        action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
                        keyEquivalent: "")
        appMenu.addItem(.separator())
        let hideItem = NSMenuItem(title: "Hide Window Tamer",
                                  action: #selector(NSApplication.hide(_:)),
                                  keyEquivalent: "h")
        hideItem.target = NSApp
        appMenu.addItem(hideItem)
        let quitItem = NSMenuItem(title: "Quit Window Tamer",
                                  action: #selector(quit),
                                  keyEquivalent: "q")
        quitItem.target = self
        appMenu.addItem(quitItem)
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        // File menu
        let fileMenuItem = NSMenuItem()
        let fileMenu = NSMenu(title: "File")
        let newOrgItem = NSMenuItem(title: "New Setup",
                                    action: #selector(newOrganization),
                                    keyEquivalent: "n")
        newOrgItem.target = self
        fileMenu.addItem(newOrgItem)
        let newAppItem = NSMenuItem(title: "New App…",
                                    action: #selector(newApp),
                                    keyEquivalent: "N")
        newAppItem.target = self
        fileMenu.addItem(newAppItem)
        fileMenu.addItem(.separator())
        let editPaneItem = NSMenuItem(title: "Configure Selected Pane…",
                                      action: #selector(editSelectedPane),
                                      keyEquivalent: "e")
        editPaneItem.target = self
        fileMenu.addItem(editPaneItem)
        let closePaneItem = NSMenuItem(title: "Remove Selected Pane",
                                       action: #selector(closeSelectedPane),
                                       keyEquivalent: "")
        closePaneItem.target = self
        fileMenu.addItem(closePaneItem)
        fileMenuItem.submenu = fileMenu
        mainMenu.addItem(fileMenuItem)

        // Edit menu (text fields and terminal copy/paste)
        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let redoItem = NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "z")
        redoItem.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(redoItem)
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)

        // Window menu
        let windowMenuItem = NSMenuItem()
        let windowMenu = NSMenu(title: "Window")
        let manageItem = NSMenuItem(title: "Manage Setups…",
                                    action: #selector(showManagement),
                                    keyEquivalent: "0")
        manageItem.target = self
        windowMenu.addItem(manageItem)
        windowMenu.addItem(.separator())
        let closeItem = NSMenuItem(title: "Remove Selected Pane",
                                   action: #selector(closeSelectedPane),
                                   keyEquivalent: "w")
        closeItem.target = self
        windowMenu.addItem(closeItem)
        windowMenuItem.submenu = windowMenu
        mainMenu.addItem(windowMenuItem)

        NSApp.mainMenu = mainMenu
        NSApp.windowsMenu = windowMenu
    }
}

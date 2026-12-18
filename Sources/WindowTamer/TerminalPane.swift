import SwiftUI
import AppKit
import SwiftTerm
import Darwin

/// SwiftTerm needs a real grid size before the shell starts. Instead of
/// spawning with a zero-sized view (which swallows the first output until the
/// window is resized), wait until AppKit gives the view a usable frame.
final class TerminalHostView: LocalProcessTerminalView {
    var onReady: (() -> Void)?
    private var started = false

    override func layout() {
        super.layout()
        guard !started, bounds.width > 20, bounds.height > 20 else { return }
        started = true
        onReady?()
    }
}

struct TerminalPaneView: NSViewRepresentable {
    let command: String
    let cwd: String

    final class Coordinator {
        var started = false
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> TerminalHostView {
        let view = TerminalHostView(frame: .zero)
        view.autoresizingMask = [.width, .height]
        view.font = NSFont.monospacedSystemFont(ofSize: 12.5, weight: .regular)
        view.nativeBackgroundColor = NSColor(srgbRed: 0.055, green: 0.065, blue: 0.085, alpha: 1)
        view.nativeForegroundColor = NSColor(srgbRed: 0.88, green: 0.90, blue: 0.94, alpha: 1)
        let coordinator = context.coordinator
        view.onReady = { [weak view] in
            guard let view, !coordinator.started else { return }
            coordinator.started = true
            Self.start(on: view, command: command, cwd: cwd)
        }
        return view
    }

    func updateNSView(_ nsView: TerminalHostView, context: Context) {
        // The SwiftUI view carries `.id(pane.restartKey)`, so a config change
        // tears down this NSView and creates a fresh one instead of mutating it.
    }

    static func dismantleNSView(_ nsView: TerminalHostView, coordinator: Coordinator) {
        let pid = nsView.process?.shellPid ?? 0
        if pid > 0 {
            kill(-pid, SIGTERM)
        }
        nsView.terminate()
        if pid > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                kill(-pid, SIGKILL)
            }
        }
    }

    private static func start(on view: TerminalHostView, command: String, cwd: String) {
        let fm = FileManager.default
        let envDict = ProcessInfo.processInfo.environment
        var shell = envDict["SHELL"] ?? "/bin/zsh"
        if !fm.isExecutableFile(atPath: shell) {
            shell = "/bin/zsh"
        }

        let trimmedCommand = command.trimmingCharacters(in: .whitespacesAndNewlines)
        let args: [String]
        if trimmedCommand.isEmpty {
            args = ["-l", "-i"]
        } else {
            args = ["-l", "-i", "-c", trimmedCommand]
        }

        var environment = envDict
        environment["TERM"] = "xterm-256color"
        environment["COLORTERM"] = "truecolor"
        environment["TERM_PROGRAM"] = "WindowTamer"
        if (environment["LANG"] ?? "").isEmpty {
            environment["LANG"] = "en_US.UTF-8"
        }
        if (environment["PATH"] ?? "").isEmpty {
            environment["PATH"] = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        }
        let env = environment.map { "\($0.key)=\($0.value)" }

        let expanded = (cwd as NSString).expandingTildeInPath
        var isDirectory: ObjCBool = false
        let directory: String
        if !expanded.isEmpty,
           fm.fileExists(atPath: expanded, isDirectory: &isDirectory),
           isDirectory.boolValue {
            directory = expanded
        } else {
            directory = NSHomeDirectory()
        }

        view.startProcess(executable: shell,
                          args: args,
                          environment: env,
                          execName: nil,
                          currentDirectory: directory)
    }
}

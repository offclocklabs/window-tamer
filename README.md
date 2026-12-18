<p align="center">
  <img src="Resources/icon_1024.png" width="108" alt="Window Tamer app icon" />
</p>

<h1 align="center">Window Tamer</h1>

<p align="center">
  <strong>A native macOS window manager that turns every display into a ready-to-use workspace — no screen capture, no mirroring, no wasted title bars.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.2.0-0ea5e9" alt="Version 0.2.0" />
  <img src="https://img.shields.io/badge/macOS-14%2B-111827?logo=apple&logoColor=white" alt="macOS 14+" />
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6" />
  <img src="https://img.shields.io/badge/SwiftTerm-1.99.6-0f172a" alt="SwiftTerm 1.99.6" />
  <img src="https://img.shields.io/badge/Accessibility-required-8b5cf6?logo=apple&logoColor=white" alt="Accessibility required" />
  <img src="https://img.shields.io/badge/Screen%20Recording-not%20needed-10b981" alt="Screen Recording not needed" />
</p>

## Commercial Video

<p align="center">
  <strong>▶ Window Tamer commercial</strong> — 24 s · 1080 × 1920 vertical · English
</p>

<div align="center">

https://github.com/user-attachments/assets/c5f6b0fd-9a0c-4313-b79d-5fc398ddf138

</div>

<p align="center">
  <a href="docs/media/window-tamer-commercial.mp4">Open or download the MP4</a> · <a href="docs/media/window-tamer-commercial-poster.jpg">Poster frame</a>
</p>

---

**Window Tamer** gives each physical display its own **setup**: a saved layout of resizable, split panes. When you press **Start**, Window Tamer opens any missing macOS apps and fits their real windows into the assigned pane rectangles. Apps stay real native windows with full-speed, native interaction. Terminals and websites run in borderless Window Tamer panes.

Need more than one app in the same space? Add two or more macOS apps to a single pane and use the floating **⇄** button in the pane's top-right corner to swap between them instantly.

Window Tamer lives in the **menu bar** — it has no Dock icon and no main titled window. Layouts are saved automatically as readable JSON, and every display has a live proportional thumbnail one click away.

> Native Swift / SwiftUI / AppKit project. The repository is named `window-tamer`; the app is **Window Tamer** (bundle identifier `com.windowtamer.app`).

## Download

Prebuilt packages are published on the repository's [Releases page](../../releases/latest).

### Homebrew

```bash
brew tap offclocklabs/window-tamer
brew trust offclocklabs/window-tamer
brew install --cask window-tamer
```

The Homebrew 7+ trust step is required for third-party taps. The cask is also available in this repository at [`Casks/window-tamer.rb`](Casks/window-tamer.rb). The Homebrew package installs the same ad-hoc signed `Window Tamer.app` and requires macOS 14+ on Apple silicon.

- Builds are ad-hoc signed with a stable bundle identity (`com.windowtamer.app`) and are **not notarized**; on first launch, right-click the app and choose **Open** (or allow it in **System Settings → Privacy & Security**).
- The release is self-contained and requires macOS 14 or later. Accessibility permission is still required to manage app windows.
- To build from source instead, follow **Quick Start** below.

## Quick Start

Requirements: macOS 14+, Swift 6 command-line tools (Xcode Command Line Tools), and internet access on the first build (SwiftPM fetches [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm)). No developer certificate is required: the bundle is ad-hoc signed with a stable designated requirement.

```bash
git clone <repository-url> window-tamer
cd window-tamer
make app
open "dist/Window Tamer.app"
```

To install in `/Applications` (recommended so Accessibility permission stays attached to a stable bundle):

```bash
rm -rf "/Applications/Window Tamer.app"
cp -R "dist/Window Tamer.app" "/Applications/Window Tamer.app"
open -a "/Applications/Window Tamer.app"
```

1. Grant **Accessibility** when macOS asks, under **System Settings → Privacy & Security → Accessibility**. Screen Recording is not required.
2. Click the Window Tamer icon (a pair of split panes) in the menu bar.
3. In the popover, assign setups to the displays you want to manage — or leave displays **Free**.
4. Click **Start**. Window Tamer opens missing apps and fits their windows; click **Manage…** to edit layouts.

## Screenshots

All product images live in [`docs/screens/`](docs/screens/) and are rendered from the built-in demo workspace with synthetic display data — no personal information is included. Higher-resolution assets and a commercial storyboard are available in the [Media Kit](docs/media-kit.md).

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screens/tray-panel.png" width="330" alt="Window Tamer menu bar panel" /><br/>
      <sub><strong>Menu bar panel</strong> — display thumbnails, setup assignment, Start / Stop</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screens/management-setups.png" width="330" alt="Management window: setup list" /><br/>
      <sub><strong>Setups</strong> — choose a setup to edit its layout and panes</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screens/setup-detail.png" width="330" alt="Setup detail page" /><br/>
      <sub><strong>Setup detail</strong> — name, display assignment, layout preview, panes</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screens/pane-editor.png" width="330" alt="Pane editor with stacked apps" /><br/>
      <sub><strong>Edit Pane</strong> — pane settings and stacked apps in the same space</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screens/app-catalog.png" width="330" alt="App catalog page" /><br/>
      <sub><strong>App Catalog</strong> — reusable terminal, web, and macOS app presets</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screens/app-editor.png" width="330" alt="App editor page" /><br/>
      <sub><strong>Edit App</strong> — command, URL, or real macOS application</sub>
    </td>
  </tr>
</table>

### Managed screen references

High-resolution reference renders of the demo setups on managed displays — synthetic content, no real app data, no personal information. See [`docs/reference-screens.md`](docs/reference-screens.md) for layout details and usage notes.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screens/reference-deep-focus.png" width="480" alt="Deep Focus managed screen reference" /><br/>
      <sub><strong>Deep Focus</strong> — Writing app + Local Dashboard + Dev Server, with the ⇄ swap button</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screens/reference-deep-focus-calculator.png" width="480" alt="Deep Focus with Calculator active after swap" /><br/>
      <sub><strong>Deep Focus (Calculator active)</strong> — instant swap, fixed-size app centered</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screens/reference-research-notes.png" width="430" alt="Research & Notes managed screen reference" /><br/>
      <sub><strong>Research & Notes</strong> — borderless Docs pane + native Notes app</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screens/reference-build-monitor.png" width="480" alt="Build & Monitor managed screen reference" /><br/>
      <sub><strong>Build & Monitor</strong> — Dev Server, Tests, and Preview in a nested split</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screens/reference-launchpad.png" width="480" alt="Launchpad managed screen reference" /><br/>
      <sub><strong>Launchpad</strong> — a single borderless Scratchpad terminal</sub>
    </td>
    <td width="50%"></td>
  </tr>
</table>

## Highlights

### Per display, not per loose window
- **One setup per physical display**: each screen gets the layout you choose; displays left as **Free** are never touched (useful for browsers, IDEs, or anything unmanaged).
- **Live thumbnails** in the menu bar panel: each display shows a proportional preview of its setup with pane icons and names, resolution, and status.
- **Persistent assignment** by CoreGraphics UUID (`displayUUID`) with the display name (`displayName`) as fallback, plus a one-click menu to swap or release the display.
- **Multiple displays at once**: **Start** builds every assigned display simultaneously.

### Real windows, native interaction
- macOS apps keep running in their own processes; Window Tamer only **positions and resizes** their real windows through Accessibility (AX) — no pixel capture, snapshots, or synthesized input.
- **No extra title bars**: macOS app panes use the full available rectangle. Terminal and website panes are borderless and fill the whole pane as well.
- **Automatic adaptation**: dragging a gutter, changing a display assignment, changing monitor resolution, or moving an app window triggers re-layout; a 0.5 s timer re-fits the window if it is dragged away.
- **Fixed-size and minimum-size apps**: Calculator and apps that refuse a requested size are centered in the available space instead of being latched to an old size when the pane grows again.
- **Correct backdrop ordering**: the dark pane backdrop stays behind the real app window while the app is running and moves above only in loading/error states, preventing the "black screen" bug.

### Flexible, persistent layouts
- Recursive binary tree of horizontal and vertical splits; 10 pt draggable gutters, double-click to reset to 50/50.
- Proportions, setups, app catalog, and display assignments are saved automatically to `workspaces.json` (schema version 4).
- **Start / Apply** reapplies layouts and opens missing apps; **Stop** and **Quit** restore the original position and size of every managed window.
- **Stacked apps in one space**: add two or more macOS apps to a pane; the active app fills the pane while alternates stay minimized and ready. A floating **⇄** button in the top-right corner swaps instantly without recreating the pane.
- Empty assigned setups show an **Empty Setup** card on screen while active, with shortcuts to add apps.

### App catalog
- **Terminal** — runs a command in a login shell (`$SHELL -l -i -c "<command>"`) or opens an interactive shell (`-l -i`) in the chosen working directory.
- **Web** — loads a URL in `WKWebView` (automatically prepends `https://` when the scheme is missing).
- **macOS App** — points to a real `.app` via `bundleId`/`appPath`, with optional `windowTitle` to pick a specific window in multi-window apps. A pane can hold an `appStack` list and swap between apps with the **⇄** button.

### Minimal menu bar presence
- **Accessory app**: no Dock icon and no main window title bar.
- `rectangle.split.2x1` icon in the menu bar; the popover closes when you click outside or when an app window is raised (reopen it from the icon).
- **Manage…** opens a borderless floating management window that can be dragged by its background and closed with `×`; keep it open while editing without it taking space from layouts.
- **Step-by-step management in one window**: choose a setup → edit what is inside it → choose a pane → edit what it shows. The app catalog has its own pages, and everything stays inside the floating panel — no full-screen modal overlays.
- **Privacy by design**: no ScreenCaptureKit, no screen recording, no telemetry; Accessibility is requested only to move and resize real app windows.

## Architecture

```mermaid
flowchart LR
  Status["NSStatusItem<br/>menu bar icon"] --> Tray["TrayPanelView<br/>thumbnails + Start/Stop"]
  Tray --> WM["WindowManager<br/>multi-display geometry + layouts"]
  Store["WindowTamerStore<br/>workspaces.json v4"] <--> WM
  Screens["NSScreen / CoreGraphics<br/>UUID + visibleFrame"] --> WM
  WM --> Gutters["Gutters<br/>drag / double-click"]
  WM --> Hosts["Borderless panes<br/>SwiftTerm / WKWebView"]
  WM --> External["ExternalPaneUIController<br/>Accessibility (AX)"]
  External --> Apps["Real app windows<br/>TextEdit, Calculator, Notes…"]
  WM --> Pages["SidebarRoot / SidebarView<br/>Setups → Setup → Pane/Apps"]
  Pages --> Store
  WM --> Empty["Empty Setup<br/>on-screen card"]
  WM --> Store
```

| Component | Responsibility |
| --- | --- |
| `WindowTamerApp.swift` | Accessory `NSApplication`, `AppDelegate`, keyboard menus, launch/shutdown. |
| `TrayPanel.swift` | `TrayPanelView` (menu bar popover) and `LayoutMiniPreview` (recursive split thumbnail). |
| `SidebarView.swift` | Floating management pages: setups home, setup detail, app catalog, step navigation. |
| `ManagementChrome.swift` | Shared back/close header, section titles, fields, and hints for management pages. |
| `WindowManager.swift` | Creates the `NSStatusItem`/`NSPopover`, floating management window (420×860), pane/gutter/backdrop windows, empty states, multi-display geometry, and layout reconciliation. |
| `ExternalApp.swift` | `ExternalAppController`: resolves/launches the app, picks an AX window, applies frames, auto-fits, and restores original state. |
| `Models.swift` | `PaneConfig`, `AppDefinition`, `LayoutNode` (Codable tree), `Workspace` (with display assignment), `DisplayInfo`. |
| `Store.swift` | JSON persistence, migrations, setup↔display assignment, setup/app/pane CRUD, in-window navigation (`managementPage`), runtime display state. |
| `PaneHostViews.swift` | `PaneChromeView` (borderless Terminal/Web), app placeholder/backdrop model, swap button, and `EmptyOrganizationView`. |
| `PaneEditorView.swift` | In-window pages for editing a pane (including stacked apps) and creating/editing catalog apps. |
| `TerminalPane.swift` | SwiftTerm `NSViewRepresentable` (`LocalProcessTerminalView`), login shell, and process cleanup. |
| `WebPane.swift` | `WKWebView` wrapper for Web panes. |
| `Theme.swift` | Solid dark palette shared by SwiftUI and AppKit. |
| `scripts/build-app.sh` | Release/debug build, assembles `dist/Window Tamer.app`, generates `.icns`, ad-hoc signs with a stable requirement. |

The flow is simple: `Store` owns setups and which display gets which setup; `WindowManager` computes each tree's geometry inside the `visibleFrame` of every `NSScreen` and coordinates with `ExternalAppController` so each real window fits its pane rectangle. `TrayPanelView` observes the same `Store`, so thumbnails, assignments, and Active/Stopped state update immediately.

## Requirements

| Requirement | Detail |
| --- | --- |
| macOS | macOS 14 Sonoma or later (`LSMinimumSystemVersion` 14.0). |
| Swift | Swift 6 / Xcode Command Line Tools (`swift build`, `sips`, `iconutil`, `codesign`). |
| Dependency | [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm) pinned to `1.99.6` via SwiftPM (fetched on first build). |
| Permission | **Accessibility** to control other apps' windows; Screen Recording is **not** required. |
| Displays | One or more physical displays recognized by macOS; works across mixed resolutions and multiple monitors. |
| Build | `make app` (release) or `make debug` (debug + direct run). |

`scripts/make-icon.py` (Pillow) is optional and only needed to regenerate `Resources/icon_1024.png`; the icon is committed and the build uses `sips`/`iconutil`.

## Installation

### Build locally

```bash
make app        # swift build -c release + bundle dist/Window Tamer.app + ad-hoc signature
make run        # build + open "dist/Window Tamer.app"
make debug      # debug build and run the binary directly (useful for logs)
make clean      # remove .build and dist
```

Makefile targets:

| Target | What it does |
| --- | --- |
| `make build` | `swift build` (debug, without assembling a bundle). |
| `make app` | `./scripts/build-app.sh release`: compile release, copy the binary into `dist/Window Tamer.app`, generate `WindowTamer.icns`, and sign. |
| `make run` | Depends on `app` and opens `dist/Window Tamer.app` via Finder/LaunchServices. |
| `make debug` | Builds debug and runs `dist/Window Tamer.app/Contents/MacOS/WindowTamer` in the terminal. |
| `make clean` | Removes `.build` and `dist`. |

### Install into `/Applications`

```bash
rm -rf "/Applications/Window Tamer.app"
cp -R "dist/Window Tamer.app" "/Applications/Window Tamer.app"
open -a "/Applications/Window Tamer.app"
```

Installing in `/Applications` is recommended so Accessibility permission stays associated with a stable bundle path. `build-app.sh` signs the bundle with:

```text
designated => identifier "com.windowtamer.app"
```

This keeps the TCC identity stable across rebuilds, so **you do not need to grant Accessibility again after every `make app`**.

### Data and configuration path

The default data file is:

```text
~/Library/Application Support/Window Tamer/workspaces.json
```

For development, point Window Tamer at another file (the variable is read at process start):

```bash
WINDOW_TAMER_CONFIG=/tmp/wt-test.json "./dist/Window Tamer.app/Contents/MacOS/WindowTamer"
```

> Tip: `open -a` through LaunchServices may not inherit shell environment variables. To use `WINDOW_TAMER_CONFIG`, launch the binary directly (as above) or use `make debug`.

The file is created and updated automatically with a ~0.35 s debounce and saved on quit. Migration backups: a version 1 `workspaces.json` is copied to `workspaces.v1.backup.json` before starting fresh.

## Accessibility Permission

Window Tamer uses the Accessibility API only to:

- discover an app's windows (`AXUIElement` / `AXWindows`);
- move and resize the real window (`kAXPositionAttribute`, `kAXSizeAttribute`);
- minimize/unminimize and restore the original state when you click **Stop** or **Quit**.

It **does not** read screen pixels or inject keyboard/mouse events into apps. That is why **Screen Recording is not required**.

1. Open Window Tamer from `/Applications`.
2. Open **System Settings → Privacy & Security → Accessibility** (or click **Permissions…** in the menu bar panel).
3. Turn on the switch for **Window Tamer**.
4. Return to Window Tamer and click **Start** (or **Start / Apply** if already active).

If macOS asks you to reopen the app, quit and reopen Window Tamer. Because the ad-hoc signature has a stable requirement, rebuilds made with `make app` keep the permission. As a last resort, remove and re-add the app in the Accessibility list (or run `tccutil reset Accessibility com.windowtamer.app` and grant it again).

## Using Window Tamer

### Menu bar panel

Click the Window Tamer icon in the menu bar to open the panel:

- **Status**: green dot with "Active on assigned displays", or "Stopped".
- **Displays**: one row per physical monitor, with a setup thumbnail, display name, resolution, and an assignment menu:
  - **Free — no setup**: Window Tamer never touches windows on that display.
  - **Setup name**: assigns that setup to the display. Assignment is one-to-one: the setup previously on that display is released, and the chosen setup is removed from its previous display if any.
  - Clicking the thumbnail opens **Manage…** with that display's setup selected.
- **Start**: builds assigned setups on every display at once, starts terminals, and opens missing apps. When already active, the button becomes **Start / Apply** and reapplies layouts, reopens missing apps, and refits windows.
- **Stop**: closes Window Tamer panes (including terminals/websites) and returns app windows to their original position and size.
- **Manage…**: opens the floating editing window.
- **Quit**: exits Window Tamer, restores windows, and saves everything.

The panel is a transient `NSPopover` (420×580): it closes when you click outside or when an app window is raised by **Start**. Click the icon again to see status or click **Stop**. The management window remains available from the icon even when no layout is active.

### Management window

The **Manage…** button opens a borderless floating window (420×860, draggable by its background, no title bar). All management happens **inside it**, using pages with a Back button — no full-screen modal overlay trying to show setups, apps, and panes at once:

| Page | What you can do |
| --- | --- |
| **Setups** (home) | Choose a setup to open; `+ New` creates a setup and enters it immediately; the `⋯` menu duplicates or deletes. Each card shows a thumbnail, assigned display, and pane count. Also opens the **App Catalog**. |
| **Setup** | Edit the name, choose the **assigned display** (Free or a monitor), see the layout preview and the **Panes** list. Use **Add** to choose a catalog preset and create a pane. A `rectangle.stack N` badge indicates stacked apps; the pane `⋯` menu offers **Split Right**, **Split Bottom** (with any catalog app), **Swap App in This Space** (for 2+ apps), and **Remove Pane**. Click a pane to open its edit page. Also duplicates/deletes the setup. |
| **Edit Pane** | Edit title, type (Terminal, Web, or macOS App), type-specific fields, and for apps **Apps in this Space** (active-app radio, per-app `windowTitle`, change/remove/add apps, choose an `.app` via `NSOpenPanel`). **Save** applies and returns to the setup; **Cancel**/Back discards; **Remove** deletes the pane. |
| **App Catalog** | Manage reusable presets (Terminal, Web, macOS App). Click a preset to edit; `+` adds it to the selected setup; `⋯` edits/deletes; **New** creates a preset (already added to the current setup). |
| **Edit App** | Edit preset name, type, and fields; **Save** returns to the catalog. |

The panel can stay open while you edit without taking layout space: setups use the full display (`visibleFrame`) and the panel floats above as an auxiliary window. Close it with the header `×` when you are done; navigation is preserved when you reopen it.

### Recommended workflow

1. **Choose the setup**: in **Manage…**, click the desired setup card (or create a new one).
2. **Edit what is inside it**: on the **Setup** page, adjust the name, pick the assigned display in **Display**, and build panes with **Add** and the `⋯` menu (for example `Writing | Dashboard | Dev Server`; horizontal or vertical splits). Keep unmanaged displays **Free**.
3. **Choose a pane**: click a pane in the list to open **Edit Pane**. For an app pane, add two or more apps in **Apps in this Space** (for example TextEdit + Calculator) to swap between them in the same space; Save to return to the setup.
4. **Click Start**: already-open apps are found and fitted; closed apps are launched without stealing focus (`activates = false`); terminals start once a pane has real size.
5. **Adjust the layout**: drag the gutters between panes (resizable apps adapt; fixed-size apps recenter) or use **Manage…** to split/edit. Ratios are saved when you release the mouse. In panes with multiple apps, click **⇄** in the top-right corner to swap the visible app.
6. **Stop when done**: **Stop** or **Quit** restores the original position and size of every managed app window (including alternates in stacked panes); Window Tamer terminals are terminated.

### Keyboard shortcuts

Shortcuts live in the app's main menu (they work when a Window Tamer window is focused):

| Shortcut | Action |
| --- | --- |
| `⌘N` | New empty setup |
| `⇧⌘N` | New app in the catalog (already added to the current setup) |
| `⌘E` | Open the selected pane's editor in the floating management window |
| `⌘0` | Open **Manage Setups…** |
| `⌘W` | Remove the selected pane |
| `⌘Q` | Quit Window Tamer |
| `⌘Z` / `⇧⌘Z` | Undo / redo in text fields |
| `⌘X` / `⌘C` / `⌘V` / `⌘A` | Cut / copy / paste / select all in text fields and the focused terminal |

## App and Pane Types

`AppDefinition` and `PaneConfig` share the `kind` field:

| `kind` | Main fields | Behavior |
| --- | --- | --- |
| `terminal` | `command`, `cwd` | Runs in `$SHELL -l -i -c "<command>"` (or `-l -i` when the command is empty), with `cwd` expanding `~` and falling back to home. Sets `TERM=xterm-256color`, `COLORTERM=truecolor`, `TERM_PROGRAM=WindowTamer`. Uses SwiftTerm in a borderless window with no header. On remove/stop, sends `SIGTERM` to the process group and then `SIGKILL` if needed. |
| `web` | `url` | Loads the URL in `WKWebView` (JavaScript enabled, back/forward gestures). Without a scheme, prepends `https://`. `target=_blank` links open in the same view. |
| `app` | `appName`, `bundleId`, `appPath`, `windowTitle` (active) + `appStack`, `appStackIndex` (optional) | Locates a running instance by `bundleId`/`appPath` or opens it via `NSWorkspace.openApplication` with `activates = false`, `createsNewApplicationInstance = false`. Finds the AX window preferring `AXStandardWindow` with at least 160×120 px; `windowTitle` filters by title snippet; otherwise picks the largest. Positions/resizes through Accessibility and restores the original frame/minimized state on Stop. With `appStack`, keeps one controller per app: the active app is visible in the space and alternates stay minimized for instant swapping. |

### Details of the `.app` pane

- **Status**: `launching` → `waiting` → `running` (or `failed` with a message). While not running, the backdrop shows progress or the error with **Try Again**; **Start / Apply** also retries apps in a failure state.
- **Opening**: if the app is already running, uses the existing instance; otherwise asks `NSWorkspace` to open it without activating it. The window is searched every 0.25 s for up to ~11 s (44 attempts).
- **Geometry**: `WindowManager` computes rectangles in AppKit coordinates and converts them to AX coordinates using the primary display height. The full display area is `visibleFrame` (respecting menu bar/Dock), with a 10 pt gap between split panes.
- **Auto-fitting**: `applyFrame` always tries to resize (two passes when the app ignores the first request), verifies again after 0.12 s, and a 0.5 s timer refits the window if it is dragged away or closed. Apps that refuse sizing or have a minimum larger than the pane are centered in the available space — no permanent "fixed size" latch.
- **Backdrop**: a solid dark window behind the app covers the pane in loading/error states and fills the background around fixed-size apps. While the app is running, the backdrop sits at level `normal - 1` (behind normal windows); in loading/error it uses `normal`. `ExternalPaneUIController` skips reordering when the rectangle is unchanged, so layout reconciliation never covers the real window with a black panel.
- **Restoration**: when removing the pane, changing the display setup, clicking **Stop**, or **Quit**, `stop(restore: true)` unminimizes the app if it was hidden, restores original size/position, and reapplies its original minimized state. An app opened by Window Tamer remains open at its original position.
- **Multiple windows**: apps with dialogs/transient panels normally resolve their standard window via `AXStandardWindow`; use `windowTitle` if you need a specific window.

### Stacked apps in one pane

A `.app` pane can hold **two or more apps** in the same space. The list lives in `appStack`, and `appStackIndex` points to the active app; legacy fields `appName`/`bundleId`/`appPath`/`windowTitle` mirror the active item for compatibility and previews.

- **In the UI**: open **Manage… → Setup → [pane] → Edit Pane**; in an `.app` pane, the **Apps in this Space** section shows one row per app (radio to choose the app shown at Start, optional `windowTitle` field, `⋯` menu to change/remove). Use **Add App** to include an installed app or **Choose Another App…** to pick any `.app` via `NSOpenPanel`. The editor prevents duplicate `bundleId` values within the same pane.
- **Instant swap**: the active app fills the pane rectangle; alternates are opened when the pane starts running and stay **minimized**, preserving their saved frame. The circular **⇄** button (`arrow.left.arrow.right`) appears in the pane's top-right corner only with 2+ apps and stays above the real app window; when clicked, the previous app is minimized, the next is unminimized/resized/raised and receives focus. The button follows the pane during gutter drags and hides when the space is too small.
- **No recreation**: changing the active app updates `appStackIndex` and reconciles existing `ExternalAppController` instances inside the same `ExternalPaneUIController`; the pane, backdrop, and other panes are never recreated. If an alternate app is removed from the stack, its controller stops and its original window is restored.
- **Persistence and restoration**: the active index is saved in `workspaces.json` and survives restarting Window Tamer (the app is only shown when you click **Start**). **Stop**/**Quit** walks every controller in the stack and restores each app's original frame/minimized/hidden state.
- **Menu alternative**: the pane `⋯` menu on the Setup page offers **Swap App in This Space**; the `rectangle.stack N` badge on the pane list summarizes how many apps the space contains.

## Configuration and workspaces.json

The file is human-readable JSON, saved with sorted keys and indentation. The current version is **4**:

```json
{
  "version": 4,
  "selectedWorkspaceId": "4AD46401-B8DF-42CC-BC17-53A8062B7713",
  "apps": [
    {
      "id": "72000000-0000-4000-8000-000000000001",
      "name": "Terminal",
      "kind": "terminal",
      "command": "",
      "cwd": "",
      "url": "",
      "bundleId": "",
      "appPath": "",
      "windowTitle": ""
    },
    {
      "id": "72000000-0000-4000-8000-000000000002",
      "name": "Local Dashboard",
      "kind": "web",
      "command": "",
      "cwd": "",
      "url": "http://localhost:3000",
      "bundleId": "",
      "appPath": "",
      "windowTitle": ""
    },
    {
      "id": "72000000-0000-4000-8000-000000000003",
      "name": "TextEdit",
      "kind": "app",
      "command": "",
      "cwd": "",
      "url": "",
      "bundleId": "com.apple.TextEdit",
      "appPath": "/System/Applications/TextEdit.app",
      "windowTitle": ""
    }
  ],
  "workspaces": [
    {
      "id": "71000000-0000-4000-8000-000000000001",
      "name": "Deep Focus",
      "displayUUID": "studio-display-uuid",
      "displayName": "Studio Display",
      "root": {
        "id": "73000000-0000-4000-8000-000000000001",
        "axis": "horizontal",
        "ratios": [0.5, 0.5],
        "children": [
          {
            "id": "74000000-0000-4000-8000-000000000001",
            "pane": {
              "title": "Writing",
              "kind": "app",
              "command": "",
              "cwd": "",
              "url": "",
              "appName": "TextEdit",
              "bundleId": "com.apple.TextEdit",
              "appPath": "/System/Applications/TextEdit.app",
              "windowTitle": ""
            }
          },
          {
            "id": "74000000-0000-4000-8000-000000000002",
            "pane": {
              "title": "Dashboard",
              "kind": "web",
              "command": "",
              "cwd": "",
              "url": "http://localhost:3000",
              "appName": "",
              "bundleId": "",
              "appPath": "",
              "windowTitle": ""
            }
          }
        ]
      }
    }
  ]
}
```

A complete synthetic demo workspace used for documentation screenshots is available at [`docs/demo-workspace.json`](docs/demo-workspace.json). Copy it to `/tmp` before running so the repository file stays unchanged:

```bash
cp docs/demo-workspace.json /tmp/window-tamer-demo.json
WINDOW_TAMER_CONFIG=/tmp/window-tamer-demo.json "./dist/Window Tamer.app/Contents/MacOS/WindowTamer"
```

### Top-level fields

| Field | Meaning |
| --- | --- |
| `version` | Schema version; currently `4`. |
| `selectedWorkspaceId` | Setup selected in the management window; does not affect which displays are built. |
| `apps` | Reusable `AppDefinition` catalog used by panes and the empty-setup screen. |
| `workspaces` | List of setups; each may have `displayUUID`/`displayName` or remain free. |

### `Workspace` (setup)

| Field | Meaning |
| --- | --- |
| `id` | Setup UUID. |
| `name` | Name shown in the panel and assignment menu. |
| `root` | Root `LayoutNode`: a single `pane`, a split with `children`, or an empty object (`{ "id": "…" }`) for an empty setup. |
| `displayUUID` | CoreGraphics UUID of the assigned physical display (optional). |
| `displayName` | Localized display name at assignment time, used as fallback (optional). |

Assigning a setup to a display clears that setup's previous display and releases the setup that was previously on the target display. Window Tamer matches a display by `displayUUID` first; if a setup has no UUID, it may match by `displayName`.

### Layout tree (`LayoutNode`)

- **Pane leaf**: `{ "id": "…", "pane": { … } }`.
- **Split**: `{ "id": "…", "axis": "horizontal" | "vertical", "ratios": [0.5, 0.5], "children": [ … ] }`.
  - `horizontal`: children side by side, separated by a 10 pt vertical gutter.
  - `vertical`: children stacked, separated by a 10 pt horizontal gutter.
  - `ratios` are normalized to sum to 1 and define each child's proportion. In two-child splits, dragging the gutter updates the ratio and saves it on release; double-click restores `[0.5, 0.5]`.
  - The last child of a removed split is promoted automatically into the parent slot.
- **Empty setup**: node with neither `pane` nor `children`; displays the **Empty Setup** card while active and a themed placeholder in thumbnails.

### `PaneConfig`

Common fields: `title`, `kind` (`terminal`, `web`, `app`). Type-specific fields: `command`/`cwd` (terminal), `url` (web), `appName`/`bundleId`/`appPath`/`windowTitle` (app). The internal `restartKey` (`kind|fields`) detects changes that require recreating the pane/terminal; `.app` panes reconcile in place, including when swapping stacked apps.

For `.app` panes, the optional fields below represent a stack; when absent, Window Tamer automatically normalizes the legacy pane into a one-item stack:

| Field | Meaning |
| --- | --- |
| `appStack` | List of `AppStackItem` entries in the same space. Each item has its own `id` (UUID), `name`, `bundleId`, `appPath`, and `windowTitle`. |
| `appStackIndex` | Zero-based index of the active item in `appStack`; clamped/adjusted to a valid index when loading or saving. |

Minimal example of a pane with TextEdit and Calculator in the same space:

```json
{
  "title": "Writing",
  "kind": "app",
  "command": "",
  "cwd": "",
  "url": "",
  "appName": "TextEdit",
  "bundleId": "com.apple.TextEdit",
  "appPath": "/System/Applications/TextEdit.app",
  "windowTitle": "",
  "appStack": [
    {
      "id": "75000000-0000-4000-8000-000000000001",
      "name": "TextEdit",
      "bundleId": "com.apple.TextEdit",
      "appPath": "/System/Applications/TextEdit.app",
      "windowTitle": ""
    },
    {
      "id": "75000000-0000-4000-8000-000000000002",
      "name": "Calculator",
      "bundleId": "com.apple.calculator",
      "appPath": "/System/Applications/Calculator.app",
      "windowTitle": ""
    }
  ],
  "appStackIndex": 0
}
```

The management UI uses the `apps` catalog to populate the **Add App** menu and the replacement picker in the pane editor; `InstalledApp.discover()` scans `/Applications`, `~/Applications`, and `/System/Applications` (one level of subfolders), and **Choose Another App…** opens an `NSOpenPanel` for any `.app`.

### Migrations and backups

- **v1** (old prototype that moved windows): backs up to `workspaces.v1.backup.json` and starts with an empty setup.
- **v2 → v3**: seeds missing default apps in the catalog (Terminal, plus system Calculator and TextEdit when installed).
- **v4 + stacked apps**: `appStack`/`appStackIndex` are optional fields added without breaking earlier v4 files; old `.app` panes naturally become one-item stacks when edited/normalized.
- **v3 → v4**: adds optional display fields (`displayUUID`/`displayName`) to setups; older files are rewritten as v4 on the next change.
- The file is written atomically; read errors leave the app starting with an empty setup.

### Environment variables

| Variable | Usage |
| --- | --- |
| `WINDOW_TAMER_CONFIG` | Alternative path for `workspaces.json`. Use when launching the binary directly for testing (`WINDOW_TAMER_CONFIG=/tmp/wt.json "./dist/Window Tamer.app/Contents/MacOS/WindowTamer"`). |

## How Windows Are Managed

1. **Displays**: on launch and on `NSApplication.didChangeScreenParametersNotification`, `WindowManager` enumerates `NSScreen.screens`, obtains the `CGDirectDisplayID` and UUID via `CGDisplayCreateUUIDFromDisplayID`, and publishes a `DisplayInfo` list (id, name, `frame`, `visibleFrame`, built-in/main flags). `Store` distributes this list to thumbnails and layout computation.
2. **Layout**: for each display with an assigned setup, `computeLayout` walks the tree and produces pane rectangles and gutter positions inside that display's `visibleFrame`. An empty setup generates a centered card.
3. **Terminal/website panes**: each pane becomes a borderless `KeyableWindow` hosting `PaneHostRoot`/`PaneChromeView`; SwiftTerm only starts the process when the view has real size (`bounds > 20×20`), avoiding lost output in a zero frame. `WKWebView` loads the normalized URL. On remove/stop, the window closes and the terminal process terminates.
4. **macOS apps**: each `.app` pane creates an `ExternalPaneUIController` with a backdrop and a dictionary of `ExternalAppController` instances (one per `appStack` item, with fallback for a single app). The active controller resolves the app by `bundleId`/`appPath`, opens it if needed, finds the AX window (preferring `AXStandardWindow`), saves original frame/minimized state, applies the pane's AX rectangle, and keeps a 0.5 s verification timer. Other stack controllers also resolve/open the app but stay minimized. If the active app closes its window, status becomes `failed` and the placeholder offers **Try Again**; **Start / Apply** also reopens missing apps.
5. **Stacked app swaps**: `ExternalPaneUIController.update` compares the stack/active index, creates or removes controllers as needed, and calls `present(bodyAXRect:visible:activate:)` only on the controller that changed. The previous app is minimized, the new one receives `applyFrame(..., raise: true)` and explicit activation; a floating `SwapButtonPanel` (non-activating, `normal + 1`) hosts the **⇄** button in the pane's top-right corner and follows every rectangle change.
6. **Reconciliation**: changes in `Store` (setups, ratios, assignments, selection, running state) trigger a reentrancy-safe asynchronous reconcile; `syncExternalPanes` updates existing `ExternalPaneUIController` instances without recreating them when the pane remains `.app`; the backdrop is reordered only according to status, and `applyFrame`/`updateBodyRect` reapply geometry when the available space changes.
7. **Restoration**: `stopManaged(restore: true)` on **Stop**, setup swap, or `shutdown` walks every `ExternalAppController` (active and alternates) and restores real windows; terminals receive `SIGTERM` and, if necessary, `SIGKILL` to the process group.

### Why no capture or mirroring?

The first version tried to show real apps inside a single Window Tamer window by capturing snapshots and forwarding input via AX/CGEvent. Interaction was slow and limited, so that model was discarded. Today Window Tamer **manages real windows**: there is no ScreenCaptureKit, `SCStream`, snapshotting, or pixel post-processing. The trade-off is that macOS still sees each managed app as its own window (Mission Control/Dock), but interaction is native at the app's own speed.

## Privacy & Security

- **No screen capture**: no ScreenCaptureKit/Screen Recording API is used; the only permission required is Accessibility.
- **No backend**: Window Tamer sends no telemetry, analytics, or data to any server. The only network access comes from websites you configure in `web` panes (`WKWebView`) and commands you run in `terminal` panes.
- **Local data**: configuration lives in `~/Library/Application Support/Window Tamer/workspaces.json`; nothing is synced.
- **Shell power**: a Terminal pane executes the command you configured with your user permissions; treat the app catalog as trusted content.
- **Accessibility scope**: the permission allows moving/resizing windows of other apps; Window Tamer uses it only for active `.app` panes on assigned setups.

## Development

```bash
make build      # swift build (debug)
make app        # signed release bundle in dist/
make debug      # debug bundling + binary run in terminal
make clean      # remove .build and dist
```

- The SwiftPM package declares `platforms: [.macOS(.v14)]`, an executable `Window Tamer` with `-parse-as-library`, and the SwiftTerm `1.99.6` dependency.
- Code lives in `Sources/WindowTamer/` (see the architecture table and repository tree below). There is no Xcode project: `swift build` + `scripts/build-app.sh` assemble the `.app`.
- To test without touching your real configuration, use `WINDOW_TAMER_CONFIG=/tmp/wt-test.json` and run the binary directly. To exercise real displays/permissions, grant Accessibility to the installed app (or binary) in System Settings.
- `scripts/build-app.sh` accepts `debug`/`release` as its first argument; it changes directory to the repository root, so it works from any directory.
- There is no automated test suite in the repository yet; when contributing, validate `make app` and the manual flow **Start → drag gutter → Stop** on at least one setup with a real app and a terminal/web pane.

### Manual verification checklist

1. `make app` finishes with `Built dist/Window Tamer.app`.
2. The icon appears in the menu bar (and there is no Dock icon).
3. **Manage…** opens/closes the floating panel; assigning a setup to a display persists after restarting the app.
4. **Start** opens missing apps, fits existing ones, and leaves no black panes; dragging a gutter adapts real windows.
5. **Step navigation**: in **Manage…**, choose a setup → edit name/display → click a pane → edit it → save back to the setup. No full-screen overlay should appear.
6. **Stacked apps**: in **Edit Pane → Apps in this Space**, add a second app, save, and check for the **⇄** button in the pane's top-right corner; swapping should minimize the current app, fit and activate the next one, and the button should follow the pane while dragging a gutter.
7. **Stop** returns original frames (including alternate stacked apps); **Quit** terminates terminals and restores windows.

## Repository Layout

```text
window-tamer/
├── Package.swift                 # SwiftPM: macOS 14+, Window Tamer executable, SwiftTerm 1.99.6
├── Package.resolved              # dependency pins
├── Makefile                      # build/app/run/debug/clean
├── AGENTS.md                     # contributor and AI-agent contribution standards
├── README.md                     # this document
├── .gitignore                    # .build/, .swiftpm/, dist/, .DS_Store
├── Casks/
│   └── window-tamer.rb           # Homebrew cask definition
├── Resources/
│   └── icon_1024.png             # source icon used to generate WindowTamer.icns
├── docs/
│   ├── demo-workspace.json       # synthetic demo configuration (safe to share)
│   ├── media-kit.md              # screenshot guide + commercial video storyboard
│   ├── reference-screens.md      # managed screen reference image guide
│   ├── media/
│   │   ├── window-tamer-commercial.mp4         # 24 s vertical commercial (English)
│   │   └── window-tamer-commercial-poster.jpg  # poster frame
│   └── screens/
│       ├── management-setups.png # Setups home page
│       ├── setup-detail.png      # Setup detail page
│       ├── pane-editor.png       # Pane editor with stacked apps
│       ├── app-catalog.png       # App catalog page
│       ├── app-editor.png        # App editor page
│       ├── tray-panel.png        # Menu bar panel
│       └── reference-*.png       # synthetic managed-screen references
├── scripts/
│   ├── build-app.sh              # build + bundle + .icns + stable ad-hoc codesign
│   └── make-icon.py              # optional icon_1024.png generator (Pillow)
└── Sources/
    └── Window Tamer/
        ├── WindowTamerApp.swift    # main accessory app, AppDelegate, menus
        ├── Models.swift          # PaneConfig, AppDefinition, LayoutNode, Workspace, DisplayInfo
        ├── Store.swift           # JSON v4, migrations, setup↔display assignment, CRUD
        ├── Theme.swift           # solid dark palette
        ├── TrayPanel.swift       # menu bar panel + thumbnails
        ├── SidebarView.swift     # floating panel pages: Setups → Setup → Apps
        ├── ManagementChrome.swift # header, fields, and shared page components
        ├── PaneHostViews.swift   # Terminal/Web pane, app placeholder/backdrop, empty state
        ├── PaneEditorView.swift  # in-window pane and app editor pages
        ├── TerminalPane.swift    # SwiftTerm + shell + cleanup
        ├── WebPane.swift         # WKWebView
        ├── ExternalApp.swift     # real window control via Accessibility
        └── WindowManager.swift   # menu bar, multi-display geometry, reconciliation, restoration
```

## Media & Video Assets

The [`docs/media-kit.md`](docs/media-kit.md) file includes a short commercial storyboard, on-screen copy ideas, color palette, and tips for recording b-roll without exposing personal data. Screenshots are 2× PNGs with synthetic display names and demo data. To capture live footage safely:

```bash
cp docs/demo-workspace.json /tmp/window-tamer-demo.json
WINDOW_TAMER_CONFIG=/tmp/window-tamer-demo.json "./dist/Window Tamer.app/Contents/MacOS/WindowTamer"
```

Use synthetic setup/app names, a clean desktop, and a separate macOS user account or recording display if you need to hide personal information.

## Troubleshooting

| Symptom | Likely cause / solution |
| --- | --- |
| **Panes start black** | Make sure you are using the current build (the backdrop stays behind the real window while the app is running). Click **Stop** then **Start**. If an app failed to open, the pane should show the error message and **Try Again** — if it is completely black, close and reopen Window Tamer or rebuild. |
| **⇄ button does not appear** | It only exists in `.app` panes with an `appStack` of 2+ apps and is hidden when the pane is smaller than ~46×46 pt. Open **Manage… → Setup → [pane] → Apps in this Space**, add another app, and save; the button appears in the top-right corner of the space. |
| **Alternate app closed while minimized does not return** | If a stack app was closed while minimized, select it with **⇄** (or **Swap App in This Space**) and use **Try Again** / **Start / Apply** to reopen it; Window Tamer tries to reopen it when switching to that app. |
| **Apps do not move or open** | Missing or revoked **Accessibility** permission. Open System Settings → Privacy & Security → Accessibility, enable Window Tamer, and click **Start / Apply**. The panel's **Permissions…** button also opens that settings pane. |
| **App window not found** | The app may be full screen/protected, may have closed its window, or may only expose transient panels. Open the app's main window, close extra dialogs, or fill in **Window Title** in the pane editor. Window Tamer ignores transient windows and looks for `AXStandardWindow` with ≥160×120. |
| **Calculator/other app stays small in the center** | Expected for fixed-size apps or when the app's minimum size is larger than the pane. Window Tamer tries to resize on every change; if the app refuses, it centers it in the available space. |
| **Menu bar panel disappeared** | Window Tamer is an accessory app; check whether the icon is hidden behind other icons/the notch or the app quit. Reopen `/Applications/Window Tamer.app`. The panel also closes when you click outside — click the icon again. |
| **Display changed place/name and setup did not apply** | Assignment uses the display's CoreGraphics UUID; if the monitor was reconnected through another port/adapter, the UUID may change. Reassign the setup in **Manage… → [setup] → Display** (or from the menu bar panel's assignment menu). |
| **Two identical apps compete for the same pane** | Each app has one real window; avoid using the same app in two active setups at once. |
| **Terminal is black or has no output** | SwiftTerm only starts the process when the pane has real size; confirm the pane is >20×20 and the command exists in the login shell. Run `make debug` and check the terminal for logs/errors. |
| **Corrupted/invalid configuration** | Quit Window Tamer and edit `~/Library/Application Support/Window Tamer/workspaces.json` (make a copy first). Invalid JSON makes the app start with an empty setup; restore the copy to recover. |
| **Old app opened after migration without panes** | Expected: v1 was a prototype that moved windows and is not re-imported. Create new setups or copy the backup in `workspaces.v1.backup.json`. |

## Known Limitations

- **Real windows**: Mission Control, Dock, and the ⌘Tab switcher still see each managed app as a separate window; Window Tamer does not merge different processes into one window.
- **Accessibility dependency**: apps without an AX window, in native full screen, protected by DRM, or that refuse position/size may not fit; fixed-size apps are centered.
- **Minimum size**: if an app's minimum is larger than the pane, the window may be larger than its space and visually overlap the gutter/neighbor; Window Tamer centers it but cannot force a size below the app's minimum.
- **Multiple windows**: automatic selection picks the largest `AXStandardWindow`; use `windowTitle` for specific cases.
- **Repeated app**: the same app in two simultaneously active setups (or twice in the same stack, prevented by the editor) competes for the same real window.
- **Stacked apps**: only the active app in each pane is visible; alternates stay open and minimized by Window Tamer, so they still appear in the Dock/⌘Tab and can be restored individually by **Stop**. The **⇄** button is a floating Window Tamer auxiliary window and appears only in panes with 2+ apps; there is no global keyboard shortcut to swap the active app yet.
- **Terminal**: not a full terminal multiplexer/tab manager; stopping Window Tamer or removing the pane terminates the corresponding terminal process. Scrollback history is limited to what SwiftTerm keeps in memory.
- **No Dock/main menu bar**: the app is an accessory; setup operations happen through the menu bar panel and floating management window. Menu shortcuts work when a Window Tamer window is focused.
- **No launch at login** and no automatic restoration of a "running" state after restarting the app: setups are persisted, but clicking **Start** is explicit.
- **Display UUID**: depends on the stability of the CoreGraphics UUID provided by macOS; `displayName` fallback is used only when a setup has no UUID.
- **No license file / signed distribution yet**: the bundle is ad-hoc signed for local use; it is not notarized or distributed through the Mac App Store.

## Roadmap

Ideas for future iterations (not implemented yet):

- [ ] Automated geometry/reconciliation tests and Accessibility UI tests.
- [ ] Optional start at login (`SMAppService`) and remember active state across restarts.
- [ ] More visual layout editing (drag apps between panes, richer split tree previews).
- [ ] Manual window picker when an app has multiple windows (`windowTitle` with visual selector).
- [ ] Global shortcut to cycle the active app in a stacked pane and a visual hint of the next app on **⇄**.
- [ ] Subtle right-click actions/controls for borderless panes (without spending title bar space).
- [ ] More than two children per split / richer predefined layout templates.
- [ ] Rotating automatic backups of `workspaces.json` and a "Restore Defaults" action.
- [ ] Additional UI localization (English ships by default) and appearance preferences.
- [ ] Optional release/notarization script for distribution outside local use.

## Contributing

Window Tamer is created and maintained by [Dieik Ramos](https://github.com/DieikRamos). Suggestions and pull requests from collaborators and the community are welcome. Before opening a PR:

1. Run `make app` and verify the bundle builds and signs cleanly.
2. Test the **Start → drag gutter → Stop** flow on at least one setup with a real app and a Terminal/Web pane.
3. Keep commits in [Conventional Commits](https://www.conventionalcommits.org/) style (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`).
4. Clearly describe before/after behavior and, if possible, attach a sanitized screenshot (no personal data).

## Credits

- **Creator & lead collaborator:** [Dieik Ramos (@DieikRamos)](https://github.com/DieikRamos)
- **Community collaborators:** thanks to everyone who reports issues, tests layouts, or contributes code and documentation — see the [contributors graph](../../graphs/contributors).

## History

- **v0.2 / schema v4 (current)** — Renamed the app, bundle (`com.windowtamer.app`), and documentation to **Window Tamer**. Native menu bar app with per-display persisted setups, thumbnails, **Start/Stop**, headerless panes, and auto-fitting; manages real windows via Accessibility with frame restoration and fixed backdrop ordering. Includes **stacked apps in one pane** (`appStack`/`appStackIndex`) with a floating **⇄** button for instant swapping, and step-by-step management inside the floating window.
- **Experimental (discarded)** — attempt to embed real apps in a single Window Tamer window using ScreenCaptureKit/snapshots and AX/CGEvent input; replaced by real-window management because interaction was slow and limited.
- **v0.1 / schema v2–v3** — single-window app with sidebar, Terminal/Web panes, and an empty default organization; v1 migration with backup.
- **v1 prototype** — first proof of concept moving external windows; preserved only as a configuration backup.

## License

No license file is included yet. All rights reserved by Dieik Ramos and contributors; please open an issue before reusing the code or assets.

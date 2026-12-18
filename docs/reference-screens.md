# Managed Screen Reference Images

These high-resolution references show what Window Tamer layouts look like on managed displays. They are rendered from the built-in demo workspace using a SwiftUI reference renderer with **synthetic content, generic project names, and fictional displays** — no real app content, accounts, files, or personal data are included.

The layouts mirror the `docs/demo-workspace.json` setups and pane proportions. Window Tamer itself draws no title bars over panes: Terminal and Web panes are borderless, while macOS App panes show the real app's own native window chrome. The floating **⇄** button appears only on panes with two or more stacked apps.

## Image inventory

| File | Resolution | Setup / display | Layout | Pane content |
| --- | --- | --- | --- | --- |
| [`screens/reference-deep-focus.png`](screens/reference-deep-focus.png) | 2560 × 1440 | **Deep Focus** / Studio Display | Horizontal 68 / 32; right side split vertically 50 / 50 | **Writing** macOS app (TextEdit-like, active stack item) · **Local Dashboard** Web pane · **Dev Server** Terminal pane · **⇄** button visible |
| [`screens/reference-deep-focus-calculator.png`](screens/reference-deep-focus-calculator.png) | 2560 × 1440 | **Deep Focus** / Studio Display | Same layout after swapping the stacked app | **Calculator** centered as a fixed-size macOS app (active stack item) · **⇄** button still in the pane's top-right corner |
| [`screens/reference-research-notes.png`](screens/reference-research-notes.png) | 1512 × 982 | **Research & Notes** / Built-in Display | Horizontal 56 / 44 | **Docs** Web pane (synthetic developer documentation) · **Notes** macOS app with checklist |
| [`screens/reference-build-monitor.png`](screens/reference-build-monitor.png) | 1920 × 1080 | **Build & Monitor** / free-test display | Horizontal 58 / 42; right side split vertically 58 / 42 | **Dev Server** Terminal pane · **Tests** Terminal pane · **Preview** Web pane (synthetic landing page) |
| [`screens/reference-launchpad.png`](screens/reference-launchpad.png) | 1920 × 1080 | **Launchpad** / Portable Monitor | Single pane, 100% | **Scratchpad** Terminal pane with synthetic commands and build output |

## What each reference demonstrates

### Deep Focus — native app pane with stacked apps
- Real macOS app window with its own traffic lights, toolbar, and document editing surface (no Window Tamer header stealing space).
- Borderless Web pane with a responsive local dashboard.
- Borderless Terminal pane with `npm run dev` and Vite-style output.
- The **⇄** swap badge sits in the top-right corner of the app pane and stays above the app window.

### Deep Focus (Calculator state) — instant swap + fixed-size centering
- Same pane, same layout, same post-swap geometry: only the active stacked app changed.
- Calculator refuses to fill the pane, so Window Tamer centers it inside the dark pane backdrop instead of stretching or latching it.
- The **⇄** button remains available to swap back to the writing app.
- Useful for a before/after crossfade in a video or a two-frame carousel in a store listing.

### Research & Notes — web reading + notes app
- Web pane rendered as a clean documentation browser (synthetic docs, no third-party content).
- Native Notes app with sidebar, checklist, and accent color.
- Shows how different resolutions scale: 1512 × 982 matches the Built-in Display profile from the demo workspace.

### Build & Monitor — three-pane developer workspace
- Two independent Terminal panes: dev server and test runner.
- A compact local Web preview pane below the tests.
- Good example of a nested split with different ratios (58 / 42 horizontally, 58 / 42 vertically).

### Launchpad — single full-screen terminal
- A single pane fills the display with a borderless scratchpad terminal.
- Shows the minimal "one pane, one space" case.
- Safe generic prompt (`~ %`) and synthetic demo commands; no user paths or names.

## Asset notes for video and store listings

- **Color profile:** sRGB PNG, crisp 2× typography, dark Window Tamer palette.
- **Crops:** all references are safe to crop; keep the **⇄** badge visible in top-right when showing stacked apps.
- **Overlay text:** use `reference-deep-focus.png` for the "real windows" beat, `reference-deep-focus-calculator.png` for the "two apps, one space / instant swap" beat, and `reference-build-monitor.png` for the "split your workspace" beat.
- **Aspect ratios:**
  - 16:9: `reference-deep-focus*.png`, `reference-build-monitor.png`, `reference-launchpad.png` (use as 1920 × 1080 or 2560 × 1440 backgrounds).
  - 1.54:1: `reference-research-notes.png` (Built-in Display reference).
- **No real windows were captured.** All content is synthetic and rendered for reference/commercial use; see the [Media Kit](media-kit.md) for the storyboard and b-roll checklist.

## Reproducing the demo

The synthetic layout data lives in [`demo-workspace.json`](demo-workspace.json). Copy it to `/tmp` before launching so the committed file stays untouched:

```bash
cp docs/demo-workspace.json /tmp/window-tamer-demo.json
WINDOW_TAMER_CONFIG=/tmp/window-tamer-demo.json "./dist/Window Tamer.app/Contents/MacOS/WindowTamer"
```

The display UUIDs and names in the demo are deliberately synthetic; assign your own displays in Window Tamer if you want to exercise the live layouts.

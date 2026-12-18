# Window Tamer Media Kit

This folder is the visual asset and storyboard kit for **Window Tamer** — the native macOS window manager that turns each display into a ready-to-use layout without screen capture or mirroring.

Everything here is **synthetic demo data**: generic setup names, generic app presets, and fictional display names. No personal desktop content, accounts, real workspace layouts, or hardware identifiers are included.

## 1. Brand at a glance

| Item | Value |
| --- | --- |
| Product name | **Window Tamer** |
| Repository name | `window-tamer` |
| Tagline | **Your displays, ready for work.** |
| Product category | Native macOS menu bar window manager |
| Primary promise | Real windows, real speed, zero capture/mirroring |
| Key differentiator | Stacked apps in one pane with an instant **⇄** swap button |
| Proof points | Per-display setups, live thumbnails, draggable split panes, accessible layout editing, automatic window fitting |

## 2. Screenshot assets

All screenshots are 2× PNG exports (840 px wide) rendered from the actual SwiftUI views with demo data and synthetic displays.

| File | Logical size | What it shows | Suggested headline |
| --- | --- | --- | --- |
| [`screens/tray-panel.png`](screens/tray-panel.png) | 420 × 580 | Menu bar panel with three displays, live layout thumbnails, assignment dropdowns, Start button | "Every display. One click." |
| [`screens/management-setups.png`](screens/management-setups.png) | 420 × 860 | Setups home page with four layouts, display summaries, pane counts, and App Catalog entry | "Choose a setup." |
| [`screens/setup-detail.png`](screens/setup-detail.png) | 420 × 860 | Setup detail with name, display picker, live layout preview, pane list, duplicate/delete actions | "Edit what is inside." |
| [`screens/pane-editor.png`](screens/pane-editor.png) | 420 × 860 | Edit Pane page with Terminal/Web/macOS App type picker and two stacked apps in one space | "Two apps. One space." |
| [`screens/app-catalog.png`](screens/app-catalog.png) | 420 × 860 | App Catalog with terminal, website, and macOS app presets | "Reusable building blocks." |
| [`screens/app-editor.png`](screens/app-editor.png) | 420 × 860 | Edit App page with name, type picker, macOS app selector, path, and optional window title | "Bring any app." |
| [`screens/reference-deep-focus.png`](screens/reference-deep-focus.png) | 2560 × 1440 | Managed screen reference: **Deep Focus** with Writing app, Local Dashboard, Dev Server, and the floating ⇄ button | "Real windows. One clean layout." |
| [`screens/reference-deep-focus-calculator.png`](screens/reference-deep-focus-calculator.png) | 2560 × 1440 | Same screen after swapping to **Calculator**, centered as a fixed-size app | "Two apps. One space. Instant swap." |
| [`screens/reference-research-notes.png`](screens/reference-research-notes.png) | 1512 × 982 | Managed screen reference: **Research & Notes** with Docs Web pane and Notes app | "Read and capture, side by side." |
| [`screens/reference-build-monitor.png`](screens/reference-build-monitor.png) | 1920 × 1080 | Managed screen reference: **Build & Monitor** with Dev Server, Tests, and Preview | "Build, test, and preview at a glance." |
| [`screens/reference-launchpad.png`](screens/reference-launchpad.png) | 1920 × 1080 | Managed screen reference: **Launchpad** with one full-display scratchpad terminal | "One pane. All focus." |
| [`media/window-tamer-commercial.mp4`](media/window-tamer-commercial.mp4) | 1080 × 1920 · 24 s | Finished English vertical commercial: **Window Tamer — Tame your windows** (H.264 + AAC) | "Tame your windows." |
| [`media/window-tamer-commercial-poster.jpg`](media/window-tamer-commercial-poster.jpg) | 1080 × 1920 | Poster frame for the commercial end card | "Tame your windows." |

### Suggested crops

- **Vertical/social (9:16)**: crop to the top 420 × 740 of each management screenshot, or center a 420 × 460 crop on the page header plus first content group.
- **Hero montage**: place `tray-panel.png` on the left and `setup-detail.png` / `pane-editor.png` overlapping on the right at 70–80% scale with a soft shadow.
- **Feature callout**: zoom into `pane-editor.png` around the **Apps in this Space** section and add a circular highlight around the **⇄** copy/hint.
- **Store/hero card**: use `Resources/icon_1024.png` at 120–160 px beside "Window Tamer" and the tagline.

## 3. Color and typography

| Role | Value |
| --- | --- |
| Window background | `#0E0F13` |
| Sidebar / panel background | `#121419` |
| Pane header | `#1B1E24` |
| Pane body | `#111317` |
| Gutter / gap | `#0B0C0F` |
| Accent blue | macOS system accent blue (approx. `#0A84FF`) |
| Pane type colors (thumbnails) | App blue `#3D6DCC`, Terminal green `#2E8C61`, Web purple `#6E59CC` |
| Highlight purple | `#8B5CF6` |
| Success green | `#10B981` |
| Warning orange | system orange |

**Typography**: system font (SF Pro / SF Mono for paths and URLs). Keep title cards bold and short, 3–5 words per line. UI screenshots themselves are rendered in the system font for authenticity.

## 4. Messaging

### One-liner

> Window Tamer turns every macOS display into a saved, ready-to-use layout — with real app windows and zero screen capture.

### Short description

> Window Tamer is a native macOS menu bar window manager. Assign a setup to each display, press Start, and your real apps snap into place. Split terminals and websites live in borderless panes, while macOS apps stay native windows positioned through Accessibility. Add multiple apps to one pane and swap between them instantly with the ⇄ button.

### Feature bullets

1. **Per-display setups** — one layout per physical monitor; free displays are never touched.
2. **Real windows, native interaction** — Window Tamer positions windows through Accessibility. No mirroring, no snapshots, no Screen Recording.
3. **Stacked apps in one space** — keep two or more apps in a pane and swap instantly with the floating ⇄ button.
4. **Draggable layouts** — split panes horizontally or vertically, drag gutters to resize, and save proportions automatically.
5. **Step-by-step floating manager** — Setups → Setup → Pane, all inside one 420 × 860 window.
6. **Privacy by design** — no telemetry, no screen capture, local JSON configuration only.

## 5. 30-second commercial storyboard

**Working title:** *Ready for Work*  
**Format:** 16:9 (1920 × 1080), cutdowns for 9:16 and 1:1  
**Tone:** Calm, confident, precise; crisp UI motion over a clean dark gradient background.

| Time | Visual | On-screen text | Audio / motion |
| --- | --- | --- | --- |
| 0.0–3.0 s | Dark background. Window Tamer menu bar icon pulses into view; a single display outline fades in. | **Your displays, ready for work.** | Soft synth hit; slow push-in. |
| 3.0–7.0 s | `tray-panel.png` slides in; color-coded layout thumbnails animate into their splits. | **One setup per display.** | Light tick/whoosh as each pane locks in. |
| 7.0–11.0 s | `reference-deep-focus.png` fades into a real layout: a macOS app window, a dashboard, and a terminal; panes slide into their rectangles without extra title bars. | **Real windows. Native speed. No screen capture.** | Clean bass pulse; windows land on beat. |
| 11.0–15.0 s | Cursor drags a gutter; app window and panes resize smoothly; fixed-size Calculator recenters. | **Drag. Resize. It adapts.** | Subtle rubber-band/slide sound. |
| 15.0–21.0 s | Cut to `pane-editor.png`; two app cards stack in the same space; crossfade `reference-deep-focus.png` → `reference-deep-focus-calculator.png` while the floating **⇄** button glows. | **Two apps. One space. Instant swap.** | Rising two-note motif; swap click on the beat. |
| 21.0–25.0 s | Quick montage of `management-setups.png` → `setup-detail.png` → `app-catalog.png` → `app-editor.png` with smooth slide transitions. | **Setups → Setup → Pane. Everything in one window.** | Rhythmic UI ticks. |
| 25.0–30.0 s | Everything collapses to a clean Window Tamer icon and wordmark on dark background. | **Window Tamer** / *Your displays, ready for work.* / "macOS 14+ · Accessibility powered · No screen recording" | Final warm synth chord; button click; logo settles. |

## 6. 15-second cutdown (social/vertical)

| Time | Visual | On-screen text |
| --- | --- | --- |
| 0.0–2.5 s | Window Tamer icon + display outline. | **Your displays, ready for work.** |
| 2.5–5.5 s | `tray-panel.png` with thumbnails animating; press Start. | **One setup per display.** |
| 5.5–9.0 s | Pane editor with stacked apps; **⇄** swap animates. | **Two apps. One space. Instant swap.** |
| 9.0–12.0 s | Gutter drag + windows adapting. | **Real windows. Native speed.** |
| 12.0–15.0 s | Logo end card with privacy badges. | **Window Tamer** / *No screen capture · No telemetry* |

## 7. Live-action / screen-recording b-roll checklist

If you record real app behavior for the commercial, isolate the demo from your personal desktop:

1. Copy the synthetic demo configuration:
   ```bash
   cp docs/demo-workspace.json /tmp/window-tamer-demo.json
   ```
2. Launch the demo instance directly:
   ```bash
   WINDOW_TAMER_CONFIG=/tmp/window-tamer-demo.json "./dist/Window Tamer.app/Contents/MacOS/WindowTamer"
   ```
3. Use a clean desktop with a neutral wallpaper, no notifications, and no personal browser tabs, chat workspaces, filenames, or account names.
4. Prefer a separate macOS user account for recording; if you use your main account, hide personal windows and disable notification banners first.
5. Assign only the demo displays you want to manage in Window Tamer (displays are stored per physical UUID; screenshots in this kit use synthetic display names).
6. Recommended shots:
   - Menu bar icon click → tray panel opens → hover a display thumbnail → press Start.
   - Real app windows sliding into place; drag a gutter slowly; release.
   - Stacked pane swap: click **⇄**, hold briefly on each app.
   - Management flow: Setups → Setup → Pane → Save.
   - Stop → windows return to their original positions.
7. Record at 60 fps in 16:9 at 1920 × 1080 or higher; keep UI motion smooth and avoid rapid zooms over small text.

## 8. Motion and editing notes

- **Background**: dark charcoal gradient (`#0E0F13` to `#121419`) with faint blurred accent glows in blue (`#0A84FF`) and purple (`#8B5CF6`).
- **Transitions**: 12–20 frame ease-in-out slides and opacity fades; avoid flashy spins or distorted UI.
- **Callouts**: thin rounded outlines in accent blue with 2–4 px stroke; use sparingly on **⇄**, stacked app cards, and the Split menu.
- **Shadows**: soft, large-radius drop shadows on floating screenshots so they read as product UI, not flat images.
- **Text**: SF Pro Display Bold for headlines, SF Pro Text Regular for captions; keep captions at least 36 px tall at 1080p.
- **Sound**: minimal electronic pulse, soft UI ticks, and one warm resolving chord at the end card.
- **Accessibility**: keep on-screen text high contrast; never rely on color alone to show state changes; include captions in the final exports.

## 9. Disclaimers and safe claims

Use only claims that match the product:

- ✅ "Positions real app windows through Accessibility."
- ✅ "No screen capture, no mirroring, no Screen Recording permission."
- ✅ "No telemetry or analytics."
- ✅ "Per-display setups saved locally as JSON."
- ❌ Avoid "fully automated setup," "syncs across devices," "sandboxes or contains apps," or "works with every app" (some apps refuse sizing, use full screen, or expose no AX window).

Suggested small print on the end card:

> Requires macOS 14 or later and Accessibility permission. Real macOS apps remain separate native windows. Product UI and demo layouts shown are illustrative.

## 10. File checklist for editors

- [x] `docs/screens/tray-panel.png`
- [x] `docs/screens/management-setups.png`
- [x] `docs/screens/setup-detail.png`
- [x] `docs/screens/pane-editor.png`
- [x] `docs/screens/app-catalog.png`
- [x] `docs/screens/app-editor.png`
- [x] `docs/screens/reference-deep-focus.png`
- [x] `docs/screens/reference-deep-focus-calculator.png`
- [x] `docs/screens/reference-research-notes.png`
- [x] `docs/screens/reference-build-monitor.png`
- [x] `docs/screens/reference-launchpad.png`
- [x] `docs/demo-workspace.json`
- [x] `docs/reference-screens.md`
- [x] `docs/media/window-tamer-commercial.mp4`
- [x] `docs/media/window-tamer-commercial-poster.jpg`
- [x] `Casks/window-tamer.rb`
- [x] `Resources/icon_1024.png`
- [x] `README.md` screenshot gallery and product copy

All screenshots are synthetic, contain no personal data, and may be reused to promote Window Tamer.

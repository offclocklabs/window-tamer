# AGENTS.md

Guidance for AI coding agents and human contributors working on **Window Tamer**.

## Project identity

- **Product name:** Window Tamer (always use this name in UI, docs, scripts, and release assets).
- **Repository:** `offclocklabs/window-tamer` — a native Swift / SwiftUI / AppKit macOS app.
- **Bundle:** `Window Tamer.app`; bundle identifier `com.windowtamer.app`; executable and Swift target `WindowTamer`.
- **Minimum OS:** macOS 14 (Sonoma), Apple silicon (arm64) for published builds.
- **Homebrew tap:** separate repository `offclocklabs/homebrew-window-tamer`. The main repository is named `window-tamer`, so it cannot be tapped directly by `brew tap offclocklabs/window-tamer`. Keep `Casks/window-tamer.rb` in sync between the two repositories.
- `CFBundleExecutable` and `CFBundleIconFile` are `WindowTamer` (no space); `CFBundleName` and `CFBundleDisplayName` are `Window Tamer`. Paths containing `Window Tamer.app` must stay quoted in shell scripts and documentation.

## Non-negotiable architecture constraints

Window Tamer is a **window manager / shell**, not a reimplementation of terminals, browsers, chats, or other apps.

- **Never add screen capture or mirroring.** Do not use ScreenCaptureKit, `SCStream`, snapshots, pixel post-processing, or CGEvent input forwarding. Real macOS apps keep running in their own processes; Window Tamer only moves and resizes their real windows through **Accessibility (AX)**.
- **Accessibility only.** Screen Recording must never be required. If a feature needs Screen Recording to work, it does not belong in this architecture.
- **No legacy control model.** Apps fill their pane rectangles directly. Do not add custom per-pane title bars or overlay headers over apps/terminals/websites. Stacked-app switching uses only the small floating **⇄** auxiliary panel, which stays non-activating and hides in very small panes.
- **Menu-bar accessory app.** Keep the app `.accessory` (no Dock icon, no main titled window). User interaction starts from the status item and the floating management panel.
- **Per-display persisted setups.** A setup is assigned one-to-one to a physical display using CoreGraphics `displayUUID` (with `displayName` as fallback). Displays marked **Free** are never touched. Prevent duplicate `bundleId` within a stack and avoid assigning the same app to two simultaneously active setups.
- **Automatic adaptation without a fixed-size latch.** When a pane rectangle changes, try resizing the app window. Fixed-size or minimum-size apps are centered in the pane; never permanently latch a window as "fixed".
- **Backdrop ordering matters.** While a pane is running, its backdrop stays behind the real app window (`normal - 1`); loading/error uses `.normal`. Avoid ordering/raising a backdrop over the real window, and avoid redundant rect updates (historically caused black panes).
- **Borderless panes.** Terminal and Web panes have no custom header. Clean up terminal process groups on pane removal/Stop and restore real app frames, minimized state, and hidden state on Stop/Quit.
- **Persistence compatibility.** `workspaces.json` is schema version 4. Any schema/field change needs a safe migration, backward-compatible decoding where possible, and updated documentation/examples. Stacked apps live in optional `appStack` + `appStackIndex`, with legacy fields mirroring the active item.

## UI, copy, and repository language

- **English only** for UI strings, accessibility labels, help text, comments, documentation, scripts, and plist metadata (`CFBundleDevelopmentRegion = en`).
- Use the existing dark palette from `WTTheme`, compact system typography, and the step-based in-window navigation (`ManagementPage`: Setups → Setup → Pane/App). Do not reintroduce full-screen editor overlays.
- Preserve user-facing behavior unless the task explicitly changes it. Keep edits focused; do not do drive-by refactors.
- **No personal data in the repository.** Do not commit real display UUIDs/names, personal app presets, real desktop screenshots, company names, private paths such as `/Users/...`, secrets, or telemetry endpoints. Demo/screenshot content must be synthetic and generic.
- The only intentional attribution is the Credits section in `README.md`; do not add personal information elsewhere.
- Configuration lives at `~/Library/Application Support/Window Tamer/workspaces.json`; override for tests with `WINDOW_TAMER_CONFIG=/tmp/…json`. Do not commit a user's real config.

## Media and documentation

- Product screenshots live in `docs/screens/`; the commercial cut and poster live in `docs/media/window-tamer-commercial.{mp4,jpg}`. Keep the poster consistent with the final end card of the video.
- Screenshots/references are rendered from synthetic demo data (`docs/demo-workspace.json`), not screen captures. Update `docs/media-kit.md` and `docs/reference-screens.md` when adding/replacing assets.
- GitHub strips raw `<video>` tags from README Markdown. To embed a playable video, place the bare GitHub user-attachment URL alone inside `<div align="center">…</div>` (the surrounding blank lines matter). Do not replace it with raw `<video>`/`<source>` tags.
- Keep README commands copy-pasteable and quote paths with spaces (`"dist/Window Tamer.app"`, `"/Applications/Window Tamer.app"`).

## Build, test, and verify

Requirements: macOS 14+, Swift 6 command-line tools (Xcode Command Line Tools), first build internet access for SwiftTerm 1.99.6.

```bash
make app        # release build + bundle + icon + stable ad-hoc signature
make run        # build and open dist/Window Tamer.app
make debug      # debug build and run binary in terminal
make clean      # remove .build and dist
```

`scripts/build-app.sh` compiles SwiftPM, assembles `dist/Window Tamer.app`, generates `WindowTamer.icns`, strips release symbols, and ad-hoc signs with the stable requirement `identifier "com.windowtamer.app"`.

Before finishing a change:

1. Build: `swift build -c release` or `make app`.
2. Verify bundle/signature:
   ```bash
   codesign --verify --deep --strict "dist/Window Tamer.app"
   /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "dist/Window Tamer.app/Contents/Info.plist"
   ```
3. Verify release cleanliness (from a neutral path/clean archive, not only the developer's checkout):
   ```bash
   strings "dist/Window Tamer.app/Contents/MacOS/WindowTamer" | grep -Ei 'my-tools|Syngenta|/Users/|@gmail\\.com' || true
   ```
   Release builds must be `strip -S -x` and must not embed builder paths or personal strings.
4. Test behavior with a temporary config, never the user's real `workspaces.json`:
   ```bash
   cp docs/demo-workspace.json /tmp/window-tamer-demo.json
   WINDOW_TAMER_CONFIG=/tmp/window-tamer-demo.json "./dist/Window Tamer.app/Contents/MacOS/WindowTamer"
   ```
5. Do not interfere with the user's desktop: avoid unnecessary mouse/AX automation, do not kill a running Window Tamer app, do not click through test windows on the user's screen, and do not run destructive commands against their real config or `/Applications` unless explicitly asked.
6. If you change UI layout, regenerate affected screenshots with the offscreen render approach used by the project rather than screen-capturing the desktop.
7. Remove temporary artifacts and never commit `.build/`, `dist/`, `.DS_Store`, or scratch files.

Changing `com.windowtamer.app` or the bundle identity resets macOS Accessibility permission; document that in release notes/user guidance if it ever changes.

## Release checklist

1. Bump the version consistently in `scripts/build-app.sh` (`CFBundleShortVersionString`/`CFBundleVersion`), README badge, and `Casks/window-tamer.rb`.
2. Build from a clean snapshot/archive in a neutral directory (for example `/tmp/wt-release-src`) so release binaries contain no local build paths. Strip release symbols and sign with the stable requirement.
3. Create `WindowTamer-<version>.zip` and `WindowTamer-<version>.dmg` (include an `Applications` symlink in the DMG root) plus `SHA256SUMS.txt`.
4. Verify downloaded artifacts with `shasum -a 256 -c SHA256SUMS.txt`, verify codesign, and scan the binary/bundle for personal paths/strings.
5. Update the cask SHA-256 and URL, publish the release on the main repo (`offclocklabs/window-tamer`) with ZIP/DMG/SHA256SUMS and notes, and mirror the cask plus DMG/SHA256SUMS in `offclocklabs/homebrew-window-tamer` (the tap release is the public cask download URL).
6. Verify `brew style`, `brew info --cask window-tamer`, `brew fetch --cask window-tamer`, and `brew install --cask --dry-run window-tamer` using the tap's current version.
7. Published builds are arm64-only and ad-hoc signed/not notarized; document right-click → **Open** on first launch and the Accessibility grant.
8. Keep release/tag commits authored by the repository's existing maintainer identity; do not rewrite shared history or force-push unless the maintainer explicitly requests it. Use Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`).

## Known pitfalls

- SwiftPM target/executable names must stay `WindowTamer` (no space), while the `.app` bundle is `Window Tamer.app`.
- Use `WINDOW_TAMER_CONFIG` (not the former variable name) when launching the binary directly.
- GitHub README HTML sanitization strips `<video>`; use the centered bare user-attachment URL approach.
- Release binaries built without stripping can leak absolute `/Users/...` paths; always build from a neutral path and strip.
- Use only **Window Tamer** naming in new code, docs, and user-facing text; do not reintroduce retired product names.

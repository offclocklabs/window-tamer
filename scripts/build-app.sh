#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

CONFIG="${1:-release}"
swift build -c "$CONFIG"

BIN=".build/$CONFIG/WindowTamer"
APP="dist/Window Tamer.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/WindowTamer"

# Release artifacts must not ship debug symbols or absolute build paths
# (they can include the builder's local user path).
if [ "$CONFIG" = "release" ]; then
  strip -S -x "$APP/Contents/MacOS/WindowTamer" >/dev/null 2>&1 || true
fi

# App icon (rendered from Resources/icon_1024.png into a .icns)
ICON_PNG="Resources/icon_1024.png"
if [ -f "$ICON_PNG" ]; then
  ICONSET_DIR="$(mktemp -d)/WindowTamer.iconset"
  mkdir -p "$ICONSET_DIR"
  for size in 16 32 128 256 512; do
    sips -z "$size" "$size" "$ICON_PNG" --out "$ICONSET_DIR/icon_${size}x${size}.png" >/dev/null 2>&1
    sips -z "$((size * 2))" "$((size * 2))" "$ICON_PNG" --out "$ICONSET_DIR/icon_${size}x${size}@2x.png" >/dev/null 2>&1
  done
  iconutil -c icns "$ICONSET_DIR" -o "$APP/Contents/Resources/WindowTamer.icns" >/dev/null 2>&1 || true
  rm -rf "$(dirname "$ICONSET_DIR")"
fi

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>WindowTamer</string>
    <key>CFBundleIconFile</key>
    <string>WindowTamer</string>
    <key>CFBundleIdentifier</key>
    <string>com.windowtamer.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Window Tamer</string>
    <key>CFBundleDisplayName</key>
    <string>Window Tamer</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.2.0</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.developer-tools</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

# Ad-hoc signature with a stable designated requirement (bundle identifier only).
# The default ad-hoc requirement pins the exact cdhash, which makes macOS TCC
# drop the Accessibility grant every time the binary is rebuilt. Keeping the
# requirement stable across rebuilds means the permission survives `make app`.
codesign --force --deep --sign - \
  --requirements '=designated => identifier "com.windowtamer.app"' \
  "$APP" >/dev/null 2>&1 || true

echo "Built $APP"

#!/bin/zsh
# Builds Cropwell.app (universal, signed) into build/Cropwell.app.
# Usage: ./scripts/build.sh [version] [--install]   (--install copies to /Applications and launches)
# A fixed signing identity keeps macOS permissions (Screen Recording, Protection Override) across rebuilds.
# Contributors without a Developer ID: set CROPWELL_IDENTITY="-" for ad-hoc signing.
set -euo pipefail
cd "${0:A:h}/.."

VERSION="${1:-1.0.0}"
NAME="Cropwell"
BUNDLE_ID="com.luminaxdigital.cropwell"
IDENTITY="${CROPWELL_IDENTITY:-Developer ID Application: FABIAN FARAZ FARID (96J652ZM6T)}"
APP="build/$NAME.app"

# Official builds include the closed Cropwell Pro add-on, linked in from ../cropwell-pro (see README).
if [[ "${CROPWELL_OFFICIAL:-0}" == "1" && ! -d Sources/Cropwell/Pro ]]; then
  echo "Official build needs Sources/Cropwell/Pro -> ../cropwell-pro/Sources/Pro" >&2; exit 1
fi
[[ -d Sources/Cropwell/Pro ]] && echo "Building with Cropwell Pro" || echo "Building the free open-source edition"

[[ -f Support/AppIcon.icns ]] || swift Support/make-icon.swift Support/AppIcon.icns Support/AppIcon-1024.png
swift build -c release --arch arm64 --arch x86_64
BIN="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)/$NAME"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/$NAME"
cp Support/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
  <key>CFBundleExecutable</key><string>$NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>CFBundleVersion</key><string>$(date +%Y%m%d%H%M)</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>CFBundleDocumentTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeName</key><string>Image</string>
      <key>CFBundleTypeRole</key><string>Editor</string>
      <key>LSHandlerRank</key><string>Alternate</string>
      <key>LSItemContentTypes</key><array><string>public.image</string></array>
    </dict>
  </array>
  <key>LSApplicationCategoryType</key><string>public.app-category.productivity</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleLocalizations</key><array><string>en</string><string>de</string></array>
  <key>NSScreenCaptureUsageDescription</key><string>Cropwell takes the screenshots and recordings you ask for.</string>
  <key>NSCameraUsageDescription</key><string>Shows your camera as a bubble in screen recordings, only when you turn it on.</string>
  <key>NSSpeechRecognitionUsageDescription</key><string>Turns speech in your recordings into captions on this Mac, only when you ask.</string>
  <key>NSMicrophoneUsageDescription</key><string>Records your voice with screen recordings, only when you turn it on.</string>
  <key>NSHumanReadableCopyright</key><string>© 2026 LuminaX Digital. MIT License.</string>
</dict>
</plist>
PLIST
if [[ "$IDENTITY" == "-" ]]; then
  codesign --force --sign - "$APP"
else
  codesign --force --options runtime --timestamp --entitlements Support/Cropwell.entitlements --sign "$IDENTITY" "$APP"
fi
codesign --verify --strict --verbose=2 "$APP"
echo "Built: $APP ($VERSION)"

if [[ "${2:-}" == "--install" ]]; then
  pkill -x "$NAME" 2>/dev/null || true
  rm -rf "/Applications/$NAME.app"
  cp -R "$APP" "/Applications/"
  open "/Applications/$NAME.app"
  echo "Installed and launched: /Applications/$NAME.app"
fi

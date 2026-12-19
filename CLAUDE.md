# Cropwell

Free, open-source (MIT) macOS screenshot tool by LuminaX Digital, feature-equivalent to Shottr but our own name,
code and design (never copy Shottr's name, icon or assets). Swift Package, AppKit + a little SwiftUI, macOS 14+.
English first, German second via `L(en, de)` in `Prefs.swift`. Menu-bar app (LSUIElement), becomes `.regular` while
an editor/settings window is open (`AppActivation`).

## Layout
- `Sources/CropwellCore`: pure, unit-tested (`swift test`): `PixelBuffer`, `Stitcher`, `Ruler`, `RGB`/`ColorFormat`, `PermissionNaming`.
- `Sources/Cropwell`: app. Flow: `AppDelegate.run(action)` → `ScreenCapturer.captureAll()` (frozen displays) →
  `SelectionSession` overlay → `handleSelection` → `finish()` (sound, history, auto copy/save, preview/editor).
- `Editor/`: `CanvasView` (annotations in image points, y down; undo = snapshots), `Annotation` (+ `Backdrop`), `EditorWindow`.
- `SelfTest.swift`: `open -W --env CROPWELL_SELFTEST=<dir> /Applications/Cropwell.app` writes PNGs + log.txt and quits.
  Use it to verify drawing when computer use is not available.

## Key facts
- Capture = ScreenCaptureKit `SCScreenshotManager` (excludes Cropwell's own app). Window capture = `desktopIndependentWindow` with shadow.
- Hotkeys = Carbon `RegisterEventHotKey` (no permission). Defaults ⇧⌘1/2/6/7/8/9/0; ⇧⌘3–5 stay with macOS.
- Permissions: Screen Recording required. Control ("System & App Protection Override" on 27.3) only for Auto-Scroll
  (posts `CGEvent` scroll events system-wide → needs "Override System Protections", not per-app). Pane names per
  version in `PermissionNaming` (27.3 strings taken from the system's SecurityPrivacyExtension Localizable.loctable).
- Prefs: defaults are registered in `Prefs.ud` *before* property initializers read them (bug fixed 2026-12-19).
- Build: `./scripts/build.sh <version> [--install]`, Developer ID FABIAN FARAZ FARID (96J652ZM6T), bundle id
  `com.luminaxdigital.cropwell`. `CROPWELL_IDENTITY=-` for ad-hoc. Not notarized yet.

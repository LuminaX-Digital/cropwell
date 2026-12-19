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
  `com.luminaxdigital.cropwell`. `CROPWELL_IDENTITY=-` for ad-hoc. Releases notarized via `./scripts/release.sh`.

## Website (`website/`)
- Static landing page, no JavaScript, system fonts only (no Google Fonts), no cookies or trackers.
  English at `/`, German at `/de/`, Impressum + Datenschutz (LuminaX Digital, data as in zeugniswerk/knurl-site).
- Edit copy in `website/build.mjs`, then `node website/build.mjs` → `website/public/`. CSS in `website/public/style.css`.
- Download button points to the versioned DMG on GitHub Releases: bump `VERSION` in build.mjs after each release.
- Product pictures come from the app itself, rendered at 2x from a made-up sample page (never from a real screen):
  `open -W --env CROPWELL_MARKETING=<dir> /Applications/Cropwell.app` (see `Sources/Cropwell/Marketing.swift`),
  then compress into `website/public/img/` (sips, JPEG 82).
- Live at https://cropwell.luminaxdigital.com: Coolify app `cropwell-site` (UUID in `website/.coolify-app`, project
  "LuminaX Websites", GitHub app source, Dockerfile in `website/`, watch path `website/**`), so a push to `main` that
  touches `website/` redeploys. Cloudflare A `cropwell` → 169.58.117.132, proxy on.
- Rebuild `website/public` (node website/build.mjs) and commit it: the Dockerfile only copies, it does not build.

## Open core: Cropwell Pro (private)
- Closed add-on in the private sibling folder `~/Documents/Builds/cropwell-pro` (`Sources/Pro/*.swift`, plus the
  share-link server in `share-server/`). Read its CLAUDE.md before touching Pro.
- Linked in as `Sources/Cropwell/Pro` → `../../../cropwell-pro/Sources/Pro` (symlink, gitignored). It compiles into
  the same module; the public code finds it only via `NSClassFromString("Cropwell.ProAddOn")` (`AddOns.swift`) and
  never names Pro types. Without the link the free edition builds unchanged (checked 2026-12-19).
- New Pro hook = add a no-op method to `CropwellAddOn` in `AddOns.swift`, call it from the public code, override in Pro.
- Official builds: `CROPWELL_OFFICIAL=1 ./scripts/build.sh <version>` (fails if the Pro link is missing).
  Entitlements `Support/Cropwell.entitlements` (camera + microphone, hardened runtime).
- Never commit Pro sources, keys or the share server into this public repo.
- Releases: `CROPWELL_OFFICIAL=1 ./scripts/release.sh <version> --github` (so the DMG contains Pro), notes in `docs/releases/`.
- Website: landing pages (home + Pro, SaaS style) in `website/saas.mjs`, Pro copy/legal pages in `website/pro.mjs` (price, checkout link, Lizenz, Widerruf). Bump `VERSION` in build.mjs.

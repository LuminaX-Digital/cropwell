# Cropwell – memory

## 2026-12-19 – v1.0.0 built
- Created from the founder's request "Shottr clone with all features, open source under LuminaX Digital, macOS 27.3 permissions".
  Name "Cropwell" chosen (no known app with that name; "Lumicap" rejected as too close to Lumshot/Lumescape).
- All features implemented: area/window/full/scrolling capture, OCR + QR, color picker, ruler, pin, timer, repeat area,
  floating preview with drag-out, editor (15 tools, undo, zoom, backdrop), history, settings with shortcut recorder,
  open at login, setup window with macOS 27.3 permission guidance.
- Verified on macOS 27.3 (26C62) via self-test: display + window capture, window list, OCR, overlay loupe/ruler,
  editor render, backdrop, preview, permissions + settings windows. `swift test` green (6 tests).
- NOT yet verified by hand (computer use was held by another session): live mouse interaction in the overlay
  (cursor hide, key focus across screens), scrolling capture end-to-end incl. Auto-Scroll, shortcut recorder, drag-out.

## 2026-12-19 – public repo
- Public repo https://github.com/LuminaX-Digital/cropwell created on the founder's OK; local checkout
  `~/Documents/Builds/cropwell` (moved out of the misc repo, like PSParty).

## 2026-12-19 – v1.0.0 released
- Notarized (profile `unstuck-notary`) and published: https://github.com/LuminaX-Digital/cropwell/releases/tag/v1.0.0
  via `./scripts/release.sh 1.0.0 --github`.

## 2026-12-19 – v1.1.0 released (notarized, https://github.com/LuminaX-Digital/cropwell/releases/tag/v1.1.0)
- Settings redesigned: NavigationSplitView sidebar with coloured icon tiles, panes General / Capture /
  Files & Clipboard / Text & Colors / Screen Recording / Shortcuts / Permissions / About, card rows.
- New: screen recording (`Recorder.swift`, SCStream → AVAssetWriter H.264, audio optional, click rings, GIF export),
  auto-redact (`Editor/Redactor.swift`, OCR + regex → pixelate), magnifier + measure tools, backdrop aspect ratios
  (canvas now uses `imageOrigin` instead of a uniform pad), Open With (CFBundleDocumentTypes) + drop on menu bar icon,
  hide desktop icons (Finder windows with layer < 0 excluded), cursor in full-screen captures, OCR line-break option.
- `CaptureAction.record` was appended last so stored hotkey ids stay valid. Default ⌥⇧⌘R.
- Self-test covers all of it (recording 2 s → 400x300 MP4 → GIF; redaction finds 5/5 secrets on a test page).
- Editor toolbar is now two rows (tools + actions / colours + size), window min width 940.

## 2026-12-19 – landing page live: https://cropwell.luminaxdigital.com
- `website/`: minimalist static page EN/DE + Impressum/Datenschutz, pictures rendered by `Marketing.swift`.
  Checked in the browser at 1280 px (dark) and 375 px (light), no sideways scroll, all images load.
- Deployed on the founder's OK: Coolify app `cropwell-site` (4w9fe8b4giv1ndcpqvqlphwd), Cloudflare A record (proxied).
- Card on apps.luminaxdigital.com live since 2026-12-19 (luminax-apps-site commit 1ba28e9, `TOOLS` in `src/data/site.ts`, mark `public/marks/cropwell.svg`).

## 2026-12-19 – Cropwell Pro built (not released, not committed)
- Founder asked for all 8 Pro features; cloud files must be heavily compressed and deleted after max. 3 days.
- Public side (uncommitted): `AddOns.swift` hook layer, hooks in AppDelegate/Output/Canvas/Editor/QuickPreview/
  Recorder (clicks list, microphone, add-on windows in the video)/Settings (`SettingsPane.addOn`)/SelfTest/Marketing,
  camera+mic usage strings and entitlements in build.sh, README "Free and Pro".
- Pro side lives in `~/Documents/Builds/cropwell-pro` (see its MEMORY.md). Self-test with Pro passes (mockups,
  redaction 3 hits on the sample, guide PDF/HTML/MD, share upload+delete against the local server, OCR, zoom video).

## Open
- Pro launch needs the founder's OK: private repo `LuminaX-Digital/cropwell-pro`, Dodo product + price, share server
  deploy (Coolify + DNS `cropwell-share`), backups exclude for `/data`, website `/pro/` + Datenschutz/AGB/Widerruf, release 1.2.0.
- Hand-test live: overlay mouse/keys, scrolling capture + Auto-Scroll, shortcut recorder, drag-out, recording HUD
  and click rings, drop on menu bar icon, Open With.
- Ideas: Homebrew cask. (Mic/webcam, translate and cloud links are now Pro.)

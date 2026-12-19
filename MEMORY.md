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

## Open
- Hand-test the items above; then notarize (notary profile like Knurl's) and publish a GitHub release.
- Public repo `LuminaX-Digital/cropwell` not created yet (founder decides); About tab already links to it.
- Possible extras: screen recording/GIF, cloud upload (deliberately left out: local-only), Homebrew cask.

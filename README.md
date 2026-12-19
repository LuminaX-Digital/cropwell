# Cropwell

**Free, open-source screenshot tool for macOS.** Capture, measure, annotate, pin, recognize text, stitch scrolling pages.
Native Swift/AppKit, runs entirely on your Mac: no account, no upload, no tracking. Made by **LuminaX Digital**, MIT license.

**Website & download:** https://cropwell.luminaxdigital.com

> 🇩🇪 Deutsch weiter unten.

## Features

| | |
|---|---|
| **Area capture** ⇧⌘2 | Frozen screen, crosshair, pixel loupe with color + coordinates, live size. Shift = square, Option = from center, Space while dragging = move the selection, arrows nudge the cursor, ↩ = whole screen. |
| **Window capture** ⇧⌘6 (or click a window in area mode) | Captures the window on its own with transparent corners and shadow, even if it is partly covered. |
| **Full screen** ⇧⌘1 | The display under the mouse. |
| **Scrolling capture** ⇧⌘7 | Pick an area, scroll (or press *Auto-Scroll*), press *Done*. Frames are stitched; sticky headers/footers are kept once. |
| **Text recognition (OCR)** ⇧⌘8 | Select an area, the text is copied. QR codes are decoded too. On-device Vision. |
| **Color picker** ⇧⌘9 | Click to copy HEX / RGB / HSL. `C` copies the color in any mode. |
| **Ruler** ⇧⌘0 | Hover to see the size of the area under the cursor up to the next edge; drag to measure a box; click to copy. |
| **Screen recording** ⌥⇧⌘R | Record an area or the whole screen to MP4 (24/30/60 fps), optional system audio, click rings. Press the shortcut again or *Stop*. One click turns it into a looping GIF. |
| **Capture and pin**, **repeat last area**, **timer (3/5/10 s)** | From the menu bar or your own shortcut. |
| **Floating preview** | Bottom-right after each capture: click to edit, drag into any app, or copy / save / pin / OCR. |
| **Editor** | Arrow, line, measure (px), rectangle, filled box, ellipse, pen, highlighter, text, step counter, blur, pixelate, spotlight, magnifier callout, erase-with-surrounding-color, crop; move, recolor, delete marks; undo/redo; zoom. Single-key tools (A, R, T, B, …). |
| **Hide sensitive data** | One click finds e-mail addresses, phone numbers, IBANs, card numbers, IP addresses and API keys with on-device OCR and pixelates them (one undo step). |
| **Background (“beautify”)** | Gradient backdrop, padding, rounded corners, shadow, and fixed sizes (16:9, 4:3, 1:1, 4:5, 1.91:1) for social posts. |
| **Open images** | Drop an image on the menu bar icon, use *Open With → Cropwell* in Finder, or paste from the clipboard. |
| **Pin** | Screenshot floats above all windows: scroll/pinch to resize, opacity, click-through, ⌘C, double-click to close. |
| **History** | Last 50 captures, reopen from the menu bar. |
| **Settings** | Sidebar like System Settings: after-capture action, auto copy/save, folder, PNG/JPG, Retina 144 dpi, hide desktop icons, mouse pointer in full-screen shots, OCR line breaks, color format, recording options, all shortcuts re-assignable, open at login. |

English first, German when your Mac's language is German.

## Permissions (macOS 14 – 27.3)

| Permission | Needed for | Where |
|---|---|---|
| **Screen & System Audio Recording** | every capture | System Settings → Privacy & Security |
| **System & App Protection Override** (macOS 27.3; “Device Control and Data Access” on 27.0–27.2, “Accessibility” before) | only *Auto-Scroll* in scrolling capture | System Settings → Privacy & Security |

On macOS 27.3 the second pane asks whether an app may control only chosen apps or *Override System Protections*.
Cropwell scrolls whatever app is under the capture area, so choose **Override System Protections**. If you already
limited it to chosen apps: click ⓘ next to Cropwell and turn on **Control Your Entire Mac and All Apps**.
Cropwell shows these steps in its setup window with the names your Mac uses. Global shortcuts use Carbon hot keys
and need no permission at all.

## Build

Requires Xcode 16+ / Swift 6, macOS 14+.

```bash
swift test                                         # core: stitching, ruler, colors, permission names
CROPWELL_IDENTITY=- ./scripts/build.sh 1.0.0 --install   # ad-hoc signed build into /Applications
```

Use a stable signing identity (`CROPWELL_IDENTITY="Developer ID Application: …"`) so macOS keeps the permissions
across rebuilds. Self-test (renders overlay, editor, windows to PNGs and quits):

```bash
open -W --env CROPWELL_SELFTEST=/tmp/cropwell-selftest /Applications/Cropwell.app
```

## Free and Pro

Everything in this repository is free and MIT-licensed, and it builds into a complete app on its own.
The official download from cropwell.luminaxdigital.com also contains **Cropwell Pro**, a closed add-on
(share links, video editing, step-by-step guides, mockups, library, more redaction, translation, send-to).
It is not part of this repository. The app finds it at runtime through the hooks in
`Sources/Cropwell/AddOns.swift`; without it those hooks do nothing.

## Layout

- `Sources/CropwellCore` – pure logic, unit-tested: `PixelBuffer`, `Stitcher` (scroll stitching), `Ruler`, color formats, `PermissionNaming`.
- `Sources/Cropwell` – the app: `ScreenCapturer` (ScreenCaptureKit), `SelectionOverlay`, `Editor/`, `QuickPreview`, `PinWindow`, `ScrollCapture`, `OCR`, `Permissions`, `HotKeys`, `SettingsWindow`.

## Deutsch

Cropwell ist ein kostenloses Open-Source-Screenshot-Tool für macOS von LuminaX Digital (MIT-Lizenz): Bereich, Fenster,
ganzer Bildschirm, scrollende Aufnahme, Texterkennung, Farbpipette, Lineal, Editor mit allen Markierungswerkzeugen,
Hintergrund-Verschönerung mit festen Formaten, Bildschirmvideo (MP4/GIF), automatisches Verbergen sensibler Daten,
Lupe und Messwerkzeug, Anheften und Verlauf. Alles bleibt auf dem Mac.
Berechtigungen: **Aufnahme von Bildschirm & Systemaudio** (immer nötig) und, nur für Auto-Scroll,
**Umgehen von Schutzfunktionen für System und Apps** → „Schutzfunktionen des Systems umgehen“ wählen
(oder bei ⓘ „Den gesamten Mac und alle Apps steuern“ einschalten).

## License

MIT © 2026 LuminaX Digital (Fabian Faraz Farid). See [LICENSE](LICENSE).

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

## 2026-12-19 – Cropwell Pro launched (founder: "mach alles", price 24 € approved)
- Public hooks committed (ec9aa41). Pro code in private repo LuminaX-Digital/cropwell-pro (see its MEMORY.md).
- Dodo: live product `pdt_0NuRVicbwIKYxyaqORaoe` (entitlement `ent_0NuRViOhyMuZnPuDwAH7b`, 2 activations, €24 incl. tax),
  test product `pdt_0NuRVglHQoxBw3KsL8kz0`. Checkout link in `website/pro.mjs`, redirect to /pro/thanks/.
  Owner key (5 activations, customer hello@luminaxdigital.com) in `~/.config/luminax/cropwell-pro-owner-key`.
- Share server live: https://cropwell-share.luminaxdigital.com (Coolify `cropwell-share` tj5m21crb6wsdzruuylc9wam,
  named volume → not in restic, which only backs up /opt, /data/coolify, /etc, /root …). Live upload/delete test passed.
- Website: /pro/, /de/pro/, /pro/thanks/, /lizenz/, /widerrufsbelehrung/, /widerruf/ (posts to
  apps.luminaxdigital.com/api/widerruf, product key `cropwell`, luminax-apps-site 335404a), new Datenschutz, footer links,
  CSP form-action allows apps.luminaxdigital.com.
- Release 1.2.0 (official build with Pro, notarized) on GitHub.

## 2026-12-19 – SaaS-style website + welcome tour (1.3.0)
- Founder rule: every app landing page looks like a modern SaaS page (icons, animations, live demo effects).
  Home + Pro pages now come from `website/saas.mjs` (+ `public/saas.css`, `public/app.js` for scroll reveals; CSP
  script-src 'self'). The hero demo is pure CSS (10 s loop on the synthetic "Shipyard" app); reduced motion shows end state.
- `Sources/Cropwell/Onboarding.swift`: first-run tour (welcome → screen access → first screenshot → confetti + tips).
  Skipped for users with history (updates). Menu bar: "Welcome Tour…". Test flags: `--tour`, `--tour-confetti`.
- Cropwell Pro card on apps.luminaxdigital.com (luminax-apps-site 7020b02).

## Open
- Hand-test Pro: guide recording with real clicks, camera bubble, microphone, Translation language download, iCloud library,
  a real Dodo checkout (live) end to end.
- Hand-test live: overlay mouse/keys, scrolling capture + Auto-Scroll, shortcut recorder, drag-out, recording HUD
  and click rings, drop on menu bar icon, Open With.
- Ideas: Homebrew cask. (Mic/webcam, translate and cloud links are now Pro.)

## 2026-12-19 – SEO pass
- `website/guides.mjs`: 4 how-to guides × EN/DE (`/guides/…`, `/de/anleitungen/…`) with HowTo/FAQPage/BreadcrumbList JSON-LD; hub pages; footer link.
- `head()` in build.mjs now takes `image`, `type`, `ld`; OG locale/site_name/image size, Twitter tags, robots meta. Home: SoftwareApplication (free + Pro offers) + FAQPage + WebSite; Pro: SoftwareApplication + FAQPage + BreadcrumbList.
- Sitemap has xhtml hreflang alternates for every page pair. Submitted to GSC (sc-domain:luminaxdigital.com) and 14 URLs to Bing.
- Facts in guides were checked against the source (shortcuts, Redactor patterns, Auto-Scroll, system audio). Keep them in sync when the app changes.

## 2026-12-19/20 – Release 1.4.0
- 1.4.0 notarized and published (GitHub release v1.4.0): 7 new Pro tools (Instant Replay ⌥⇧⌘B, captions, bug reports,
  text as table/code, before/after compare, clean captures, batch processing). Pro code lives in cropwell-pro (commit 4b951d3).
- Public changes: AddOn hooks `hiddenWindows(in:)` / `hiddenApps(in:)`, HotKeyCenter only handles signature 'CRPW'
  (Pro uses 'CRPP'), Info.plist has NSSpeechRecognitionUsageDescription.
- Website lists 15 Pro tools (saas.mjs icons replay/cc/bug/table/compare/clean/stack), VERSION 1.4.0, live.
- Coolify auto-deploy on push did not fire this time; deploy via POST /api/v1/deploy?uuid=4w9fe8b4giv1ndcpqvqlphwd (token from the Mac via stdin).
- 1.4.1 (2026-12-20): shortcut labels built from key code via UCKeyTranslate (no more $/§ for ⇧3/⇧4), ⌃⌥⇧⌘ shown as ✦ (Hyper), fixed-width recorder buttons. Released + website live.
- 1.4.2 (2026-12-20): welcome tour calm (scoped phaseAnimator/TimelineView, crossfade steps, no repeatForever withAnimation). Released + website live.

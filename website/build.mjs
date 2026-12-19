// Builds the Cropwell website into public/: English at /, German at /de/, plus Impressum and Datenschutz.
// Static HTML, no JavaScript, no external fonts or trackers. Run: node website/build.mjs
import { mkdirSync, writeFileSync } from "node:fs"
import { dirname, join } from "node:path"
import { fileURLToPath } from "node:url"

const VERSION = "1.2.0"
const HOST = "cropwell.luminaxdigital.com"
const URL_ = `https://${HOST}`
const REPO = "https://github.com/LuminaX-Digital/cropwell"
const DMG = `${REPO}/releases/download/v${VERSION}/Cropwell-${VERSION}.dmg`
const UPDATED = "2026-12-19"
const OWNER = {
  name: "Fabian Faraz Farid",
  trade: "LuminaX Digital",
  street: "Richard-Wagner-Straße 137",
  city: "41065 Mönchengladbach",
  email: "hello@luminaxdigital.com",
  phone: "+49 1522 2485035",
  phoneHref: "+4915222485035",
}

const OUT = join(dirname(fileURLToPath(import.meta.url)), "public")
const write = (path, html) => {
  const file = join(OUT, path, "index.html")
  mkdirSync(dirname(file), { recursive: true })
  writeFileSync(file, html)
}
const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")

const apple = `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16.37 12.6c-.02-2.3 1.88-3.4 1.97-3.46-1.07-1.57-2.74-1.78-3.34-1.8-1.42-.15-2.77.83-3.49.83-.72 0-1.83-.81-3.01-.79-1.55.02-2.98.9-3.78 2.29-1.61 2.8-.41 6.94 1.16 9.21.77 1.11 1.68 2.36 2.88 2.31 1.16-.05 1.6-.75 3-.75s1.79.75 3.01.72c1.25-.02 2.04-1.13 2.8-2.25.88-1.29 1.25-2.54 1.27-2.6-.03-.01-2.44-.94-2.47-3.71zM14.08 5.84c.64-.78 1.07-1.86.95-2.94-.92.04-2.03.61-2.69 1.38-.59.68-1.11 1.78-.97 2.83 1.03.08 2.07-.52 2.71-1.27z"/></svg>`
const gh = `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 .5a11.5 11.5 0 0 0-3.64 22.41c.58.1.79-.25.79-.56v-2c-3.2.7-3.87-1.37-3.87-1.37-.53-1.33-1.29-1.69-1.29-1.69-1.05-.72.08-.7.08-.7 1.16.08 1.77 1.19 1.77 1.19 1.03 1.77 2.71 1.26 3.37.96.1-.75.4-1.26.73-1.55-2.55-.29-5.24-1.28-5.24-5.69 0-1.26.45-2.29 1.19-3.09-.12-.29-.52-1.46.11-3.05 0 0 .97-.31 3.17 1.18a11 11 0 0 1 5.77 0c2.2-1.49 3.17-1.18 3.17-1.18.63 1.59.23 2.76.11 3.05.74.8 1.19 1.83 1.19 3.09 0 4.42-2.7 5.39-5.26 5.68.41.36.78 1.06.78 2.14v3.17c0 .31.21.67.8.56A11.5 11.5 0 0 0 12 .5z"/></svg>`

// ---------- Copy ----------
import { PRO, PRO_T, proPage, legalTexts } from "./pro.mjs"

const T = {
  en: {
    lang: "en", path: "/", other: "/de/", otherLabel: "Deutsch",
    title: "Cropwell – free screenshot tool for Mac",
    desc: "Cropwell is a free, open-source screenshot app for macOS: area, window, scrolling and full-screen capture, text recognition, markup, blur, screen recording with GIF export. No account, nothing leaves your Mac.",
    nav: ["Features", "Recording", "Privacy", "Open source"],
    h1: "Screenshots for Mac, with everything built in.",
    lead: "Capture any part of the screen, mark it up, hide what's private and share it in seconds. Free, open source, and nothing leaves your Mac.",
    dl: "Download for Mac", src: "View on GitHub",
    req: `Version ${VERSION} · macOS 14 or later · Apple silicon and Intel · 4 MB`,
    alt: "Cropwell editor: a sample release dashboard with arrow, box, numbered steps, highlighter, blur and magnifier on a blue-green background",
    capH: "Every way to capture",
    capP: "Each mode has its own global shortcut, and you can change all of them. Press the menu bar icon for the rest.",
    modes: [
      ["Area", "⇧⌘2", "The screen freezes, a pixel loupe shows colour and position. Shift for a square, Option to grow from the centre, Space to move the selection."],
      ["Window", "⇧⌘6", "Click a window to capture just that window, with rounded corners and shadow, even if something covers it."],
      ["Full screen", "⇧⌘1", "The display your mouse is on."],
      ["Scrolling", "⇧⌘7", "Pick an area and scroll, or let Auto-Scroll do it. Cropwell stitches one long image and keeps sticky headers once."],
      ["Text (OCR)", "⇧⌘8", "Select anything and the text is on your clipboard. QR codes are read too."],
      ["Colour picker", "⇧⌘9", "Click a pixel to copy it as HEX, RGB or HSL."],
      ["Ruler", "⇧⌘0", "Hover to see the size of what's under the cursor; drag to measure a box."],
      ["Screen recording", "⌥⇧⌘R", "Record an area or the whole screen as MP4, then turn it into a GIF."],
      ["Pin, timer, repeat", "", "Float a capture above all windows, wait 3, 5 or 10 seconds, or grab the last area again."],
    ],
    edH: "An editor that stays out of the way",
    edP: "After each capture a small preview waits in the corner. Drag it into any app, or click it to annotate.",
    edList: [
      "Arrows, boxes, text, numbered steps and a highlighter, each one key away",
      "Blur, pixelate or spotlight what matters",
      "Magnifier callout and a ruler that shows pixels",
      "Undo, zoom, crop, and drag the result straight into Slack or Mail",
    ],
    edAlt: "The same sample dashboard with markup and no background",
    tools: ["Arrow", "Line", "Measure", "Box", "Ellipse", "Pen", "Highlighter", "Text", "Steps", "Blur", "Pixelate", "Spotlight", "Magnifier", "Eraser", "Crop"],
    bgH: "Ready for posts and slides",
    bgP: "Put any capture on a gradient with padding, rounded corners and a shadow. Pick a fixed size and Cropwell centres it.",
    sizes: ["Auto", "16:9", "4:3", "1:1", "4:5", "1.91:1"],
    bgAlt: "The same capture on an orange gradient in a square 1:1 format",
    rdH: "Hide private data in one click",
    rdP: "Cropwell reads the text in your capture on your Mac and pixelates e-mail addresses, phone numbers, IBANs, card numbers, IP addresses and API keys. One undo brings it back.",
    before: "Before", after: "After",
    rdAlt1: "A sample order with an e-mail address, phone number, IBAN and API key in plain text",
    rdAlt2: "The same sample with those four lines pixelated; order number and total stay readable",
    recH: "Screen recording, with GIFs",
    recP: "Show how something works instead of describing it. Pick an area or the whole screen and Cropwell records it as MP4.",
    recList: [
      "24, 30 or 60 frames per second",
      "Optional system audio",
      "A ring where you click, so viewers can follow",
      "One click turns the video into a looping GIF",
    ],
    recAlt: "Cropwell settings, Screen Recording section with frame rate, system audio and click highlighting",
    setH: "Settings that read like System Settings",
    setP: "Choose what happens after a capture, where files go, PNG or JPG, Retina sizing, hidden desktop icons, and every shortcut.",
    setAlt: "Cropwell settings, Shortcuts section listing all capture shortcuts",
    prH: "Private by design",
    prP: "No account, no analytics. The free app has no server to talk to: your captures stay in the folder you choose. Pro share links upload only the file you share.",
    perms: [
      ["Required", "", "Screen & System Audio Recording", "macOS asks once. Cropwell needs it to see the screen at all. On macOS 27.3 it's under Privacy & Security."],
      ["Optional", "opt", "System & App Protection Override", "Only for Auto-Scroll in scrolling captures. When macOS asks, choose “Override System Protections”. Before macOS 27 this was called Accessibility."],
    ],
    permNote: "The setup window shows which switch is on and links straight to the right pane.",
    osH: "Open source, MIT licence",
    osP: "Read every line, build it yourself, or send a fix. Releases are signed with a Developer ID and notarized by Apple.",
    facts: [["Free", "No trial, no subscription"], ["MIT", "Use it, change it, share it"], ["0 bytes", "sent anywhere by the free app"], ["macOS 14+", "Including macOS 27.3"]],
    build: "Build it yourself",
    proH: "Cropwell Pro",
    proP: `Share links that delete themselves after 3 days, video editing with click zoom, step-by-step guides, mockups, a searchable library and more. €${PRO.PRICE} once for 2 Macs, 14 days free. Everything above stays free.`,
    proBtn: "See Cropwell Pro",
    ctaH: "Take a better screenshot.",
    ctaP: "Download Cropwell, open it, and press ⇧⌘2.",
    all: "All releases",
    foot: "Made in Mönchengladbach, Germany.",
    imprint: "Imprint", privacy: "Privacy", license: "License terms", withdrawInfo: "Right of withdrawal", withdraw: "Cancel contract (Vertrag widerrufen)",
  },
  de: {
    lang: "de", path: "/de/", other: "/", otherLabel: "English",
    title: "Cropwell – kostenloses Screenshot-Tool für den Mac",
    desc: "Cropwell ist ein kostenloses Open-Source-Screenshot-Tool für macOS: Bereich, Fenster, scrollende Aufnahme, Vollbild, Texterkennung, Markierungen, Verpixeln, Bildschirmvideo mit GIF-Export. Kein Konto, nichts verlässt deinen Mac.",
    nav: ["Funktionen", "Video", "Datenschutz", "Open Source"],
    h1: "Screenshots für den Mac, alles schon eingebaut.",
    lead: "Nimm jeden Teil des Bildschirms auf, markiere ihn, verberge Privates und teile ihn in Sekunden. Kostenlos, Open Source, und nichts verlässt deinen Mac.",
    dl: "Für Mac laden", src: "Auf GitHub ansehen",
    req: `Version ${VERSION} · ab macOS 14 · Apple Silicon und Intel · 4 MB`,
    alt: "Cropwell-Editor: ein Beispiel-Dashboard mit Pfeil, Rahmen, nummerierten Schritten, Textmarker, Unschärfe und Lupe auf blaugrünem Hintergrund",
    capH: "Jede Art von Aufnahme",
    capP: "Jeder Modus hat einen eigenen globalen Kurzbefehl, alle sind änderbar. Der Rest steckt im Menüleistensymbol.",
    modes: [
      ["Bereich", "⇧⌘2", "Der Bildschirm friert ein, eine Pixel-Lupe zeigt Farbe und Position. Shift für ein Quadrat, Option vom Mittelpunkt aus, Leertaste verschiebt die Auswahl."],
      ["Fenster", "⇧⌘6", "Klick auf ein Fenster nimmt nur dieses auf, mit runden Ecken und Schatten, auch wenn etwas davor liegt."],
      ["Ganzer Bildschirm", "⇧⌘1", "Der Bildschirm, auf dem die Maus ist."],
      ["Scrollend", "⇧⌘7", "Bereich wählen und scrollen, oder Auto-Scroll scrollt selbst. Cropwell setzt ein langes Bild zusammen und behält feste Kopfzeilen nur einmal."],
      ["Text (OCR)", "⇧⌘8", "Etwas auswählen, und der Text liegt in der Zwischenablage. QR-Codes werden mitgelesen."],
      ["Farbpipette", "⇧⌘9", "Pixel anklicken und als HEX, RGB oder HSL kopieren."],
      ["Lineal", "⇧⌘0", "Zeigt die Größe dessen, was unter dem Mauszeiger liegt; Ziehen misst einen Rahmen."],
      ["Bildschirmvideo", "⌥⇧⌘R", "Bereich oder ganzen Bildschirm als MP4 aufnehmen, danach als GIF sichern."],
      ["Anheften, Timer, Wiederholen", "", "Aufnahme über allen Fenstern schweben lassen, 3, 5 oder 10 Sekunden warten oder den letzten Bereich erneut aufnehmen."],
    ],
    edH: "Ein Editor, der nicht im Weg steht",
    edP: "Nach jeder Aufnahme wartet unten rechts eine kleine Vorschau. Zieh sie in jede App oder klick sie an, um zu markieren.",
    edList: [
      "Pfeile, Rahmen, Text, nummerierte Schritte und Textmarker, jeweils mit einer Taste",
      "Unscharf machen, verpixeln oder per Spotlight hervorheben",
      "Lupe und ein Lineal, das Pixel anzeigt",
      "Rückgängig, Zoom, Zuschneiden, und das Ergebnis direkt in Slack oder Mail ziehen",
    ],
    edAlt: "Dasselbe Beispiel-Dashboard mit Markierungen, ohne Hintergrund",
    tools: ["Pfeil", "Linie", "Messen", "Rahmen", "Ellipse", "Stift", "Textmarker", "Text", "Schritte", "Unschärfe", "Verpixeln", "Spotlight", "Lupe", "Radierer", "Zuschneiden"],
    bgH: "Bereit für Posts und Folien",
    bgP: "Leg jede Aufnahme auf einen Verlauf mit Abstand, runden Ecken und Schatten. Wähl ein festes Format, Cropwell zentriert das Bild.",
    sizes: ["Auto", "16:9", "4:3", "1:1", "4:5", "1.91:1"],
    bgAlt: "Dieselbe Aufnahme auf orangem Verlauf im quadratischen Format 1:1",
    rdH: "Private Daten mit einem Klick verbergen",
    rdP: "Cropwell liest den Text deiner Aufnahme auf deinem Mac und verpixelt E-Mail-Adressen, Telefonnummern, IBANs, Kartennummern, IP-Adressen und API-Schlüssel. Ein Rückgängig holt alles zurück.",
    before: "Vorher", after: "Nachher",
    rdAlt1: "Eine Beispielbestellung mit E-Mail-Adresse, Telefonnummer, IBAN und API-Schlüssel im Klartext",
    rdAlt2: "Dasselbe Beispiel, die vier Zeilen verpixelt; Bestellnummer und Betrag bleiben lesbar",
    recH: "Bildschirmvideo, auch als GIF",
    recP: "Zeig, wie etwas funktioniert, statt es zu beschreiben. Bereich oder ganzen Bildschirm wählen, Cropwell nimmt als MP4 auf.",
    recList: [
      "24, 30 oder 60 Bilder pro Sekunde",
      "Systemton auf Wunsch",
      "Ein Ring, wo du klickst, damit man folgen kann",
      "Ein Klick macht aus dem Video ein GIF in Endlosschleife",
    ],
    recAlt: "Cropwell-Einstellungen, Bereich Bildschirmvideo mit Bildrate, Systemaudio und Klick-Hervorhebung",
    setH: "Einstellungen wie in den Systemeinstellungen",
    setP: "Was nach einer Aufnahme passiert, Speicherort, PNG oder JPG, Retina-Größe, ausgeblendete Schreibtischsymbole und jeder Kurzbefehl.",
    setAlt: "Cropwell-Einstellungen, Bereich Kurzbefehle mit allen Aufnahme-Kurzbefehlen",
    prH: "Privat von Grund auf",
    prP: "Kein Konto, keine Analyse. Die kostenlose App hat keinen Server, mit dem sie reden könnte: Deine Aufnahmen bleiben in dem Ordner, den du wählst. Pro-Teil-Links laden nur die Datei hoch, die du teilst.",
    perms: [
      ["Erforderlich", "", "Aufnahme von Bildschirm & Systemaudio", "macOS fragt einmal. Ohne diese Freigabe sieht Cropwell den Bildschirm nicht. Unter macOS 27.3 in Datenschutz & Sicherheit."],
      ["Optional", "opt", "Umgehen von Schutzfunktionen für System und Apps", "Nur für Auto-Scroll bei der scrollenden Aufnahme. Wenn macOS fragt, „Schutzfunktionen des Systems umgehen“ wählen. Vor macOS 27 hieß das Bedienungshilfen."],
    ],
    permNote: "Das Einrichtungsfenster zeigt, welcher Schalter an ist, und öffnet direkt den richtigen Bereich.",
    osH: "Open Source, MIT-Lizenz",
    osP: "Lies jede Zeile, bau es selbst oder schick eine Korrektur. Versionen sind mit Developer ID signiert und von Apple notarisiert.",
    facts: [["Kostenlos", "Keine Testphase, kein Abo"], ["MIT", "Nutzen, ändern, weitergeben"], ["0 Bytes", "sendet die kostenlose App irgendwohin"], ["macOS 14+", "Auch macOS 27.3"]],
    build: "Selbst bauen",
    proH: "Cropwell Pro",
    proP: `Teil-Links, die sich nach 3 Tagen selbst löschen, Videobearbeitung mit Klick-Zoom, Schritt-für-Schritt-Anleitungen, Mockups, eine durchsuchbare Bibliothek und mehr. ${PRO.PRICE} € einmalig für 2 Macs, 14 Tage kostenlos. Alles oben bleibt kostenlos.`,
    proBtn: "Cropwell Pro ansehen",
    ctaH: "Mach bessere Screenshots.",
    ctaP: "Cropwell laden, öffnen und ⇧⌘2 drücken.",
    all: "Alle Versionen",
    foot: "Gemacht in Mönchengladbach.",
    imprint: "Impressum", privacy: "Datenschutz", license: "Lizenzbedingungen", withdrawInfo: "Widerrufsbelehrung", withdraw: "Vertrag widerrufen",
  },
}

// ---------- Shell ----------
const head = (t, { title, desc, path, alternates = true, hreflang = null }) => `<!DOCTYPE html>
<html lang="${t.lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title)}</title>
<meta name="description" content="${esc(desc)}">
<link rel="canonical" href="${URL_}${path}">
${hreflang ? hreflang.map(([l, p]) => `<link rel="alternate" hreflang="${l}" href="${URL_}${p}">`).join("\n") + `\n<link rel="alternate" hreflang="x-default" href="${URL_}${hreflang[0][1]}">` : alternates ? `<link rel="alternate" hreflang="en" href="${URL_}/">
<link rel="alternate" hreflang="de" href="${URL_}/de/">
<link rel="alternate" hreflang="x-default" href="${URL_}/">` : `<meta name="robots" content="noindex">`}
<meta property="og:type" content="website">
<meta property="og:title" content="${esc(title)}">
<meta property="og:description" content="${esc(desc)}">
<meta property="og:url" content="${URL_}${path}">
<meta property="og:image" content="${URL_}/img/og.jpg">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#ffffff" media="(prefers-color-scheme: light)">
<meta name="theme-color" content="#0c0d11" media="(prefers-color-scheme: dark)">
<link rel="icon" type="image/png" href="/favicon.png">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
<link rel="stylesheet" href="/style.css">
</head>
<body>`

const nav = (t, home) => {
  const p = home ? "" : t.path
  return `<nav aria-label="Main"><div class="wrap">
<a class="brand" href="${t.path}"><img src="/img/icon.png" alt="" width="30" height="30">Cropwell</a>
<ul>
<li class="hide-s"><a href="${p}#features">${t.nav[0]}</a></li>
<li class="hide-s"><a href="${p}#recording">${t.nav[1]}</a></li>
<li class="hide-s"><a href="${p}#privacy">${t.nav[2]}</a></li>
<li class="hide-s"><a href="${p}#open-source">${t.nav[3]}</a></li>
<li><a href="${t.lang === "de" ? "/de/pro/" : "/pro/"}">Pro</a></li>
<li><a href="${t.other && !home ? t.other : home ? t.other : t.path === "/" ? "/de/" : "/"}" lang="${t.lang === "en" ? "de" : "en"}">${t.otherLabel}</a></li>
</ul></div></nav>`
}

const footer = (t) => `<footer><div class="wrap">
<span>© 2026 LuminaX Digital · MIT · ${t.foot}</span>
<nav aria-label="Footer"><a href="${t.lang === "de" ? "/de/pro/" : "/pro/"}">Pro</a><a href="${REPO}">GitHub</a><a href="${REPO}/releases">${t.all}</a><a href="/impressum/">${t.imprint}</a><a href="/datenschutz/">${t.privacy}</a><a href="/lizenz/">${t.license}</a><a href="/widerrufsbelehrung/">${t.withdrawInfo}</a><a class="withdraw" href="/widerruf/">${t.withdraw}</a></nav>
</div></footer>
</body>
</html>
`

const buttons = (t) => `<div class="btns">
<a class="btn primary" href="${DMG}">${apple}${t.dl}</a>
<a class="btn" href="${REPO}">${gh}${t.src}</a>
</div>`

// ---------- Landing page ----------
const page = (t) => `${head(t, { title: t.title, desc: t.desc, path: t.path })}
${nav(t, true)}
<main>
<header class="hero"><div class="wrap">
<img class="icon" src="/img/icon.png" alt="Cropwell app icon" width="96" height="96">
<h1>${t.h1}</h1>
<p class="lead">${t.lead}</p>
${buttons(t)}
<p class="small">${t.req}</p>
<img class="shot" src="/img/hero.jpg" width="2688" height="1808" alt="${esc(t.alt)}" fetchpriority="high">
</div></header>

<section class="band" id="features"><div class="wrap">
<div class="head"><h2>${t.capH}</h2><p class="lead">${t.capP}</p></div>
<div class="modes">
${t.modes.map(([n, k, d]) => `<div class="mode"><h3>${n}</h3>${k ? `<kbd>${k}</kbd>` : "<span></span>"}<p>${d}</p></div>`).join("\n")}
</div>
</div></section>

<section class="band soft"><div class="wrap split">
<div class="text">
<h2>${t.edH}</h2>
<p class="lead">${t.edP}</p>
<ul class="ticks">${t.edList.map((l) => `<li>${l}</li>`).join("")}</ul>
<div class="chips">${t.tools.map((x) => `<span>${x}</span>`).join("")}</div>
</div>
<img class="frame" src="/img/annotated.jpg" width="2400" height="1520" alt="${esc(t.edAlt)}" loading="lazy">
</div></section>

<section class="band"><div class="wrap split flip">
<div class="text">
<h2>${t.rdH}</h2>
<p class="lead">${t.rdP}</p>
</div>
<div class="ba">
<figure><img src="/img/redact-before.png" width="1520" height="600" alt="${esc(t.rdAlt1)}" loading="lazy"><figcaption>${t.before}</figcaption></figure>
<figure><img src="/img/redact-after.png" width="1520" height="600" alt="${esc(t.rdAlt2)}" loading="lazy"><figcaption>${t.after}</figcaption></figure>
</div>
</div></section>

<section class="band soft"><div class="wrap split">
<div class="text">
<h2>${t.bgH}</h2>
<p class="lead">${t.bgP}</p>
<div class="chips">${t.sizes.map((x) => `<span>${x}</span>`).join("")}</div>
</div>
<img class="frame sq" src="/img/square.jpg" width="1600" height="1600" alt="${esc(t.bgAlt)}" loading="lazy">
</div></section>

<section class="band" id="recording"><div class="wrap split flip">
<div class="text">
<h2>${t.recH}</h2>
<p class="lead">${t.recP}</p>
<ul class="ticks">${t.recList.map((l) => `<li>${l}</li>`).join("")}</ul>
</div>
<img class="plain" src="/img/settings-recording.png" width="780" height="618" alt="${esc(t.recAlt)}" loading="lazy">
</div></section>

<section class="band soft"><div class="wrap split">
<div class="text">
<h2>${t.setH}</h2>
<p class="lead">${t.setP}</p>
</div>
<img class="plain" src="/img/settings-shortcuts.png" width="780" height="618" alt="${esc(t.setAlt)}" loading="lazy">
</div></section>

<section class="band" id="privacy"><div class="wrap">
<div class="head"><h2>${t.prH}</h2><p class="lead">${t.prP}</p></div>
<div class="perm">
${t.perms.map(([tag, cls, name, d]) => `<div><span class="tag ${cls}">${tag}</span><h3>${name}</h3><p>${d}</p></div>`).join("\n")}
</div>
<p class="small gap">${t.permNote}</p>
</div></section>

<section class="band soft" id="open-source"><div class="wrap">
<div class="head"><h2>${t.osH}</h2><p class="lead">${t.osP}</p></div>
<div class="facts">${t.facts.map(([b, s]) => `<div><b>${b}</b><span>${s}</span></div>`).join("")}</div>
<h3 class="gap-l">${t.build}</h3>
<pre><code>git clone ${REPO}.git
cd cropwell
swift test
./scripts/build.sh ${VERSION} --install</code></pre>
</div></section>

<section class="band" id="pro"><div class="wrap split">
<div class="text">
<h2>${t.proH}</h2>
<p class="lead">${t.proP}</p>
<div class="btns"><a class="btn" href="${t.lang === "de" ? "/de/pro/" : "/pro/"}">${t.proBtn}</a></div>
</div>
<img class="frame" src="/img/pro-mockup.jpg" width="1800" height="1106" alt="${esc(t.lang === "de" ? "Beispielseite im Browser-Rahmen mit Logo-Wasserzeichen" : "Sample page in a browser frame with a logo watermark")}" loading="lazy">
</div></section>

<section class="band cta"><div class="wrap">
<img class="icon" src="/img/icon.png" alt="" width="80" height="80" loading="lazy">
<h2>${t.ctaH}</h2>
<p class="lead">${t.ctaP}</p>
${buttons(t)}
<p class="small gap">${t.req}</p>
</div></section>
</main>
${footer(t)}`

// ---------- Legal (German, binding; short English summary) ----------
const mail = `<a href="mailto:${OWNER.email}">${OWNER.email}</a>`
const date = UPDATED.split("-").reverse().join(".")

const imprint = `<h1>Impressum</h1>
<h2>Angaben gemäß § 5 DDG</h2>
<p>${OWNER.name}, Einzelunternehmer, handelnd unter „${OWNER.trade}“<br>${OWNER.street}<br>${OWNER.city}<br>Deutschland</p>
<h2>Kontakt</h2>
<p>E-Mail: ${mail}<br>Telefon: <a href="tel:${OWNER.phoneHref}">${OWNER.phone}</a></p>
<h2>Umsatzsteuer</h2>
<p>Kleinunternehmer nach § 19 UStG, daher wird keine Umsatzsteuer ausgewiesen.</p>
<h2>Verantwortlich für den Inhalt nach § 18 Abs. 2 MStV</h2>
<p>${OWNER.name}, Anschrift wie oben.</p>
<h2>Verbraucherstreitbeilegung</h2>
<p>Wir sind nicht bereit und nicht verpflichtet, an Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle teilzunehmen.</p>
<h2>Software</h2>
<p>Cropwell ist kostenlose Open-Source-Software unter der MIT-Lizenz. Der Quellcode liegt auf <a href="${REPO}">GitHub</a>.</p>
<h2 lang="en">Imprint (English)</h2>
<div lang="en">
<p>${OWNER.name}, sole proprietor trading as “${OWNER.trade}”, ${OWNER.street}, ${OWNER.city}, Germany. Email: ${mail}, phone: <a href="tel:${OWNER.phoneHref}">${OWNER.phone}</a>. Small business under § 19 UStG (German VAT Act), so no VAT is shown. Responsible for the content: ${OWNER.name}, address as above.</p>
</div>`

const privacy = `<h1>Datenschutzerklärung</h1>
<p class="meta">Stand: ${date}. Gilt für die Website ${HOST}, die Mac-App Cropwell mit der Erweiterung Cropwell Pro und den Teil-Link-Dienst cropwell-share.luminaxdigital.com. <a href="#en">English version below</a>.</p>
<h2>Verantwortlicher</h2>
<p>${OWNER.name} (${OWNER.trade}), ${OWNER.street}, ${OWNER.city}, Deutschland, ${mail}.</p>
<h2>Kurz gesagt</h2>
<ul>
<li>Die Website setzt keine Cookies, nutzt keine Analyse- oder Werbedienste und lädt keine Schriften oder Skripte von fremden Servern.</li>
<li>Die kostenlosen Funktionen von Cropwell senden nichts ins Internet: kein Konto, keine Telemetrie, keine Update-Prüfung.</li>
<li>Cropwell Pro verbindet sich nur, wenn du es auslöst: zur Lizenzprüfung mit Dodo Payments, beim Teilen mit unserem Server in Deutschland (Dateien werden nach höchstens 3 Tagen gelöscht) und bei „Senden an“ mit dem Dienst, den du selbst einrichtest.</li>
</ul>
<h2>Website: Hosting und Server-Logs</h2>
<p>Die Website liegt auf einem Server der Contabo GmbH (Deutschland) und wird über Cloudflare, Inc. ausgeliefert, das die Verbindung schützt, Inhalte zwischenspeichert und die DNS-Einträge verwaltet. Beim Aufruf verarbeiten diese Dienste technisch notwendige Daten wie IP-Adresse, Zeitpunkt, aufgerufene Adresse und Browserkennung, um die Seite auszuliefern und Angriffe abzuwehren (Art. 6 Abs. 1 lit. f DSGVO). Mit beiden Anbietern bestehen Verträge zur Auftragsverarbeitung. Bei Cloudflare kann eine Übermittlung in die USA stattfinden, abgesichert über das EU-US Data Privacy Framework und Standardvertragsklauseln. Server-Logs werden nach kurzer Zeit gelöscht.</p>
<h2>Download über GitHub</h2>
<p>Die Download-Knöpfe und Links zum Quellcode führen zu GitHub (GitHub, Inc., USA). Erst wenn du sie anklickst, verbindet sich dein Browser mit GitHub; dort gilt die Datenschutzerklärung von GitHub. Die Website selbst bindet keine Inhalte von GitHub ein.</p>
<h2>Die App Cropwell auf deinem Mac</h2>
<ul>
<li>Cropwell nimmt den Bildschirm nur auf, wenn du eine Aufnahme startest. Dafür nutzt es die macOS-Freigabe „Aufnahme von Bildschirm &amp; Systemaudio“.</li>
<li>Die optionale Freigabe „Umgehen von Schutzfunktionen für System und Apps“ (früher „Bedienungshilfen“) nutzt Cropwell, um bei der scrollenden Aufnahme selbst zu scrollen, und in Pro, um bei Anleitungen den Namen des angeklickten Knopfs zu lesen und bei Videos Tastenkürzel einzublenden (nur Kombinationen mit ⌘, ⌥ oder ⌃ und Sondertasten, nie normales Tippen).</li>
<li>Texterkennung, das Verbergen sensibler Daten (auch Gesichter und Namen in Pro) sowie Übersetzen und Alt-Text in Pro laufen mit Apples Frameworks auf deinem Mac. Für das Übersetzen kann macOS einmalig Sprachdaten von Apple laden.</li>
<li>Kamera und Mikrofon nutzt Cropwell Pro nur, wenn du sie für Bildschirmvideos einschaltest. Bild und Ton landen nur in deinem Video.</li>
<li>Aufnahmen speichert Cropwell nur dort, wo du es einstellst. Der Verlauf und die Pro-Bibliothek (Bilder und der darin erkannte Text) liegen im Ordner „Application Support“ deines Benutzerkontos, oder in iCloud Drive, wenn du das einschaltest; dann gilt Apples Datenschutzerklärung für iCloud.</li>
</ul>
<p>Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO (die Funktionen, die du nutzt). Diese Daten verlassen deinen Mac nicht, außer in den unten beschriebenen Fällen.</p>
<h2>Kauf von Cropwell Pro</h2>
<p>Kauf und Bezahlung wickelt Dodo Payments als Händler (Merchant of Record) ab. Welche Daten Dodo Payments dabei verarbeitet, steht in dessen Datenschutzerklärung, die beim Kauf verlinkt ist. Wir erhalten von Dodo Payments Name, E-Mail-Adresse, Bestelldaten und Lizenzschlüssel, um die Lizenz bereitzustellen, Fragen zu beantworten und Widerrufe abzuwickeln (Art. 6 Abs. 1 lit. b DSGVO).</p>
<h2>Lizenzprüfung in der App</h2>
<p>Wenn du einen Lizenzschlüssel aktivierst, schickt die App den Schlüssel und den Namen deines Macs an die Lizenz-Schnittstelle von Dodo Payments und prüft danach etwa einmal pro Woche, ob er noch gültig ist. Aufnahmen und Einstellungen werden dabei nie übertragen (Art. 6 Abs. 1 lit. b DSGVO). Eine Übermittlung in die USA ist über das EU-US Data Privacy Framework bzw. Standardvertragsklauseln abgesichert.</p>
<h2>Teil-Links (Cropwell Pro)</h2>
<p>Wenn du „Teil-Link kopieren“ wählst, lädt die App genau diese eine Datei auf unseren Server cropwell-share.luminaxdigital.com bei der Contabo GmbH in Deutschland, ausgeliefert über Cloudflare (siehe oben). Vorher verkleinert und komprimiert die App die Datei; der Server wandelt Bilder in WebP um und entfernt dabei Metadaten wie Ort oder Kamera. Gespeichert werden die Datei, ein optionaler Titel, ein optionales Passwort (nur als Hash), Zeitpunkt und Ablaufzeit. Zur Prüfung schickt der Server deinen Lizenzschlüssel an Dodo Payments; für Tageskontingente und Missbrauchsschutz verarbeitet er einen Hash des Schlüssels und deine IP-Adresse nur im Arbeitsspeicher. Die Datei wird je nach deiner Wahl nach 1 Stunde, 24 Stunden oder spätestens 3 Tagen automatisch gelöscht, du kannst sie vorher in den Einstellungen löschen, und sie ist in keiner Sicherung enthalten. Jeder, der den Link kennt, kann die Datei ansehen. Bei passwortgeschützten Links setzt die Seite nach richtiger Eingabe ein technisch notwendiges Cookie. Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO; für Personen, die auf einem geteilten Bild zu sehen sind, Art. 6 Abs. 1 lit. f DSGVO in Verbindung mit deiner Entscheidung zu teilen. Meldungen zu rechtswidrigen Inhalten bitte an ${mail}.</p>
<h2>Senden an (Cropwell Pro)</h2>
<p>„Senden an“ übergibt Inhalte nur auf deine Anweisung an Dienste, die du selbst einrichtest: Slack und Webhooks (zum Beispiel n8n, Zapier, Make) bekommen den Teil-Link; bei GitHub, Linear und Mail öffnet die App die jeweilige Seite oder App, und du fügst das Bild selbst ein. Für diese Dienste gelten deren Datenschutzerklärungen.</p>
<h2>E-Mail</h2>
<p>Wenn du uns schreibst, verarbeiten wir deine Angaben, um die Anfrage zu beantworten (Art. 6 Abs. 1 lit. b bzw. f DSGVO), und löschen sie, wenn sie nicht mehr gebraucht werden und keine Aufbewahrungspflicht besteht. Eingehende E-Mails an luminaxdigital.com verarbeitet Google Workspace (Google Ireland Ltd.) als Auftragsverarbeiter.</p>
<h2>Widerruf über das Formular</h2>
<p>Wenn du über „Vertrag widerrufen“ einen Widerruf erklärst, verarbeiten wir Name, E-Mail-Adresse, Bestellnummer, Kaufdatum, deine freiwillige Nachricht und den Zeitpunkt des Eingangs, um dir den Eingang zu bestätigen, den Vertrag zuzuordnen und die Erstattung zu veranlassen (Art. 6 Abs. 1 lit. c DSGVO in Verbindung mit § 356a BGB). Das Formular nimmt unser Server bei der Contabo GmbH in Deutschland entgegen (apps.luminaxdigital.com); die Bestätigung per E-Mail verschickt Resend, Inc. (USA) als Auftragsverarbeiter, abgesichert über das EU-US Data Privacy Framework und Standardvertragsklauseln. Wir bewahren den Widerruf zur Dokumentation bis zum Ablauf der gesetzlichen Verjährungsfrist auf (in der Regel 3 Jahre ab Jahresende).</p>
<h2>Deine Rechte</h2>
<p>Du hast das Recht auf Auskunft, Berichtigung, Löschung, Einschränkung der Verarbeitung, Datenübertragbarkeit und Widerspruch (Art. 15 bis 21 DSGVO) sowie das Recht, dich bei einer Datenschutz-Aufsichtsbehörde zu beschweren, etwa bei der Landesbeauftragten für Datenschutz und Informationsfreiheit Nordrhein-Westfalen.</p>

<h2 id="en" lang="en">Privacy policy (English)</h2>
<div lang="en">
<p class="meta">Last updated: ${date}. The German version above is binding.</p>
<p>Controller: ${OWNER.name} (${OWNER.trade}), ${OWNER.street}, ${OWNER.city}, Germany, ${mail}.</p>
<p>The website sets no cookies, uses no analytics or advertising and loads nothing from other servers. It runs on a server of Contabo GmbH (Germany) and is delivered through Cloudflare, Inc., which process technically necessary data such as IP address, time, requested address and browser identifier to deliver the site and fend off attacks (Art. 6(1)(f) GDPR), under data processing agreements; Cloudflare transfers are covered by the EU-US Data Privacy Framework and standard contractual clauses. Download and source links lead to GitHub, Inc. (USA); your browser only connects to GitHub when you click them.</p>
<p>Cropwell's free features send nothing to the internet: no account, no telemetry, no update check. Capture, OCR, redaction, translation and alt text run on your Mac with Apple's frameworks (macOS may download translation languages from Apple once). Camera and microphone are used only when you turn them on for a recording. Captures, history and the Pro library stay in the folder you choose or in Application Support, or in iCloud Drive if you turn that on.</p>
<p>Cropwell Pro connects only when you trigger it. Purchase and payment are handled by Dodo Payments as merchant of record; we receive name, email, order data and license key (Art. 6(1)(b) GDPR). Activating a key sends the key and your Mac's name to Dodo Payments, then a check about once a week. A share link uploads that one file, compressed and with metadata stripped, to our server cropwell-share.luminaxdigital.com at Contabo GmbH in Germany (via Cloudflare), with an optional title and password hash; the server checks your key with Dodo Payments and keeps a key hash and your IP address in memory only for quotas and abuse protection. The file is deleted after 1 hour, 24 hours or at most 3 days, as you choose, is not backed up, and can be viewed by anyone with the link. “Send to” passes content only to services you set up yourself (Slack, webhooks, GitHub, Linear, Mail); their privacy policies apply.</p>
<p>If you email us, we use your details to answer (Art. 6(1)(b) or (f) GDPR); incoming email is processed by Google Workspace (Google Ireland Ltd.). If you withdraw with the form, we process name, email, order number, purchase date, optional message and time of receipt (Art. 6(1)(c) GDPR with § 356a BGB); Resend, Inc. (USA) sends the confirmation. You have the rights under Art. 15 to 21 GDPR and may complain to a data protection authority.</p>
</div>`

const legal = (title, body, path) => {
  const t = T.de
  return `${head(t, { title: `${title} – Cropwell`, desc: `${title} von Cropwell, LuminaX Digital.`, path, alternates: false })}
${nav(t, false)}
<main class="band"><div class="wrap legal">
${body}
</div></main>
${footer(t)}`
}

write("", page(T.en))
write("de", page(T.de))
write("impressum", legal("Impressum", imprint, "/impressum/"))
write("datenschutz", legal("Datenschutz", privacy, "/datenschutz/"))
const LT = legalTexts({ OWNER, HOST, UPDATED })
write("lizenz", legal("Lizenzbedingungen", LT.license, "/lizenz/"))
write("widerrufsbelehrung", legal("Widerrufsbelehrung", LT.withdrawInfo, "/widerrufsbelehrung/"))
write("widerruf", legal("Vertrag widerrufen", LT.withdrawForm, "/widerruf/"))
write("widerruf/danke", legal("Widerruf eingegangen", LT.withdrawThanks, "/widerruf/danke/"))
write("widerruf/fehler", legal("Widerruf nicht gesendet", LT.withdrawError, "/widerruf/fehler/"))
const proCtx = { head, nav, footer, DMG, esc }
write("pro", proPage({ ...T.en, ...PRO_T.en }, proCtx))
write("de/pro", proPage({ ...T.de, ...PRO_T.de }, proCtx))
write("pro/thanks", `${head(T.en, { title: PRO_T.en.thanksTitle, desc: "Thank you for buying Cropwell Pro.", path: "/pro/thanks/", alternates: false })}
${nav({ ...T.en, other: "/de/pro/" }, false)}
<main class="band hero"><div class="wrap">${PRO_T.en.thanks}<p lang="de" class="small gap">Danke! Dein Lizenzschlüssel kommt per E-Mail von Dodo Payments. In Cropwell unter <b>Einstellungen › Cropwell Pro</b> einfügen. Ein Schlüssel gilt für 2 Macs.</p><div class="btns center"><a class="btn primary" href="${DMG}">${T.en.dl}</a></div></div></main>
${footer(T.en)}`)
writeFileSync(join(OUT, "robots.txt"), `User-agent: *\nAllow: /\nSitemap: ${URL_}/sitemap.xml\n`)
writeFileSync(join(OUT, "sitemap.xml"), `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
<url><loc>${URL_}/</loc><lastmod>${UPDATED}</lastmod></url>
<url><loc>${URL_}/de/</loc><lastmod>${UPDATED}</lastmod></url>
<url><loc>${URL_}/pro/</loc><lastmod>${UPDATED}</lastmod></url>
<url><loc>${URL_}/de/pro/</loc><lastmod>${UPDATED}</lastmod></url>
</urlset>
`)
writeFileSync(join(OUT, "404.html"), `${head(T.en, { title: "Not found – Cropwell", desc: "Page not found.", path: "/404", alternates: false })}
${nav(T.en, false)}
<main class="band hero"><div class="wrap"><h1>Not found</h1><p class="lead">This page doesn't exist. <a href="/">Back to Cropwell</a></p></div></main>
${footer(T.en)}`)
console.log("Built website/public for", HOST, "version", VERSION)

// SaaS-style landing pages for Cropwell (home EN/DE) and Cropwell Pro (EN/DE).
// Pure HTML + CSS animations (public/saas.css) and one small own script (public/app.js) for scroll reveals.
// Everything also works without JavaScript and with prefers-reduced-motion (then the demos show their end state).

import { PRO } from "./pro.mjs"

// ---------- Icons (simple 24px stroke icons, drawn for this site) ----------
const P = {
  area: '<path d="M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5"/>',
  window: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 9h18M6.5 7h.01M9 7h.01"/>',
  screen: '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M8 20h8M12 16v4"/>',
  scroll: '<rect x="6" y="2" width="12" height="20" rx="2"/><path d="M12 7v6M9.5 10.5 12 13l2.5-2.5"/>',
  text: '<path d="M4 7V5h16v2M12 5v14M9 19h6"/>',
  drop: '<path d="M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z"/>',
  ruler: '<path d="m3 17 14-14 4 4L7 21z"/><path d="m7 13 2 2M10 10l2 2M13 7l2 2"/>',
  video: '<rect x="2" y="6" width="14" height="12" rx="2"/><path d="m16 10 6-3v10l-6-3"/>',
  pin: '<path d="M9 3h6l-1 6 4 4H6l4-4z"/><path d="M12 13v8"/>',
  arrow: '<path d="M5 19 19 5M9 5h10v10"/>',
  blur: '<circle cx="12" cy="12" r="8"/><path d="M8 12h.01M12 8h.01M16 12h.01M12 16h.01M12 12h.01"/>',
  shield: '<path d="M12 3 4 6v6c0 5 3.5 8 8 9 4.5-1 8-4 8-9V6z"/><path d="m9 12 2 2 4-4"/>',
  link: '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  steps: '<path d="M9 6h11M9 12h11M9 18h11"/><circle cx="4.5" cy="6" r="1.5"/><circle cx="4.5" cy="12" r="1.5"/><circle cx="4.5" cy="18" r="1.5"/>',
  frame: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 8h18"/><rect x="7" y="11" width="10" height="6" rx="1"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>',
  face: '<circle cx="12" cy="12" r="9"/><path d="M9 10h.01M15 10h.01M9 15c1.5 1.3 4.5 1.3 6 0"/>',
  globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3.5 3 14.5 0 18M12 3c-3 3.5-3 14.5 0 18"/>',
  send: '<path d="m4 12 16-8-6 16-2-6z"/><path d="m12 14 8-10"/>',
  zoom: '<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4M11 8v6M8 11h6"/>',
  check: '<path d="m5 12 5 5 9-10"/>',
  replay: '<path d="M4 12a8 8 0 1 0 2.3-5.7L4 8.6"/><path d="M4 4v4.6h4.6M12 8v4l3 2"/>',
  cc: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M10.5 10a2 2 0 1 0 0 4M16.5 10a2 2 0 1 0 0 4"/>',
  bug: '<rect x="8" y="7" width="8" height="13" rx="4"/><path d="M9 7a3 3 0 0 1 6 0M4 12h4M16 12h4M5 18l3-2M19 18l-3-2M5 6l3 2M19 6l-3 2"/>',
  table: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 10h18M3 15h18M9 4v16M15 4v16"/>',
  compare: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M12 2v20"/><path d="m7 10-2 2 2 2M17 10l2 2-2 2"/>',
  clean: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 8h18M8 13l3 3 5-5"/>',
  stack: '<path d="m12 3 9 5-9 5-9-5z"/><path d="m3 13 9 5 9-5M3 17l9 5 9-5"/>',
  lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
  code: '<path d="m8 8-4 4 4 4M16 8l4 4-4 4M13 6l-2 12"/>',
  sparkle: '<path d="M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.5 2.5M15.5 15.5 18 18M18 6l-2.5 2.5M8.5 15.5 6 18"/>',
  apple: '<path d="M15 4c-1 0-2.3.8-2.8 1.9M12 8c-3-1.6-7 0-7 4.5S8 21 10 21c1 0 1.4-.5 2-.5s1 .5 2 .5c2 0 5-4.5 5-6.5-1.5-.6-2.5-2-2.5-3.5s.9-2.6 2-3.2C17.3 6.5 14.5 6.5 12 8z"/>',
}
const ic = (n) => `<svg class="ic" viewBox="0 0 24 24" aria-hidden="true">${P[n]}</svg>`

// ---------- Live demo: a fake Mac desktop where Cropwell takes a screenshot (CSS animation, 10 s loop) ----------
const demo = (t, pro) => `<div class="stage${pro ? " pro" : ""}" role="img" aria-label="${t.demoAlt}">
<div class="desk">
  <div class="menubar"><span class="mb-apple"></span><b>Shipyard</b><span>File</span><span>Edit</span><span>View</span><i class="mb-crop"></i><span class="mb-time">9:41</span></div>
  <div class="win">
    <div class="win-bar"><i></i><i></i><i></i><span>shipyard.app/releases</span></div>
    <div class="win-body">
      <aside><b>Shipyard</b><span class="on">Releases</span><span>Tickets</span><span>Team</span><span>Settings</span></aside>
      <section>
        <div class="row"><h4>Release 2.4 is ready</h4><span class="pill">Publish</span></div>
        <div class="cards"><div><small>Downloads</small><b>48,210</b></div><div><small>Crash-free</small><b>99.2%</b></div><div><small>Rating</small><b>4.8</b></div></div>
        <div class="bars">${"<i></i>".repeat(10)}</div>
        <p class="line">Reviewed by <span class="name">Anna Schmidt</span></p>
        <p class="line">Contact: <span class="mail">release@shipyard.example</span></p>
      </section>
    </div>
  </div>
  <div class="sel"><span class="dim">1240 × 620</span></div>
  <div class="flash"></div>
  <svg class="anno" viewBox="0 0 100 60" preserveAspectRatio="none" aria-hidden="true"><path class="an-arrow" d="M70 44 C62 40 58 30 60 20"/><path class="an-head" d="M56.5 23.5 60 19.5 63 24"/></svg>
  <span class="badge b1">1</span><span class="badge b2">2</span>
  <div class="preview"><div class="pv-img"></div><div class="pv-btns"><span>Copy</span><span>Save</span>${pro ? "<span>Link</span>" : ""}</div></div>
  <div class="toast">${ic("check")}${t.demoToast}</div>
  ${pro ? `<div class="sharepill">${ic("link")}<span>cropwell-share…/FtQs</span><em>${t.demoExpire}</em></div>` : ""}
  <svg class="cursor" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 3l14 8-6 1.5L10 19z"/></svg>
</div>
</div>`


// ---------- Structured data (JSON-LD) ----------
const ldTag = (o) => `<script type="application/ld+json">${JSON.stringify(o).replace(/</g, "\\u003c")}</script>`
const ORG = (URL_) => ({ "@type": "Organization", "@id": "https://www.luminaxdigital.com/#org", name: "LuminaX Digital", url: "https://www.luminaxdigital.com", logo: `${URL_}/img/icon.png`, address: { "@type": "PostalAddress", addressLocality: "Mönchengladbach", addressCountry: "DE" } })
const faqLd = (items) => ({ "@context": "https://schema.org", "@type": "FAQPage", mainEntity: items.map(([q, a]) => ({ "@type": "Question", name: q.replace(/<[^>]+>/g, ""), acceptedAnswer: { "@type": "Answer", text: a.replace(/<[^>]+>/g, "") } })) })
const crumbs = (list) => ({ "@context": "https://schema.org", "@type": "BreadcrumbList", itemListElement: list.map(([name, item], i) => ({ "@type": "ListItem", position: i + 1, name, item })) })
const appLd = (t, { URL_, DMG, VERSION, REPO }) => ({
  "@context": "https://schema.org", "@type": "SoftwareApplication", "@id": `${URL_}/#app`,
  name: "Cropwell", description: t.desc, url: URL_ + t.path, inLanguage: t.lang,
  applicationCategory: "UtilitiesApplication", applicationSubCategory: "Screenshot tool", operatingSystem: "macOS 14 or later",
  softwareVersion: VERSION, downloadUrl: DMG, installUrl: DMG, license: "https://opensource.org/licenses/MIT", isAccessibleForFree: true,
  codeRepository: REPO, screenshot: [`${URL_}/img/hero.jpg`, `${URL_}/img/annotated.jpg`], image: `${URL_}/img/og.jpg`,
  featureList: HOME[t.lang].modes.map((m) => m[1]).join(", "),
  offers: [{ "@type": "Offer", price: "0", priceCurrency: "EUR", availability: "https://schema.org/InStock", url: URL_ + t.path },
           { "@type": "Offer", name: "Cropwell Pro", price: String(PRO.PRICE), priceCurrency: "EUR", availability: "https://schema.org/InStock", url: `${URL_}${t.lang === "de" ? "/de/pro/" : "/pro/"}` }],
  publisher: ORG(URL_), author: ORG(URL_),
})
const proLd = (t, { URL_ }) => ({
  "@context": "https://schema.org", "@type": "SoftwareApplication", "@id": `${URL_}/pro/#app`,
  name: "Cropwell Pro", description: t.desc, url: URL_ + t.path, inLanguage: t.lang,
  applicationCategory: "UtilitiesApplication", operatingSystem: "macOS 14 or later", image: `${URL_}/img/pro-mockup.jpg`,
  isRelatedTo: { "@id": `${URL_}/#app` },
  offers: { "@type": "Offer", price: String(PRO.PRICE), priceCurrency: "EUR", availability: "https://schema.org/InStock", url: URL_ + t.path, eligibleQuantity: { "@type": "QuantitativeValue", value: 2, unitText: "Macs" } },
  publisher: ORG(URL_),
})

// ---------- Copy ----------
export const HOME = {
  en: {
    badge: "New in 1.2: Cropwell Pro", badgeHref: "/pro/",
    h1a: "Screenshots for Mac,", h1b: "with everything built in.",
    lead: "Capture any part of the screen, mark it up, hide what's private and share it in seconds. Free, open source, and nothing leaves your Mac.",
    demoAlt: "Animation: Cropwell selects an area of a sample app, takes a screenshot, adds an arrow and numbers, blurs an e-mail address and copies the result",
    demoToast: "Copied to clipboard", demoExpire: "deletes in 3 days",
    stats: [["9", "capture modes"], ["15", "markup tools"], ["0 bytes", "sent by the free app"], ["MIT", "open source"]],
    capEyebrow: "Capture", capH: "Every way to capture, one shortcut each",
    capP: "Each mode has its own global shortcut, and you can change all of them.",
    modes: [
      ["area", "Area", "⇧⌘2", "Frozen screen, pixel loupe, Shift for squares."],
      ["window", "Window", "⇧⌘6", "One window with corners and shadow, even when covered."],
      ["screen", "Full screen", "⇧⌘1", "The display your mouse is on."],
      ["scroll", "Scrolling", "⇧⌘7", "Long pages stitched into one image, Auto-Scroll included."],
      ["text", "Text (OCR)", "⇧⌘8", "Select anything, the text is on your clipboard. QR codes too."],
      ["drop", "Colour picker", "⇧⌘9", "Copy any pixel as HEX, RGB or HSL."],
      ["ruler", "Ruler", "⇧⌘0", "Measure what's under the cursor or drag a box."],
      ["video", "Screen recording", "⌥⇧⌘R", "MP4 with click rings, turned into a GIF in one click."],
      ["pin", "Pin, timer, repeat", "", "Float a capture on top, wait 3–10 s, or repeat the last area."],
    ],
    bento: [
      ["arrow", "An editor that stays out of the way", "Arrows, boxes, text, numbered steps, highlighter, magnifier and crop, each one key away.", "/img/annotated.jpg", 2400, 1520, "The sample dashboard with arrows, boxes, numbered steps and a magnifier", "wide"],
      ["shield", "Hide private data in one click", "E-mails, phone numbers, IBANs, cards, IPs and API keys found on your Mac and pixelated.", "/img/redact-after.png", 1520, 600, "A sample order with e-mail, phone, IBAN and API key pixelated", "fit"],
      ["frame", "Ready for posts and slides", "Gradients, padding, shadow and fixed sizes from 16:9 to 4:5.", "/img/square.jpg", 1600, 1600, "The capture on an orange gradient in a square format", ""],
      ["video", "Screen recording with GIFs", "24–60 fps, optional system audio, a ring where you click.", "/img/settings-recording.png", 780, 618, "Cropwell settings, Screen Recording section", ""],
    ],
    privEyebrow: "Privacy", privH: "Private by design",
    privP: "No account and no analytics. The free app has no server to talk to; your captures stay in the folder you choose.",
    perms: [["Required", "Screen & System Audio Recording", "macOS asks once. Cropwell needs it to see the screen at all."], ["Optional", "System & App Protection Override", "Only for Auto-Scroll. When macOS asks, choose “Override System Protections”."]],
    priceEyebrow: "Pricing", priceH: "Free forever. Pro when you share a lot.",
    free: { name: "Cropwell", price: "€0", per: "forever", items: ["All 9 capture modes", "Editor with 15 tools", "Backgrounds and sizes", "Screen recording and GIF", "OCR and one-click redaction", "Open source, MIT"], cta: "Download free" },
    pro: { name: "Cropwell Pro", price: `€${PRO.PRICE}`, per: "once · 2 Macs", items: ["Everything in Cropwell", "Share links, deleted after 3 days", "Video editing with click zoom", "Step-by-step guides", "Mockups, logo, templates", "Library, more redaction, translate, send to"], cta: "See Pro", note: "14 days free in the app" },
    faqH: "Questions",
    faq: [
      ["Is Cropwell really free?", "Yes. Every feature on this page above Pro is free, without a trial, and the source code is on GitHub under the MIT license."],
      ["Which macOS do I need?", "macOS 14 Sonoma or later, including macOS 27.3, on Apple silicon and Intel."],
      ["Why does it need Screen Recording?", "macOS only lets apps see the screen with this permission. Cropwell uses it when you start a capture, and nothing is uploaded."],
      ["What does Pro add?", "Share links, video editing, step-by-step guides, mockups, a searchable library, more redaction, translation and send-to. It is optional and costs a one-time €" + PRO.PRICE + "."],
    ],
    ctaH: "Take a better screenshot.", ctaP: "Download Cropwell, open it, and press ⇧⌘2.",
  },
  de: {
    badge: "Neu in 1.2: Cropwell Pro", badgeHref: "/de/pro/",
    h1a: "Screenshots für den Mac,", h1b: "alles schon eingebaut.",
    lead: "Nimm jeden Teil des Bildschirms auf, markiere ihn, verberge Privates und teile ihn in Sekunden. Kostenlos, Open Source, und nichts verlässt deinen Mac.",
    demoAlt: "Animation: Cropwell wählt einen Bereich einer Beispiel-App, macht einen Screenshot, setzt Pfeil und Nummern, verpixelt eine E-Mail-Adresse und kopiert das Ergebnis",
    demoToast: "In die Zwischenablage kopiert", demoExpire: "löscht sich in 3 Tagen",
    stats: [["9", "Aufnahmearten"], ["15", "Werkzeuge im Editor"], ["0 Bytes", "sendet die kostenlose App"], ["MIT", "Open Source"]],
    capEyebrow: "Aufnehmen", capH: "Jede Art von Aufnahme, jede mit eigenem Kürzel",
    capP: "Jeder Modus hat einen eigenen globalen Kurzbefehl, alle sind änderbar.",
    modes: [
      ["area", "Bereich", "⇧⌘2", "Eingefrorener Bildschirm, Pixel-Lupe, Shift für Quadrate."],
      ["window", "Fenster", "⇧⌘6", "Ein Fenster mit Ecken und Schatten, auch wenn etwas davor liegt."],
      ["screen", "Ganzer Bildschirm", "⇧⌘1", "Der Bildschirm, auf dem die Maus ist."],
      ["scroll", "Scrollend", "⇧⌘7", "Lange Seiten als ein Bild, Auto-Scroll inklusive."],
      ["text", "Text (OCR)", "⇧⌘8", "Etwas auswählen, der Text liegt in der Zwischenablage. Auch QR-Codes."],
      ["drop", "Farbpipette", "⇧⌘9", "Jedes Pixel als HEX, RGB oder HSL kopieren."],
      ["ruler", "Lineal", "⇧⌘0", "Messen, was unter dem Mauszeiger liegt, oder einen Rahmen ziehen."],
      ["video", "Bildschirmvideo", "⌥⇧⌘R", "MP4 mit Klick-Ringen, per Klick als GIF."],
      ["pin", "Anheften, Timer, Wiederholen", "", "Aufnahme schwebend anheften, 3–10 s warten oder den letzten Bereich wiederholen."],
    ],
    bento: [
      ["arrow", "Ein Editor, der nicht im Weg steht", "Pfeile, Rahmen, Text, nummerierte Schritte, Textmarker, Lupe und Zuschneiden, jeweils eine Taste entfernt.", "/img/annotated.jpg", 2400, 1520, "Das Beispiel-Dashboard mit Pfeilen, Rahmen, nummerierten Schritten und Lupe", "wide"],
      ["shield", "Privates mit einem Klick verbergen", "E-Mails, Telefonnummern, IBANs, Karten, IPs und API-Schlüssel werden auf deinem Mac gefunden und verpixelt.", "/img/redact-after.png", 1520, 600, "Eine Beispielbestellung mit verpixelter E-Mail, Telefonnummer, IBAN und API-Schlüssel", "fit"],
      ["frame", "Fertig für Posts und Folien", "Farbverläufe, Abstand, Schatten und feste Formate von 16:9 bis 4:5.", "/img/square.jpg", 1600, 1600, "Die Aufnahme auf orangem Verlauf im quadratischen Format", ""],
      ["video", "Bildschirmvideo mit GIFs", "24–60 fps, Systemton auf Wunsch, ein Ring, wo du klickst.", "/img/settings-recording.png", 780, 618, "Cropwell-Einstellungen, Bereich Bildschirmvideo", ""],
    ],
    privEyebrow: "Datenschutz", privH: "Privat von Anfang an",
    privP: "Kein Konto und keine Analyse. Die kostenlose App hat keinen Server, mit dem sie reden könnte; deine Aufnahmen bleiben in dem Ordner, den du wählst.",
    perms: [["Nötig", "Aufnahme von Bildschirm & Systemaudio", "macOS fragt einmal. Ohne diese Freigabe sieht Cropwell den Bildschirm nicht."], ["Optional", "Umgehen von Schutzfunktionen für System und Apps", "Nur für Auto-Scroll. Wenn macOS fragt, „Schutzfunktionen des Systems umgehen“ wählen."]],
    priceEyebrow: "Preise", priceH: "Für immer kostenlos. Pro, wenn du viel teilst.",
    free: { name: "Cropwell", price: "0 €", per: "für immer", items: ["Alle 9 Aufnahmearten", "Editor mit 15 Werkzeugen", "Hintergründe und Formate", "Bildschirmvideo und GIF", "Texterkennung und Verbergen per Klick", "Open Source, MIT"], cta: "Kostenlos laden" },
    pro: { name: "Cropwell Pro", price: `${PRO.PRICE} €`, per: "einmalig · 2 Macs", items: ["Alles aus Cropwell", "Teil-Links, nach 3 Tagen gelöscht", "Videobearbeitung mit Klick-Zoom", "Schritt-für-Schritt-Anleitungen", "Mockups, Logo, Vorlagen", "Bibliothek, mehr Verbergen, Übersetzen, Senden an"], cta: "Pro ansehen", note: "14 Tage kostenlos in der App" },
    faqH: "Fragen",
    faq: [
      ["Ist Cropwell wirklich kostenlos?", "Ja. Alles auf dieser Seite oberhalb von Pro ist kostenlos, ohne Testphase, und der Quellcode liegt unter MIT-Lizenz auf GitHub."],
      ["Welches macOS brauche ich?", "macOS 14 Sonoma oder neuer, auch macOS 27.3, auf Apple Silicon und Intel."],
      ["Warum braucht es die Bildschirmaufnahme?", "macOS lässt Apps den Bildschirm nur mit dieser Freigabe sehen. Cropwell nutzt sie, wenn du eine Aufnahme startest, und lädt nichts hoch."],
      ["Was bringt Pro?", "Teil-Links, Videobearbeitung, Schritt-für-Schritt-Anleitungen, Mockups, eine durchsuchbare Bibliothek, mehr Verbergen, Übersetzen und Senden an. Pro ist freiwillig und kostet einmalig " + PRO.PRICE + " €."],
    ],
    ctaH: "Mach bessere Screenshots.", ctaP: "Cropwell laden, öffnen und ⇧⌘2 drücken.",
  },
}

const priceCards = (h, t, { DMG, proHref }) => `<div class="prices">
<div class="price reveal"><h3>${h.free.name}</h3><div class="amount"><b>${h.free.price}</b><span>${h.free.per}</span></div>
<ul class="checks">${h.free.items.map((i) => `<li>${ic("check")}${i}</li>`).join("")}</ul>
<a class="btn" href="${DMG}">${h.free.cta}</a></div>
<div class="price hot reveal"><span class="ribbon">Pro</span><h3>${h.pro.name}</h3><div class="amount"><b>${h.pro.price}</b><span>${h.pro.per}</span></div>
<ul class="checks">${h.pro.items.map((i) => `<li>${ic("check")}${i}</li>`).join("")}</ul>
<a class="btn primary glow" href="${proHref}">${h.pro.cta}</a><p class="small">${h.pro.note}</p></div>
</div>`

const faq = (title, items) => `<div class="faq">
<h2 class="reveal">${title}</h2>
${items.map(([q, a]) => `<details class="reveal"><summary>${q}</summary><p>${a}</p></details>`).join("\n")}
</div>`

export function homePage(t, ctx) {
  const { head, nav, footer, DMG, REPO, VERSION, esc, apple, gh } = ctx
  const h = HOME[t.lang]
  const proHref = t.lang === "de" ? "/de/pro/" : "/pro/"
  const home = t.lang === "de" ? "/de/" : "/"
  const ld = [appLd(t, ctx), faqLd(h.faq), { "@context": "https://schema.org", "@type": "WebSite", name: "Cropwell", url: ctx.URL_ + home, inLanguage: t.lang, publisher: ORG(ctx.URL_) }].map(ldTag).join("\n")
  return `${head(t, { title: t.title, desc: t.desc, path: t.path, ld })}
${nav(t, true)}
<main>
<header class="s-hero"><div class="glow-bg" aria-hidden="true"></div><div class="wrap">
<a class="eyebrow-pill rise r1" href="${h.badgeHref}">${ic("sparkle")}<span>${h.badge}</span><b>→</b></a>
<h1 class="rise r2"><span>${h.h1a}</span> <span class="grad">${h.h1b}</span></h1>
<p class="lead rise r3">${h.lead}</p>
<div class="btns center rise r4"><a class="btn primary glow" href="${DMG}">${apple}${t.dl}</a><a class="btn" href="${REPO}">${gh}${t.src}</a></div>
<p class="small rise r4">${t.req}</p>
${demo(h, false)}
<ul class="stats">${h.stats.map(([b, s]) => `<li class="reveal"><b>${b}</b><span>${s}</span></li>`).join("")}</ul>
</div></header>

<section class="band" id="features"><div class="wrap">
<div class="s-head reveal"><span class="eyebrow">${h.capEyebrow}</span><h2>${h.capH}</h2><p class="lead">${h.capP}</p></div>
<div class="grid3">
${h.modes.map(([i, n, k, d]) => `<div class="fcard reveal"><span class="fic">${ic(i)}</span><h3>${n}${k ? ` <kbd>${k}</kbd>` : ""}</h3><p>${d}</p></div>`).join("\n")}
</div>
</div></section>

<section class="band soft" id="recording"><div class="wrap">
<div class="bento">
${h.bento.map(([i, title, d, src, w, hh, alt, cls]) => `<figure class="bcard ${cls} reveal"><figcaption><span class="fic">${ic(i)}</span><h3>${title}</h3><p>${d}</p></figcaption><div class="bimg"><img src="${src}" width="${w}" height="${hh}" alt="${esc(alt)}" loading="lazy"></div></figure>`).join("\n")}
</div>
</div></section>

<section class="band" id="privacy"><div class="wrap">
<div class="s-head reveal"><span class="eyebrow">${h.privEyebrow}</span><h2>${h.privH}</h2><p class="lead">${h.privP}</p></div>
<div class="grid2">
${h.perms.map(([tag, name, d], i) => `<div class="fcard reveal"><span class="fic">${ic(i ? "lock" : "shield")}</span><span class="tag${i ? " opt" : ""}">${tag}</span><h3>${name}</h3><p>${d}</p></div>`).join("\n")}
</div>
</div></section>

<section class="band soft" id="pricing"><div class="wrap">
<div class="s-head center reveal"><span class="eyebrow">${h.priceEyebrow}</span><h2>${h.priceH}</h2></div>
${priceCards(h, t, { DMG, proHref })}
</div></section>

<section class="band" id="open-source"><div class="wrap split">
<div class="reveal"><span class="eyebrow">Open source</span><h2>${t.osH}</h2><p class="lead">${t.osP}</p>
<div class="btns gap"><a class="btn" href="${REPO}">${gh}${t.src}</a></div></div>
<div class="term reveal"><div class="term-bar"><i></i><i></i><i></i><span>zsh</span></div><pre><code><span class="pr">$</span> git clone ${REPO}.git
<span class="pr">$</span> cd cropwell &amp;&amp; swift test
<span class="ok">✔ all tests passed</span>
<span class="pr">$</span> ./scripts/build.sh ${VERSION} --install<span class="caret"></span></code></pre></div>
</div></section>

<section class="band soft"><div class="wrap">${faq(h.faqH, h.faq)}</div></section>

<section class="band s-cta"><div class="glow-bg" aria-hidden="true"></div><div class="wrap">
<img class="icon float" src="/img/icon.png" alt="" width="88" height="88" loading="lazy">
<h2 class="reveal">${h.ctaH}</h2>
<p class="lead reveal">${h.ctaP}</p>
<div class="btns center reveal"><a class="btn primary glow" href="${DMG}">${apple}${t.dl}</a><a class="btn" href="${proHref}">Cropwell Pro →</a></div>
<p class="small gap">${t.req}</p>
</div></section>
</main>
${footer(t)}`
}

// ---------- Pro page ----------
export const PROPAGE = {
  en: {
    badge: "Cropwell Pro · 7 new tools in 1.4",
    h1a: "Share, explain and present.", h1b: "Right from your screenshots.",
    lead: "Pro adds share links, video editing, step-by-step guides, mockups and more to the free Cropwell app. One payment, no subscription.",
    demoAlt: "Animation: Cropwell takes a screenshot of a sample app and copies a share link that deletes itself after 3 days",
    demoToast: "Link copied", demoExpire: "deletes in 3 days",
    stats: [[`€${PRO.PRICE}`, "once, no subscription"], ["2", "Macs per license"], ["3 days", "max. link lifetime"], ["14 days", "free trial"]],
    showEyebrow: "See it work", showH: "Three things Pro does in seconds",
    shows: [
      ["link", "Share links that clean up after themselves", "One click: compressed, uploaded to our server in Germany, short link on your clipboard. Gone after 1 h, 24 h or 3 days."],
      ["steps", "Click through, get a guide", "Every click becomes a numbered step with a screenshot and a sentence. Export PDF, Markdown or HTML."],
      ["zoom", "Videos that zoom where you click", "Trim, auto-zoom on clicks, camera bubble, microphone and the shortcuts you press."],
    ],
    allEyebrow: "Everything in Pro", allH: "Fifteen tools, one license",
    features: [
      ["link", "Share links", "Short links, compressed files, deleted after at most 3 days."],
      ["video", "Video editing", "Trim, click zoom, camera bubble, microphone, shortcut overlay."],
      ["steps", "Step-by-step guides", "Clicks become steps. PDF, Markdown or HTML."],
      ["frame", "Mockups and brand", "Mac, browser and device frames, logo watermark, templates, batch."],
      ["search", "Searchable library", "Every capture with its text. Tags, apps, optional iCloud Drive."],
      ["face", "More redaction", "Faces, names, places, your own words or patterns. Automatic."],
      ["globe", "Translate and describe", "Translation and alt text on your Mac with Apple's frameworks."],
      ["send", "Send to", "Slack, GitHub, Linear, Mail, webhooks, file name templates."],
      ["replay", "Instant Replay", "Saves the last 15–60 seconds of your screen after the fact with ⌥⇧⌘B."],
      ["cc", "Captions", "Speech in recordings becomes captions on your Mac. SRT, VTT or burned in."],
      ["bug", "Bug reports", "Screenshot or video, steps and system info as a GitHub or Linear issue."],
      ["table", "Text as table or code", "Copy a screenshot as CSV, Markdown table or indented code."],
      ["compare", "Before / after", "Slider, side by side, or every change outlined in red."],
      ["clean", "Clean captures", "No notification banners; optionally only the front app."],
      ["stack", "Batch processing", "Redact, template, resize, convert and rename many images at once."],
    ],
    howEyebrow: "Max. 3 days", howH: "How share links stay small and short-lived",
    how: [["1", "Compressed on your Mac", "Images max. 2560 px, videos re-encoded to about 1.2 Mbit/s."], ["2", "Stored in Germany", "Our own server, metadata stripped, images as WebP."], ["3", "Deleted automatically", "After 1 h, 24 h or at most 3 days. No backups."]],
    cmpH: "Free and Pro side by side", cmpCols: ["", "Cropwell", "Pro"],
    cmp: [["All capture modes, editor, OCR", 1, 1], ["Screen recording and GIF", 1, 1], ["Redaction of e-mails, IBANs, keys", 1, 1], ["Share links (max. 3 days)", 0, 1], ["Trim, click zoom, camera, microphone", 0, 1], ["Step-by-step guides", 0, 1], ["Mockups, logo, templates", 0, 1], ["Library with text search", 0, 1], ["Faces, names, own rules", 0, 1], ["Translate, alt text, send to", 0, 1], ["Instant Replay (last 15–60 s)", 0, 1], ["Captions, bug reports", 0, 1], ["Tables and code from screenshots", 0, 1], ["Before / after, clean captures, batch", 0, 1]],
    buyH: "One price. Yours to keep.", buyItems: ["2 Macs, move anytime", "All 1.x updates", "14 days free in the app", "14-day right of withdrawal"],
  },
  de: {
    badge: "Cropwell Pro · 7 neue Werkzeuge in 1.4",
    h1a: "Teilen, erklären, präsentieren.", h1b: "Direkt aus deinen Screenshots.",
    lead: "Pro ergänzt das kostenlose Cropwell um Teil-Links, Videobearbeitung, Schritt-für-Schritt-Anleitungen, Mockups und mehr. Einmal zahlen, kein Abo.",
    demoAlt: "Animation: Cropwell macht einen Screenshot einer Beispiel-App und kopiert einen Teil-Link, der sich nach 3 Tagen selbst löscht",
    demoToast: "Link kopiert", demoExpire: "löscht sich in 3 Tagen",
    stats: [[`${PRO.PRICE} €`, "einmalig, kein Abo"], ["2", "Macs pro Lizenz"], ["3 Tage", "max. Lebensdauer eines Links"], ["14 Tage", "kostenlos testen"]],
    showEyebrow: "So sieht es aus", showH: "Drei Dinge, die Pro in Sekunden erledigt",
    shows: [
      ["link", "Teil-Links, die selbst aufräumen", "Ein Klick: komprimiert, auf unseren Server in Deutschland geladen, kurzer Link in der Zwischenablage. Weg nach 1 h, 24 h oder 3 Tagen."],
      ["steps", "Durchklicken, Anleitung fertig", "Jeder Klick wird ein nummerierter Schritt mit Bild und Satz. Export als PDF, Markdown oder HTML."],
      ["zoom", "Videos, die dorthin zoomen, wo du klickst", "Kürzen, Auto-Zoom auf Klicks, Kamera-Bubble, Mikrofon und eingeblendete Kürzel."],
    ],
    allEyebrow: "Alles in Pro", allH: "Fünfzehn Werkzeuge, eine Lizenz",
    features: [
      ["link", "Teil-Links", "Kurze Links, komprimierte Dateien, nach höchstens 3 Tagen gelöscht."],
      ["video", "Videobearbeitung", "Kürzen, Klick-Zoom, Kamera-Bubble, Mikrofon, Kürzel-Einblendung."],
      ["steps", "Schritt-für-Schritt-Anleitungen", "Klicks werden Schritte. PDF, Markdown oder HTML."],
      ["frame", "Mockups und Marke", "Mac-, Browser- und Geräterahmen, Logo, Vorlagen, ganze Ordner."],
      ["search", "Durchsuchbare Bibliothek", "Jede Aufnahme mit ihrem Text. Tags, Apps, optional iCloud Drive."],
      ["face", "Mehr verbergen", "Gesichter, Namen, Orte, eigene Wörter oder Muster. Automatisch."],
      ["globe", "Übersetzen und beschreiben", "Übersetzung und Alt-Text auf deinem Mac mit Apples Frameworks."],
      ["send", "Senden an", "Slack, GitHub, Linear, Mail, Webhooks, Vorlagen für Dateinamen."],
      ["replay", "Rückspul-Aufnahme", "Sichert die letzten 15–60 Sekunden deines Bildschirms nachträglich mit ⌥⇧⌘B."],
      ["cc", "Untertitel", "Sprache in Videos wird auf deinem Mac zu Untertiteln. SRT, VTT oder eingebrannt."],
      ["bug", "Fehlerberichte", "Screenshot oder Video, Schritte und Systeminfos als GitHub- oder Linear-Ticket."],
      ["table", "Text als Tabelle oder Code", "Screenshot als CSV, Markdown-Tabelle oder eingerückten Code kopieren."],
      ["compare", "Vorher / Nachher", "Schieberegler, nebeneinander oder jede Änderung rot umrandet."],
      ["clean", "Saubere Aufnahmen", "Keine Mitteilungs-Banner, auf Wunsch nur die vordere App."],
      ["stack", "Stapelverarbeitung", "Verbergen, Vorlage, Größe, Format und Namen für viele Bilder auf einmal."],
    ],
    howEyebrow: "Max. 3 Tage", howH: "Wie Teil-Links klein und kurzlebig bleiben",
    how: [["1", "Auf deinem Mac komprimiert", "Bilder max. 2560 px, Videos auf etwa 1,2 Mbit/s umgerechnet."], ["2", "In Deutschland gespeichert", "Unser eigener Server, Metadaten entfernt, Bilder als WebP."], ["3", "Automatisch gelöscht", "Nach 1 h, 24 h oder höchstens 3 Tagen. Keine Sicherungen."]],
    cmpH: "Kostenlos und Pro im Vergleich", cmpCols: ["", "Cropwell", "Pro"],
    cmp: [["Alle Aufnahmearten, Editor, Texterkennung", 1, 1], ["Bildschirmvideo und GIF", 1, 1], ["Verbergen von E-Mails, IBANs, Schlüsseln", 1, 1], ["Teil-Links (max. 3 Tage)", 0, 1], ["Kürzen, Klick-Zoom, Kamera, Mikrofon", 0, 1], ["Schritt-für-Schritt-Anleitungen", 0, 1], ["Mockups, Logo, Vorlagen", 0, 1], ["Bibliothek mit Textsuche", 0, 1], ["Gesichter, Namen, eigene Regeln", 0, 1], ["Übersetzen, Alt-Text, Senden an", 0, 1], ["Rückspul-Aufnahme (letzte 15–60 s)", 0, 1], ["Untertitel, Fehlerberichte", 0, 1], ["Tabellen und Code aus Screenshots", 0, 1], ["Vorher / Nachher, saubere Aufnahmen, Stapel", 0, 1]],
    buyH: "Ein Preis. Für immer deins.", buyItems: ["2 Macs, jederzeit umziehen", "Alle Updates 1.x", "14 Tage kostenlos in der App", "14 Tage Widerrufsrecht"],
  },
}

// Small looping demos for the three "show" cards (pure CSS).
const miniDemos = [
  `<div class="mini share"><div class="m-shot"></div><div class="m-bar"><i></i></div><div class="m-link">${ic("link")}<span>cropwell-share…/FtQs</span></div><div class="m-timer">${ic("clock")}<span>72:00:00</span></div></div>`,
  `<div class="mini guide">${[1, 2, 3, 4].map((n) => `<div class="g-step s${n}"><b>${n}</b><span></span><i></i></div>`).join("")}</div>`,
  `<div class="mini zoom"><div class="z-frame"><div class="z-page"><span></span><span></span><span></span><em></em></div></div><div class="z-ring"></div><div class="z-cam"></div></div>`,
]

export function proLanding(t, ctx) {
  const { head, nav, footer, DMG, esc, apple } = ctx
  const h = PROPAGE[t.lang]
  const home = HOME[t.lang]
  const fine = t.fine
  const root = t.lang === "de" ? "/de/" : "/"
  const ld = [proLd(t, ctx), faqLd(t.faq), crumbs([["Cropwell", ctx.URL_ + root], ["Cropwell Pro", ctx.URL_ + t.path]])].map(ldTag).join("\n")
  return `${head(t, { title: t.title, desc: t.desc, path: t.path, alternates: false, hreflang: [["en", "/pro/"], ["de", "/de/pro/"]], image: "/img/pro-mockup.jpg", ld })}
${nav(t, false)}
<main>
<header class="s-hero"><div class="glow-bg pink" aria-hidden="true"></div><div class="wrap">
<span class="eyebrow-pill rise r1">${ic("sparkle")}<span>${h.badge}</span></span>
<h1 class="rise r2"><span>${h.h1a}</span> <span class="grad">${h.h1b}</span></h1>
<p class="lead rise r3">${h.lead}</p>
<div class="btns center rise r4"><a class="btn primary glow" href="${PRO.CHECKOUT}">${t.buy}</a><a class="btn" href="${DMG}">${apple}${t.try}</a></div>
<p class="small rise r4">${t.priceLine}</p>
${demo(h, true)}
<ul class="stats">${h.stats.map(([b, s]) => `<li class="reveal"><b>${b}</b><span>${s}</span></li>`).join("")}</ul>
</div></header>

<section class="band soft"><div class="wrap">
<div class="s-head reveal"><span class="eyebrow">${h.showEyebrow}</span><h2>${h.showH}</h2></div>
<div class="grid3">
${h.shows.map(([i, n, d], k) => `<div class="fcard show reveal">${miniDemos[k]}<span class="fic">${ic(i)}</span><h3>${n}</h3><p>${d}</p></div>`).join("\n")}
</div>
</div></section>

<section class="band"><div class="wrap">
<div class="s-head reveal"><span class="eyebrow">${h.allEyebrow}</span><h2>${h.allH}</h2></div>
<div class="grid4">
${h.features.map(([i, n, d]) => `<div class="fcard reveal"><span class="fic">${ic(i)}</span><h3>${n}</h3><p>${d}</p></div>`).join("\n")}
</div>
</div></section>

<section class="band soft"><div class="wrap split">
<div class="reveal"><span class="eyebrow">${ic("clock")} ${h.howEyebrow}</span><h2>${h.howH}</h2>
<ol class="timeline">${h.how.map(([n, a, b]) => `<li class="reveal"><b>${n}</b><div><h3>${a}</h3><p>${b}</p></div></li>`).join("")}</ol></div>
<img class="frame reveal" src="/img/pro-mockup.jpg" width="1800" height="1106" alt="${esc(t.shots[0][3])}" loading="lazy">
</div></section>

<section class="band"><div class="wrap">
<div class="s-head center reveal"><h2>${h.cmpH}</h2></div>
<div class="cmp reveal"><table><thead><tr>${h.cmpCols.map((c, i) => `<th${i === 2 ? ' class="hot"' : ""}>${c}</th>`).join("")}</tr></thead><tbody>
${h.cmp.map(([n, a, b]) => `<tr><td>${n}</td><td>${a ? ic("check") : "<span class=\"no\">–</span>"}</td><td class="hot">${b ? ic("check") : ""}</td></tr>`).join("\n")}
</tbody></table></div>
</div></section>

<section class="band soft" id="buy"><div class="wrap">
<div class="buy reveal"><div><span class="eyebrow">Cropwell Pro</span><h2>${h.buyH}</h2>
<ul class="checks">${h.buyItems.map((i) => `<li>${ic("check")}${i}</li>`).join("")}</ul></div>
<div class="buy-card"><div class="amount"><b>${home.pro.price}</b><span>${home.pro.per}</span></div>
<a class="btn primary glow wide" href="${PRO.CHECKOUT}">${t.buy}</a><a class="btn wide" href="${DMG}">${t.try}</a>
<p class="small">${fine}</p></div></div>
</div></section>

<section class="band"><div class="wrap">${faq(t.faqH, t.faq)}</div></section>
</main>
${footer(t)}`
}

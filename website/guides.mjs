// How-to guides for search: one page per task people search for, in English and German.
// Every step matches the real app (shortcuts, button names). Rendered by build.mjs with the same shell.

export const GUIDES = [
  {
    slug: { en: "scrolling-screenshot-mac", de: "scrollenden-screenshot-mac" },
    img: "/img/hero.jpg",
    en: {
      title: "How to take a scrolling screenshot on Mac (free)",
      desc: "Capture a whole web page, chat or document as one long image on macOS. Free with Cropwell: press ⇧⌘7, select the area, scroll or use Auto-Scroll, done.",
      h1: "How to take a scrolling screenshot on a Mac",
      lead: "macOS can't capture more than one screen at a time on its own. Cropwell, a free and open-source screenshot app, stitches a scrolling area into one long image.",
      steps: [
        ["Install Cropwell", "Download Cropwell, drag it to Applications and open it. Allow Screen Recording when macOS asks."],
        ["Press ⇧⌘7", "This starts Scrolling Capture. You can change the shortcut in Settings › Shortcuts."],
        ["Select the scrolling area", "Drag a frame around the part of the window that scrolls, for example the content of a web page."],
        ["Scroll down slowly", "Cropwell takes a frame while you scroll and stitches them together. Or click Auto-Scroll and Cropwell scrolls for you (needs the Accessibility permission)."],
        ["Click Done", "The long image appears in the preview at the bottom of the screen. Click it to mark it up, or drag it into any app."],
      ],
      tips: ["Scroll at an even speed for clean seams.", "Leave sticky headers outside the frame, so they don't repeat.", "Very long pages: Auto-Scroll is steadier than a trackpad."],
      faq: [
        ["Can macOS take a scrolling screenshot by itself?", "No. The built-in Screenshot tool (⇧⌘5) captures what is visible. For a long page you need an app such as Cropwell."],
        ["Does it work in every app?", "It works in any window that scrolls vertically: browsers, chats, PDFs, code editors and documents."],
        ["Is it free?", "Yes. Scrolling Capture is part of the free, open-source Cropwell app."],
      ],
    },
    de: {
      title: "Scrollenden Screenshot am Mac machen (kostenlos)",
      desc: "Ganze Webseite, Chat oder Dokument als ein langes Bild am Mac aufnehmen. Kostenlos mit Cropwell: ⇧⌘7 drücken, Bereich wählen, scrollen oder Auto-Scroll, fertig.",
      h1: "Scrollenden Screenshot am Mac machen",
      lead: "macOS nimmt von sich aus nur auf, was gerade sichtbar ist. Cropwell, eine kostenlose Open-Source-App, setzt einen scrollenden Bereich zu einem langen Bild zusammen.",
      steps: [
        ["Cropwell installieren", "Cropwell laden, in den Programme-Ordner ziehen und öffnen. Bildschirmaufnahme erlauben, wenn macOS fragt."],
        ["⇧⌘7 drücken", "Damit startet die scrollende Aufnahme. Den Kurzbefehl kannst du unter Einstellungen › Kurzbefehle ändern."],
        ["Scrollenden Bereich wählen", "Einen Rahmen um den Teil des Fensters ziehen, der scrollt, zum Beispiel den Inhalt einer Webseite."],
        ["Langsam nach unten scrollen", "Cropwell nimmt beim Scrollen Bilder auf und setzt sie zusammen. Oder auf Auto-Scroll klicken, dann scrollt Cropwell selbst (braucht die Bedienungshilfen-Freigabe)."],
        ["Auf Fertig klicken", "Das lange Bild erscheint in der Vorschau unten am Bildschirm. Anklicken zum Markieren oder direkt in eine App ziehen."],
      ],
      tips: ["Gleichmäßig scrollen, dann werden die Übergänge sauber.", "Feste Kopfzeilen außerhalb des Rahmens lassen, sonst wiederholen sie sich.", "Sehr lange Seiten: Auto-Scroll ist gleichmäßiger als das Trackpad."],
      faq: [
        ["Kann macOS selbst scrollende Screenshots?", "Nein. Das eingebaute Bildschirmfoto-Werkzeug (⇧⌘5) nimmt nur den sichtbaren Teil auf. Für lange Seiten brauchst du eine App wie Cropwell."],
        ["Klappt das in jeder App?", "In jedem Fenster, das senkrecht scrollt: Browser, Chats, PDFs, Code-Editoren und Dokumente."],
        ["Ist das kostenlos?", "Ja. Die scrollende Aufnahme gehört zur kostenlosen Open-Source-App Cropwell."],
      ],
    },
  },
  {
    slug: { en: "copy-text-from-screen-mac", de: "text-vom-bildschirm-kopieren-mac" },
    img: "/img/annotated.jpg",
    en: {
      title: "How to copy text from a screenshot or image on Mac (OCR)",
      desc: "Copy text from any picture, video, PDF or app on your Mac in one step. Free with Cropwell: press ⇧⌘8, select the text, paste. Runs on your Mac, QR codes too.",
      h1: "How to copy text from anything on your Mac screen",
      lead: "Some text can't be selected: inside images, videos, screenshots, error dialogs or locked PDFs. Cropwell reads it with on-device text recognition and puts it on your clipboard.",
      steps: [
        ["Install and open Cropwell", "Download Cropwell for free and allow Screen Recording when asked."],
        ["Press ⇧⌘8", "This starts Text (OCR) capture."],
        ["Select the text", "Drag a frame around the words you need. It can be any part of any app."],
        ["Paste it", "The recognised text is on your clipboard right away. Press ⌘V wherever you need it."],
      ],
      tips: ["Select a little margin around the text for the best result.", "QR codes and barcodes are read too, and their content is copied.", "Recognition uses Apple's Vision framework on your Mac; nothing is uploaded."],
      faq: [
        ["Does this work offline?", "Yes. Text recognition runs on your Mac with Apple's Vision framework. Nothing leaves your computer."],
        ["Which languages are recognised?", "The languages supported by macOS text recognition, including English and German."],
        ["Can I copy text from a screenshot I already took?", "Open the image on screen and use ⇧⌘8 on it, the same way as on any other window."],
      ],
    },
    de: {
      title: "Text aus Screenshot oder Bild am Mac kopieren (OCR)",
      desc: "Text aus jedem Bild, Video, PDF oder jeder App am Mac kopieren. Kostenlos mit Cropwell: ⇧⌘8 drücken, Text auswählen, einfügen. Läuft auf dem Mac, auch QR-Codes.",
      h1: "Text von überall auf dem Mac-Bildschirm kopieren",
      lead: "Manchen Text kann man nicht markieren: in Bildern, Videos, Screenshots, Fehlermeldungen oder gesperrten PDFs. Cropwell liest ihn mit Texterkennung direkt auf dem Mac und legt ihn in die Zwischenablage.",
      steps: [
        ["Cropwell installieren und öffnen", "Cropwell kostenlos laden und Bildschirmaufnahme erlauben, wenn macOS fragt."],
        ["⇧⌘8 drücken", "Damit startet die Texterkennung."],
        ["Text auswählen", "Einen Rahmen um die Wörter ziehen. Das geht in jeder App."],
        ["Einfügen", "Der erkannte Text liegt sofort in der Zwischenablage. Mit ⌘V einfügen, wo du ihn brauchst."],
      ],
      tips: ["Etwas Rand um den Text mit auswählen, das hilft der Erkennung.", "QR-Codes und Barcodes werden auch gelesen, ihr Inhalt wird kopiert.", "Die Erkennung nutzt Apples Vision auf deinem Mac; nichts wird hochgeladen."],
      faq: [
        ["Geht das offline?", "Ja. Die Texterkennung läuft mit Apples Vision auf deinem Mac. Nichts verlässt den Computer."],
        ["Welche Sprachen werden erkannt?", "Die Sprachen, die die Texterkennung von macOS kann, darunter Deutsch und Englisch."],
        ["Geht das auch mit einem alten Screenshot?", "Bild auf dem Bildschirm öffnen und ⇧⌘8 darauf anwenden, wie bei jedem anderen Fenster."],
      ],
    },
  },
  {
    slug: { en: "blur-sensitive-info-screenshot-mac", de: "screenshot-verpixeln-mac" },
    img: "/img/redact-after.png",
    en: {
      title: "How to blur or hide private info in a screenshot on Mac",
      desc: "Hide e-mail addresses, phone numbers, IBANs and API keys in a Mac screenshot with one click. Free with Cropwell: capture, open the editor, click Hide sensitive data.",
      h1: "How to hide private data in a screenshot on a Mac",
      lead: "Screenshots often show more than you meant to share: an e-mail address, a phone number, a bank account or an API key. Cropwell finds these on your Mac and covers them in one click.",
      steps: [
        ["Take a screenshot with Cropwell", "Press ⇧⌘2 and select an area. The preview appears at the bottom of the screen."],
        ["Open the editor", "Click the preview."],
        ["Click Hide sensitive data", "The eye-with-a-slash button looks for e-mail addresses, phone numbers, IBANs, card numbers, IP addresses and long keys, and covers every match."],
        ["Check and add more by hand", "Use the blur or pixelate tool for anything else, such as faces or names, then copy or save."],
      ],
      tips: ["Always look over the result before you share it; automatic detection can miss unusual formats.", "Short numbers such as prices and dates are left alone on purpose.", "Everything happens on your Mac; the image is not uploaded."],
      faq: [
        ["What does Cropwell detect?", "E-mail addresses, phone numbers, IBANs, card numbers, IPv4 addresses and long secrets or tokens such as API keys."],
        ["Is the blur reversible?", "Covered areas are flattened into the exported image, so the original text is not in the file you share."],
        ["Is this a paid feature?", "No. One-click redaction is free. Cropwell Pro adds more redaction options."],
      ],
    },
    de: {
      title: "Screenshot am Mac verpixeln: private Daten verbergen",
      desc: "E-Mail-Adressen, Telefonnummern, IBANs und API-Schlüssel im Mac-Screenshot per Klick verbergen. Kostenlos mit Cropwell: aufnehmen, Editor öffnen, verbergen.",
      h1: "Private Daten im Screenshot am Mac verbergen",
      lead: "Screenshots zeigen oft mehr als gewollt: eine E-Mail-Adresse, eine Telefonnummer, ein Konto oder einen API-Schlüssel. Cropwell findet das auf deinem Mac und deckt es mit einem Klick ab.",
      steps: [
        ["Screenshot mit Cropwell machen", "⇧⌘2 drücken und einen Bereich wählen. Unten am Bildschirm erscheint die Vorschau."],
        ["Editor öffnen", "Auf die Vorschau klicken."],
        ["Sensible Daten verbergen", "Der Knopf mit dem durchgestrichenen Auge sucht E-Mail-Adressen, Telefonnummern, IBANs, Kartennummern, IP-Adressen und lange Schlüssel und deckt jeden Treffer ab."],
        ["Prüfen und von Hand ergänzen", "Mit Weichzeichnen oder Verpixeln weitere Stellen abdecken, zum Beispiel Gesichter oder Namen, dann kopieren oder sichern."],
      ],
      tips: ["Ergebnis vor dem Teilen immer ansehen; ungewöhnliche Formate erkennt die Automatik nicht immer.", "Kurze Zahlen wie Preise und Daten bleiben absichtlich stehen.", "Alles passiert auf deinem Mac; das Bild wird nicht hochgeladen."],
      faq: [
        ["Was erkennt Cropwell?", "E-Mail-Adressen, Telefonnummern, IBANs, Kartennummern, IPv4-Adressen und lange Geheimnisse wie API-Schlüssel."],
        ["Kann man das Verpixeln rückgängig machen?", "Die abgedeckten Stellen werden beim Export ins Bild eingerechnet. Der Originaltext steht nicht in der Datei, die du teilst."],
        ["Kostet das etwas?", "Nein. Das Verbergen per Klick ist kostenlos. Cropwell Pro bringt weitere Optionen dazu."],
      ],
    },
  },
  {
    slug: { en: "record-screen-gif-mac", de: "bildschirm-als-gif-aufnehmen-mac" },
    img: "/img/settings-recording.png",
    en: {
      title: "How to record your Mac screen as a GIF (free)",
      desc: "Record part of your Mac screen and turn it into a GIF in one click. Free with Cropwell: press ⌥⇧⌘R, select an area, stop, click GIF. Click rings included.",
      h1: "How to record your Mac screen and make a GIF",
      lead: "A short GIF often explains a bug or a feature better than words. Cropwell records an area of your screen as MP4 and turns it into a GIF with one click.",
      steps: [
        ["Press ⌥⇧⌘R", "This starts Screen Recording in Cropwell."],
        ["Select the area", "Drag a frame around what you want to show."],
        ["Show what you want", "Clicks are marked with rings, so viewers can follow along."],
        ["Stop the recording", "Click Stop. A card shows the finished MP4."],
        ["Click GIF", "Cropwell makes a GIF next to the video. Copy it or drag it into a chat, ticket or document."],
      ],
      tips: ["Keep GIFs short, 5 to 15 seconds, so the file stays small.", "Record a smaller area for sharper, lighter GIFs.", "Cropwell Pro adds video editing with click zoom."],
      faq: [
        ["Can it record sound?", "Yes, the sound your Mac plays (not the microphone): turn on Record system audio in Settings › Recording. The MP4 keeps it; a GIF never has sound."],
        ["How do I find the video?", "The card after recording has Show (in Finder), Copy and GIF buttons."],
        ["Is there a watermark?", "No. Cropwell adds no watermark."],
      ],
    },
    de: {
      title: "Mac-Bildschirm als GIF aufnehmen (kostenlos)",
      desc: "Einen Teil des Mac-Bildschirms aufnehmen und per Klick als GIF sichern. Kostenlos mit Cropwell: ⌥⇧⌘R drücken, Bereich wählen, stoppen, GIF klicken. Mit Klick-Ringen.",
      h1: "Mac-Bildschirm aufnehmen und als GIF sichern",
      lead: "Ein kurzes GIF erklärt einen Fehler oder eine Funktion oft besser als Worte. Cropwell nimmt einen Bereich als MP4 auf und macht daraus per Klick ein GIF.",
      steps: [
        ["⌥⇧⌘R drücken", "Damit startet das Bildschirmvideo in Cropwell."],
        ["Bereich wählen", "Einen Rahmen um das ziehen, was du zeigen willst."],
        ["Vorführen", "Klicks werden mit Ringen markiert, so können andere gut folgen."],
        ["Aufnahme stoppen", "Auf Stopp klicken. Eine Karte zeigt das fertige MP4."],
        ["Auf GIF klicken", "Cropwell legt ein GIF neben das Video. Kopieren oder in Chat, Ticket oder Dokument ziehen."],
      ],
      tips: ["GIFs kurz halten, 5 bis 15 Sekunden, dann bleibt die Datei klein.", "Kleinerer Bereich ergibt schärfere, leichtere GIFs.", "Cropwell Pro bringt Videobearbeitung mit Klick-Zoom."],
      faq: [
        ["Wird Ton aufgenommen?", "Ja, der Ton, den dein Mac abspielt (nicht das Mikrofon): unter Einstellungen › Aufnahme Systemaudio aufnehmen einschalten. Das MP4 behält ihn; ein GIF hat nie Ton."],
        ["Wo finde ich das Video?", "Die Karte nach der Aufnahme hat die Knöpfe Zeigen (im Finder), Kopieren und GIF."],
        ["Gibt es ein Wasserzeichen?", "Nein. Cropwell fügt kein Wasserzeichen hinzu."],
      ],
    },
  },
]

const L = {
  en: { root: "/guides/", hub: "Guides", hubTitle: "Mac screenshot guides – Cropwell", hubDesc: "Step-by-step guides for screenshots on Mac: scrolling screenshots, copying text from the screen, hiding private data, recording GIFs. Free with Cropwell.", hubH1: "Screenshot guides for Mac", hubLead: "Short, practical guides for the things macOS doesn't do on its own.", steps: "Steps", tips: "Tips", faq: "Questions", time: "Takes about a minute", cta: "Download Cropwell free", ctaSub: "macOS 14 or later · open source (MIT) · no account", more: "More guides", home: "Home", read: "Read guide" },
  de: { root: "/de/anleitungen/", hub: "Anleitungen", hubTitle: "Screenshot-Anleitungen für den Mac – Cropwell", hubDesc: "Schritt-für-Schritt-Anleitungen für Screenshots am Mac: scrollende Screenshots, Text vom Bildschirm kopieren, Daten verbergen, GIFs aufnehmen. Kostenlos mit Cropwell.", hubH1: "Screenshot-Anleitungen für den Mac", hubLead: "Kurze, praktische Anleitungen für das, was macOS allein nicht kann.", steps: "Schritte", tips: "Tipps", faq: "Fragen", time: "Dauert etwa eine Minute", cta: "Cropwell kostenlos laden", ctaSub: "macOS 14 oder neuer · Open Source (MIT) · ohne Konto", more: "Weitere Anleitungen", home: "Start", read: "Anleitung lesen" },
}

const ld = (o) => `<script type="application/ld+json">${JSON.stringify(o).replace(/</g, "\\u003c")}</script>`

export function guidePages(T, ctx) {
  const { head, nav, footer, DMG, esc, URL_ } = ctx
  const out = []
  for (const lang of ["en", "de"]) {
    const t = T[lang], l = L[lang], home = lang === "de" ? "/de/" : "/"
    // Hub page
    const hubAlt = [["en", L.en.root], ["de", L.de.root]]
    const hubLd = [
      { "@context": "https://schema.org", "@type": "CollectionPage", name: l.hubH1, url: URL_ + l.root, inLanguage: lang,
        hasPart: GUIDES.map((g) => ({ "@type": "Article", headline: g[lang].h1, url: `${URL_}${l.root}${g.slug[lang]}/` })) },
      { "@context": "https://schema.org", "@type": "BreadcrumbList", itemListElement: [
        { "@type": "ListItem", position: 1, name: "Cropwell", item: URL_ + home },
        { "@type": "ListItem", position: 2, name: l.hub, item: URL_ + l.root }] },
    ]
    out.push([l.root.slice(1, -1), `${head(t, { title: l.hubTitle, desc: l.hubDesc, path: l.root, alternates: false, hreflang: hubAlt, ld: hubLd.map(ld).join("\n") })}
${nav({ ...t, other: lang === "de" ? L.en.root : L.de.root }, false)}
<main>
<header class="s-hero small-hero"><div class="glow-bg" aria-hidden="true"></div><div class="wrap">
<p class="crumbs"><a href="${home}">Cropwell</a> › <span>${l.hub}</span></p>
<h1 class="rise r1">${l.hubH1}</h1><p class="lead rise r2">${l.hubLead}</p></div></header>
<section class="band"><div class="wrap"><div class="guide-grid">
${GUIDES.map((g) => `<a class="guide-card reveal" href="${l.root}${g.slug[lang]}/"><h2>${esc(g[lang].h1)}</h2><p>${esc(g[lang].desc)}</p><span class="more">${l.read} →</span></a>`).join("\n")}
</div></div></section>
</main>
${footer(t)}`])
    // Guide pages
    for (const g of GUIDES) {
      const c = g[lang]
      const path = `${l.root}${g.slug[lang]}/`
      const alt = [["en", `${L.en.root}${g.slug.en}/`], ["de", `${L.de.root}${g.slug.de}/`]]
      const blocks = [
        { "@context": "https://schema.org", "@type": "HowTo", name: c.h1, description: c.desc, inLanguage: lang, totalTime: "PT1M",
          image: URL_ + g.img, tool: { "@type": "HowToTool", name: "Cropwell (macOS)" },
          step: c.steps.map(([n, txt], i) => ({ "@type": "HowToStep", position: i + 1, name: n, text: txt, url: `${URL_}${path}#step-${i + 1}` })) },
        { "@context": "https://schema.org", "@type": "FAQPage", mainEntity: c.faq.map(([q, a]) => ({ "@type": "Question", name: q, acceptedAnswer: { "@type": "Answer", text: a } })) },
        { "@context": "https://schema.org", "@type": "BreadcrumbList", itemListElement: [
          { "@type": "ListItem", position: 1, name: "Cropwell", item: URL_ + home },
          { "@type": "ListItem", position: 2, name: l.hub, item: URL_ + l.root },
          { "@type": "ListItem", position: 3, name: c.h1, item: URL_ + path }] },
      ]
      const others = GUIDES.filter((x) => x !== g)
      out.push([path.slice(1, -1), `${head(t, { title: `${c.title} – Cropwell`, desc: c.desc, path, alternates: false, hreflang: alt, image: g.img, type: "article", ld: blocks.map(ld).join("\n") })}
${nav({ ...t, other: alt[lang === "en" ? 1 : 0][1] }, false)}
<main>
<article>
<header class="s-hero small-hero"><div class="glow-bg" aria-hidden="true"></div><div class="wrap">
<p class="crumbs"><a href="${home}">Cropwell</a> › <a href="${l.root}">${l.hub}</a></p>
<h1 class="rise r1">${esc(c.h1)}</h1>
<p class="lead rise r2">${esc(c.lead)}</p>
<p class="small rise r3">${l.time}</p>
<div class="btns center rise r4"><a class="btn primary glow" href="${DMG}">${l.cta}</a></div>
</div></header>
<section class="band"><div class="wrap narrow">
<h2 class="reveal">${l.steps}</h2>
<ol class="howto">${c.steps.map(([n, txt], i) => `<li id="step-${i + 1}" class="reveal"><b>${esc(n)}</b><p>${esc(txt)}</p></li>`).join("")}</ol>
<figure class="guide-shot reveal"><img src="${g.img}" alt="${esc(c.h1)} – Cropwell" loading="lazy" decoding="async"></figure>
<h2 class="reveal">${l.tips}</h2>
<ul class="checks">${c.tips.map((x) => `<li>${esc(x)}</li>`).join("")}</ul>
<div class="faq"><h2 class="reveal">${l.faq}</h2>
${c.faq.map(([q, a]) => `<details class="reveal"><summary>${esc(q)}</summary><p>${esc(a)}</p></details>`).join("\n")}</div>
<h2 class="reveal">${l.more}</h2>
<ul class="more-guides">${others.map((o) => `<li><a href="${l.root}${o.slug[lang]}/">${esc(o[lang].h1)}</a></li>`).join("")}</ul>
</div></section>
<section class="band cta-band"><div class="wrap center"><h2>${l.cta}</h2><p class="small">${l.ctaSub}</p><div class="btns center"><a class="btn primary glow" href="${DMG}">${l.cta}</a><a class="btn" href="${home}">Cropwell</a></div></div></section>
</article>
</main>
${footer(t)}`])
    }
  }
  return out
}

export const guideUrls = () => [L.en.root, L.de.root, ...GUIDES.flatMap((g) => [`${L.en.root}${g.slug.en}/`, `${L.de.root}${g.slug.de}/`])]
export const guideAlternates = () => [[L.en.root, L.de.root], ...GUIDES.map((g) => [`${L.en.root}${g.slug.en}/`, `${L.de.root}${g.slug.de}/`])]
export const GUIDE_LINKS = { en: { href: L.en.root, label: L.en.hub }, de: { href: L.de.root, label: L.de.hub } }

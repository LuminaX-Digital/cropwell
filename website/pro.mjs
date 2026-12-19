// Cropwell Pro: product page (EN /pro/, DE /de/pro/), thank-you page, license terms, withdrawal pages.
// Sold by Dodo Payments as merchant of record (pattern: knurl-site / unstuck-site). Provider: LuminaX Digital ("wir").

export const PRO = {
  PRICE: "24",
  PRODUCT_KEY: "cropwell",
  // Dodo live product "Cropwell Pro" (license key entitlement, 2 activations).
  CHECKOUT: "https://checkout.dodopayments.com/buy/pdt_0NuRVicbwIKYxyaqORaoe?quantity=1&redirect_url=https://cropwell.luminaxdigital.com/pro/thanks/",
  WITHDRAW_ENDPOINT: "https://apps.luminaxdigital.com/api/widerruf",
}

export const PRO_T = {
  en: {
    path: "/pro/", other: "/de/pro/",
    title: "Cropwell Pro – share links, Instant Replay, captions, guides and more",
    desc: `Cropwell Pro adds share links, Instant Replay, captions, bug reports, step-by-step guides, mockups, tables from screenshots and batch processing. €${PRO.PRICE} once for 2 Macs, 14 days free.`,
    h1: "Cropwell Pro",
    lead: "Everything in Cropwell stays free. Pro adds the tools for sharing, teaching and presenting, inside the same app.",
    buy: `Buy for €${PRO.PRICE}`, try: "Try 14 days free",
    priceLine: `€${PRO.PRICE} once · 2 Macs · all 1.x updates · no subscription, no account`,
    trial: "Download Cropwell: Pro is on for 14 days with every feature. Share links need an activated license.",
    features: [
      ["Share links", "One click uploads a capture or video and copies a short link. Files are compressed and deleted after at most 3 days (or 1 h / 24 h, your choice). Our server is in Germany."],
      ["Video editing", "Trim, zoom in on every click automatically, a camera bubble, your microphone and the shortcuts you press. Export MP4, GIF or a link."],
      ["Step-by-step guides", "Every click becomes a numbered step with a screenshot and a sentence like “Click Save in Pages”. Edit, then export PDF, Markdown or HTML."],
      ["Mockups and brand", "Mac, browser and device frames, your logo as a watermark, saved templates and batch beautify for a whole folder."],
      ["Searchable library", "Every capture is kept with the text inside it. Search by words, app or tag; optional iCloud Drive folder for all your Macs."],
      ["More redaction", "Faces, names, places and your own words or patterns, automatically on every capture or for a folder of images."],
      ["Translate and describe", "Translate the text in a screenshot and write alt text, on your Mac with Apple Translation and Apple Intelligence."],
      ["Send to", "Slack, GitHub and Linear issues, Mail, any webhook (n8n, Zapier, Make) and file name templates."],
      ["Instant Replay", "Something odd just happened? ⌥⇧⌘B saves the last 15, 30 or 60 seconds of your screen as a video. Off by default; kept only in a temporary folder on your Mac."],
      ["Captions", "Speech in a recording becomes captions with Apple's on-device recognition. Correct them, then save SRT and VTT or export an MP4 with the captions burned in."],
      ["Bug reports", "A screenshot or video, what happened, the steps and system info (macOS, Mac, displays, app version) as a GitHub or Linear issue, as Markdown or as a folder."],
      ["Text as table or code", "Copy what's in a screenshot as a CSV for Excel and Numbers, a Markdown table, Markdown text or a code block that keeps its indentation."],
      ["Before / after", "Compare two captures with a slider, side by side, or with every changed area outlined in red. Copy or save the result."],
      ["Clean captures", "Notification banners never end up in screenshots or videos. Optionally only the front app: other windows and desktop icons are left out, the wallpaper stays."],
      ["Batch processing", "Drop many images: hide sensitive data, apply a background template, resize, convert to PNG, JPEG or HEIC and rename. Originals stay untouched."],
    ],
    shots: [
      ["/img/pro-mockup.jpg", 1800, 1106, "A sample release page in a browser frame with a logo watermark on a dark background"],
      ["/img/pro-settings.png", 780, 618, "Cropwell Pro settings: license, share links deleted after 3 days, screen recording options"],
    ],
    faqH: "Questions",
    faq: [
      ["What stays free?", "Everything Cropwell does today: all capture modes, the editor, backgrounds, recording, OCR and redaction of e-mails, IBANs and keys. The open-source app on GitHub keeps working without Pro."],
      ["What leaves my Mac?", "Only what you share. The license check sends your key and your Mac's name to Dodo Payments. A share link uploads that one file to our server in Germany, where it is deleted after at most 3 days. Translation, alt text, captions, Instant Replay, redaction and the library run on your Mac."],
      ["Can I move the license?", "Yes. One key works on 2 Macs at a time. Free a Mac in Settings › Cropwell Pro and activate it on another."],
      ["What if I change my mind?", "You can withdraw within 14 days, even after activating, and get your money back."],
    ],
    fine: `Prices include tax. Sold by Dodo Payments as merchant of record. 14-day right of withdrawal, even after activation: <a href="/widerrufsbelehrung/">details</a> · <a href="/lizenz/">license terms</a>`,
    thanksTitle: "Thank you – Cropwell Pro",
    thanks: `<h1>Thank you!</h1><p class="lead">Your license key is on its way by email from Dodo Payments. Open Cropwell, go to <b>Settings › Cropwell Pro</b> and paste the key. One key works on 2 Macs.</p>`,
  },
  de: {
    path: "/de/pro/", other: "/pro/",
    title: "Cropwell Pro – Teil-Links, Rückspul-Aufnahme, Untertitel und mehr",
    desc: `Cropwell Pro ergänzt Teil-Links, Rückspul-Aufnahme, Untertitel, Fehlerberichte, Anleitungen, Mockups, Tabellen aus Screenshots und Stapelverarbeitung. ${PRO.PRICE} € einmalig für 2 Macs, 14 Tage kostenlos.`,
    h1: "Cropwell Pro",
    lead: "Alles in Cropwell bleibt kostenlos. Pro bringt die Werkzeuge zum Teilen, Erklären und Präsentieren, in derselben App.",
    buy: `Für ${PRO.PRICE} € kaufen`, try: "14 Tage kostenlos testen",
    priceLine: `${PRO.PRICE} € einmalig · 2 Macs · alle Updates 1.x · kein Abo, kein Konto`,
    trial: "Cropwell laden: Pro ist 14 Tage mit allen Funktionen an. Teil-Links brauchen eine aktivierte Lizenz.",
    features: [
      ["Teil-Links", "Ein Klick lädt eine Aufnahme oder ein Video hoch und kopiert einen kurzen Link. Dateien werden komprimiert und nach höchstens 3 Tagen gelöscht (oder nach 1 h / 24 h, wie du willst). Unser Server steht in Deutschland."],
      ["Videobearbeitung", "Kürzen, bei jedem Klick automatisch hineinzoomen, Kamera-Bubble, Mikrofon und eingeblendete Tastenkürzel. Export als MP4, GIF oder Link."],
      ["Schritt-für-Schritt-Anleitungen", "Jeder Klick wird ein nummerierter Schritt mit Bild und einem Satz wie „„Sichern“ in Pages klicken“. Bearbeiten, dann als PDF, Markdown oder HTML exportieren."],
      ["Mockups und Marke", "Mac-, Browser- und Geräterahmen, dein Logo als Wasserzeichen, gespeicherte Vorlagen und Verschönern für einen ganzen Ordner."],
      ["Durchsuchbare Bibliothek", "Jede Aufnahme bleibt mit dem Text darin erhalten. Suche nach Wörtern, App oder Tag; optional als iCloud-Drive-Ordner für alle deine Macs."],
      ["Mehr verbergen", "Gesichter, Namen, Orte und eigene Wörter oder Muster, automatisch bei jeder Aufnahme oder für einen Ordner voller Bilder."],
      ["Übersetzen und beschreiben", "Text im Screenshot übersetzen und Alt-Text schreiben, auf deinem Mac mit Apple Übersetzen und Apple Intelligence."],
      ["Senden an", "Slack, GitHub- und Linear-Issues, Mail, jeder Webhook (n8n, Zapier, Make) und Vorlagen für Dateinamen."],
      ["Rückspul-Aufnahme", "Gerade ist etwas Seltsames passiert? ⌥⇧⌘B sichert die letzten 15, 30 oder 60 Sekunden deines Bildschirms als Video. Standardmäßig aus; liegt nur in einem temporären Ordner auf deinem Mac."],
      ["Untertitel", "Sprache in einem Video wird mit Apples Spracherkennung auf dem Mac zu Untertiteln. Korrigieren, dann als SRT und VTT sichern oder als MP4 mit eingebrannten Untertiteln exportieren."],
      ["Fehlerberichte", "Screenshot oder Video, was passiert ist, die Schritte und Systeminfos (macOS, Mac, Bildschirme, App-Version) als GitHub- oder Linear-Ticket, als Markdown oder als Ordner."],
      ["Text als Tabelle oder Code", "Den Inhalt eines Screenshots als CSV für Excel und Numbers, als Markdown-Tabelle, als Markdown-Text oder als Codeblock mit Einrückung kopieren."],
      ["Vorher / Nachher", "Zwei Aufnahmen mit Schieberegler, nebeneinander oder mit rot umrandeten Änderungen vergleichen. Ergebnis kopieren oder sichern."],
      ["Saubere Aufnahmen", "Mitteilungs-Banner landen nie in Screenshots oder Videos. Auf Wunsch nur die vordere App: andere Fenster und Schreibtisch-Symbole fehlen, das Hintergrundbild bleibt."],
      ["Stapelverarbeitung", "Viele Bilder hineinziehen: sensible Daten verbergen, Hintergrund-Vorlage anwenden, Größe ändern, in PNG, JPEG oder HEIC umwandeln und umbenennen. Originale bleiben unverändert."],
    ],
    shots: [
      ["/img/pro-mockup.jpg", 1800, 1106, "Eine Beispiel-Release-Seite im Browser-Rahmen mit Logo als Wasserzeichen auf dunklem Hintergrund"],
      ["/img/pro-settings.png", 780, 618, "Einstellungen von Cropwell Pro: Lizenz, Teil-Links werden nach 3 Tagen gelöscht, Optionen für Bildschirmvideo"],
    ],
    faqH: "Fragen",
    faq: [
      ["Was bleibt kostenlos?", "Alles, was Cropwell heute kann: alle Aufnahmearten, der Editor, Hintergründe, Video, Texterkennung und das Verbergen von E-Mails, IBANs und Schlüsseln. Die Open-Source-App auf GitHub funktioniert weiter ohne Pro."],
      ["Was verlässt meinen Mac?", "Nur was du teilst. Die Lizenzprüfung schickt deinen Schlüssel und den Namen deines Macs an Dodo Payments. Ein Teil-Link lädt genau diese eine Datei auf unseren Server in Deutschland, wo sie nach höchstens 3 Tagen gelöscht wird. Übersetzen, Alt-Text, Untertitel, Rückspul-Aufnahme, Verbergen und die Bibliothek laufen auf deinem Mac."],
      ["Kann ich die Lizenz umziehen?", "Ja. Ein Schlüssel gilt für 2 Macs gleichzeitig. Gib einen Mac unter Einstellungen › Cropwell Pro frei und aktiviere ihn auf einem anderen."],
      ["Und wenn ich es mir anders überlege?", "Du kannst innerhalb von 14 Tagen widerrufen, auch nach dem Aktivieren, und bekommst dein Geld zurück."],
    ],
    fine: `Preise inkl. Steuern. Verkauf über Dodo Payments als Händler (Merchant of Record). 14 Tage Widerrufsrecht, auch nach dem Aktivieren: <a href="/widerrufsbelehrung/">Details</a> · <a href="/lizenz/">Lizenzbedingungen</a>`,
  },
}

export function proPage(t, { head, nav, footer, DMG, esc }) {
  return `${head(t, { title: t.title, desc: t.desc, path: t.path, alternates: false, hreflang: [["en", "/pro/"], ["de", "/de/pro/"]] })}
${nav(t, false)}
<main>
<header class="hero"><div class="wrap">
<img class="icon" src="/img/icon.png" alt="Cropwell app icon" width="96" height="96">
<h1>${t.h1}</h1>
<p class="lead">${t.lead}</p>
<div class="btns"><a class="btn primary" href="${PRO.CHECKOUT}">${t.buy}</a><a class="btn" href="${DMG}">${t.try}</a></div>
<p class="small">${t.priceLine}</p>
<p class="small">${t.trial}</p>
</div></header>
<section class="band soft"><div class="wrap">
<div class="modes">
${t.features.map(([n, d]) => `<div class="mode"><h3>${n}</h3><span></span><p>${d}</p></div>`).join("\n")}
</div>
</div></section>
<section class="band"><div class="wrap split">
<img class="frame" src="${t.shots[0][0]}" width="${t.shots[0][1]}" height="${t.shots[0][2]}" alt="${esc(t.shots[0][3])}" loading="lazy">
<img class="plain" src="${t.shots[1][0]}" width="${t.shots[1][1]}" height="${t.shots[1][2]}" alt="${esc(t.shots[1][3])}" loading="lazy">
</div></section>
<section class="band soft"><div class="wrap">
<div class="head"><h2>${t.faqH}</h2></div>
<div class="perm">
${t.faq.map(([q, a]) => `<div><h3>${q}</h3><p>${a}</p></div>`).join("\n")}
</div>
</div></section>
<section class="band cta"><div class="wrap">
<h2>${t.h1} · ${t.lang === "de" ? `${PRO.PRICE} €` : `€${PRO.PRICE}`}</h2>
<div class="btns"><a class="btn primary" href="${PRO.CHECKOUT}">${t.buy}</a><a class="btn" href="${DMG}">${t.try}</a></div>
<p class="small gap">${t.fine}</p>
</div></section>
</main>
${footer(t)}`
}

export function legalTexts({ OWNER, HOST, UPDATED }) {
  const mail = `<a href="mailto:${OWNER.email}">${OWNER.email}</a>`
  const date = UPDATED.split("-").reverse().join(".")
  const addr = `${OWNER.name} (${OWNER.trade}), ${OWNER.street}, ${OWNER.city}`

  const license = `<h1>Lizenzbedingungen Cropwell Pro</h1>
<p class="meta">Stand: ${date}. Anbieter ist ${OWNER.name}, handelnd unter „${OWNER.trade}“ (siehe <a href="/impressum/">Impressum</a>). Der Kauf läuft über Dodo Payments als Händler (Merchant of Record); es gelten zusätzlich dessen Käuferbedingungen. Zwingende Verbraucherrechte, insbesondere dein <a href="/widerrufsbelehrung/">Widerrufsrecht</a>, gehen immer vor.</p>
<h2>1. Kostenlose App und Pro</h2>
<p>Cropwell selbst ist kostenlose Open-Source-Software unter der MIT-Lizenz. Diese Bedingungen gelten nur für die kostenpflichtige Erweiterung Cropwell Pro, die in der offiziellen App von ${HOST} enthalten ist und nicht unter der MIT-Lizenz steht.</p>
<h2>2. Testphase</h2>
<p>Cropwell Pro ist 14 Tage ab dem ersten Start mit allen Funktionen außer Teil-Links kostenlos nutzbar. Danach bleiben alle kostenlosen Funktionen erhalten; die Pro-Funktionen fragen nach einer Lizenz. Die Testphase verlängert sich nicht automatisch und kostet nichts.</p>
<h2>3. Lizenz</h2>
<p>Mit dem Kauf erhältst du ein zeitlich unbegrenztes, nicht übertragbares Recht, Cropwell Pro auf bis zu 2 Macs gleichzeitig zu nutzen, privat oder beruflich. Einen Mac kannst du in den Einstellungen unter „Cropwell Pro“ jederzeit freigeben. Weiterverkauf, Vermietung und das Umgehen der Lizenzprüfung sind nicht erlaubt.</p>
<h2>4. Updates</h2>
<p>Alle Updates der Version 1.x sind im Kaufpreis enthalten. Eine spätere Version 2 kann kostenpflichtig sein; deine Version 1.x kannst du dann weiter nutzen. Ein Anspruch auf bestimmte neue Funktionen besteht nicht.</p>
<h2>5. Teil-Links</h2>
<p>Teil-Links sind ein Zusatzdienst im Rahmen einer fairen Nutzung: bis zu 60 MB pro Datei und 1 GB pro Lizenz und Tag. Dateien werden komprimiert und je nach deiner Wahl nach 1 Stunde, 24 Stunden oder spätestens 3 Tagen automatisch gelöscht; eine Sicherung gibt es nicht. Jeder, der den Link kennt, kann die Datei ansehen. Lade nur Inhalte hoch, an denen du die nötigen Rechte hast, und keine rechtswidrigen Inhalte. Wir können Links bei Missbrauch oder auf berechtigte Meldung hin vorzeitig löschen. Wir bemühen uns um eine hohe Verfügbarkeit, schulden aber keine bestimmte.</p>
<h2>6. Dienste Dritter</h2>
<p>„Senden an“ übergibt Inhalte nur auf deine Anweisung an Dienste, die du selbst einrichtest (zum Beispiel Slack, GitHub, Linear oder einen Webhook); dort gelten deren Bedingungen. Übersetzen und Alt-Text nutzen Apples Funktionen auf deinem Mac, soweit dein Mac sie unterstützt.</p>
<h2>7. Gewährleistung und Haftung</h2>
<p>Es gelten die gesetzlichen Gewährleistungsrechte. Wir haften unbeschränkt bei Vorsatz und grober Fahrlässigkeit, bei Verletzung von Leben, Körper oder Gesundheit und nach dem Produkthaftungsgesetz. Bei leichter Fahrlässigkeit haften wir nur für die Verletzung wesentlicher Pflichten und begrenzt auf den vorhersehbaren, vertragstypischen Schaden.</p>
<h2>8. Schluss</h2>
<p>Es gilt deutsches Recht. Als Verbraucher in der EU behältst du den Schutz der zwingenden Vorschriften deines Wohnsitzlandes.</p>
<h2 lang="en">License terms (English summary)</h2>
<div lang="en"><p>Cropwell itself is free MIT software; these terms cover only the paid Cropwell Pro add-on in the official app. Pro is free for 14 days from first launch with every feature except share links; afterwards the free features stay and Pro features ask for a license. A license is perpetual, non-transferable and covers up to 2 Macs at a time; free a Mac anytime in Settings. All 1.x updates are included; a later version 2 may be paid. Share links are a fair-use service (60 MB per file, 1 GB per license per day), compressed and deleted after 1 hour, 24 hours or at most 3 days, without backup; anyone with the link can view the file; upload only content you have the rights to; we may remove links on abuse. Statutory warranty rights and your <a href="/widerrufsbelehrung/">right of withdrawal</a> always apply; liability is limited within the legal framework. German law applies; mandatory consumer protection of your country of residence is unaffected. The German version above is binding.</p></div>`

  const withdrawInfo = `<h1>Widerrufsbelehrung</h1>
<p>Verkäufer von Cropwell Pro ist Dodo Payments als Händler (Merchant of Record, Wiederverkäufer). Die Software stammt von ${OWNER.name}, handelnd unter „${OWNER.trade}“ (Anbieter, siehe <a href="/impressum/">Impressum</a>). Widerrufe nehmen wir als Anbieter für beide entgegen und veranlassen die Erstattung.</p>
<h2>Widerrufsrecht</h2>
<p>Du hast das Recht, binnen vierzehn Tagen ohne Angabe von Gründen diesen Vertrag zu widerrufen. Die Widerrufsfrist beträgt vierzehn Tage ab dem Tag des Vertragsschlusses. Um dein Widerrufsrecht auszuüben, musst du uns (${addr}, ${mail}) mittels einer eindeutigen Erklärung (z. B. per E-Mail oder Brief) über deinen Entschluss, diesen Vertrag zu widerrufen, informieren. Am einfachsten geht das über die Schaltfläche <a href="/widerruf/">„Vertrag widerrufen“</a>, die du unten auf jeder Seite findest. Du kannst dafür auch das Muster-Widerrufsformular unten verwenden, das ist aber nicht vorgeschrieben. Zur Wahrung der Widerrufsfrist reicht es aus, dass du die Mitteilung über die Ausübung des Widerrufsrechts vor Ablauf der Widerrufsfrist absendest.</p>
<p><strong>Auch nach der Aktivierung:</strong> Wir verzichten darauf, dass dein Widerrufsrecht mit dem Beginn der Nutzung oder der Aktivierung erlischt. Du kannst also innerhalb der 14 Tage auch dann widerrufen, wenn du Cropwell Pro schon aktiviert und benutzt hast.</p>
<h2>Folgen des Widerrufs</h2>
<p>Wenn du diesen Vertrag widerrufst, erstatten wir dir alle Zahlungen, die wir erhalten haben, unverzüglich und spätestens binnen vierzehn Tagen ab dem Tag, an dem die Mitteilung über deinen Widerruf bei uns eingegangen ist. Für diese Rückzahlung wird dasselbe Zahlungsmittel verwendet, das du bei der ursprünglichen Transaktion eingesetzt hast, es sei denn, mit dir wurde ausdrücklich etwas anderes vereinbart. In keinem Fall werden dir wegen dieser Rückzahlung Entgelte berechnet. Mit dem Widerruf wird der Lizenzschlüssel deaktiviert; die kostenlosen Funktionen von Cropwell bleiben erhalten.</p>
<h2>Muster-Widerrufsformular</h2>
<p>(Wenn du den Vertrag widerrufen willst, dann fülle bitte dieses Formular aus und sende es zurück.)</p>
<blockquote><p>An ${addr}, ${OWNER.email}:</p>
<p>Hiermit widerrufe(n) ich/wir (*) den von mir/uns (*) abgeschlossenen Vertrag über den Kauf der folgenden Waren (*)/die Erbringung der folgenden Dienstleistung (*): Lizenz für Cropwell Pro</p>
<p>Bestellt am (*)/erhalten am (*):<br>Bestellnummer:<br>Name des/der Verbraucher(s):<br>Anschrift des/der Verbraucher(s):<br>Unterschrift des/der Verbraucher(s) (nur bei Mitteilung auf Papier):<br>Datum:</p>
<p>(*) Unzutreffendes streichen.</p></blockquote>
<h2 lang="en">Right of withdrawal (English)</h2>
<div lang="en">
<p>Cropwell Pro is sold by Dodo Payments as merchant of record (reseller) and made by ${OWNER.name}, trading as “${OWNER.trade}”. We accept withdrawals for both and arrange the refund.</p>
<p>You have the right to withdraw from this contract within fourteen days without giving any reason, counted from the day the contract is concluded. Inform us (${OWNER.name}, ${OWNER.street}, ${OWNER.city}, Germany, ${OWNER.email}) by a clear statement, most easily with the <a href="/widerruf/">“Cancel contract”</a> button at the bottom of every page, or by email or letter. Sending your notice before the period ends is enough.</p>
<p><strong>Even after activation:</strong> your right of withdrawal does not end when you activate or use Cropwell Pro. All payments are refunded within fourteen days of receiving your notice, using the same payment method, at no cost to you. The license key is then deactivated; Cropwell's free features stay.</p>
</div>`

  const withdrawForm = `<h1>Vertrag widerrufen</h1>
<p>Hier kannst du den Kauf von Cropwell Pro innerhalb von 14 Tagen ohne Angabe von Gründen widerrufen. Du bekommst sofort eine Eingangsbestätigung per E-Mail und dein Geld innerhalb von 14 Tagen zurück.</p>
<p lang="en">Withdraw from your Cropwell Pro purchase within 14 days, no reason needed. You get an email confirming receipt right away and your money back within 14 days.</p>
<form class="wform" method="post" action="${PRO.WITHDRAW_ENDPOINT}">
  <input type="hidden" name="product" value="${PRO.PRODUCT_KEY}">
  <div class="hp" aria-hidden="true"><label>Website <input name="website" tabindex="-1" autocomplete="off"></label></div>
  <label>Vor- und Nachname · Full name *
    <input name="name" required minlength="3" maxlength="120" autocomplete="name"></label>
  <label>E-Mail für die Bestätigung · Email for the confirmation *
    <input type="email" name="email" required maxlength="200" autocomplete="email"></label>
  <label>Bestellnummer · Order number
    <input name="order" maxlength="80" placeholder="z. B. aus der Kaufbestätigung"></label>
  <label>Kaufdatum · Purchase date
    <input type="date" name="date"></label>
  <p class="hint">Bitte Bestellnummer oder Kaufdatum angeben, damit wir den Vertrag zuordnen können. · Please give the order number or the purchase date.</p>
  <label>Nachricht (freiwillig) · Message (optional)
    <textarea name="note" rows="3" maxlength="1000"></textarea></label>
  <fieldset><legend>Sprache der Bestätigung · Confirmation language</legend>
    <label class="inline"><input type="radio" name="lang" value="de" checked> Deutsch</label>
    <label class="inline"><input type="radio" name="lang" value="en"> English</label></fieldset>
  <button class="btn primary" type="submit">Widerruf jetzt bestätigen · Confirm withdrawal</button>
</form>
<p class="hint">Du kannst auch formlos per E-Mail an ${mail} widerrufen. · You can also withdraw by email. Mehr dazu: <a href="/widerrufsbelehrung/">Widerrufsbelehrung</a> · <a href="/datenschutz/">Datenschutz</a></p>`

  const withdrawThanks = `<h1>Widerruf eingegangen</h1>
<p><strong>Danke, dein Widerruf ist eingegangen.</strong> Die Eingangsbestätigung mit Datum und Uhrzeit ist per E-Mail an dich unterwegs. Wir erstatten den vollen Kaufpreis innerhalb von 14 Tagen über Dodo Payments, auf dasselbe Zahlungsmittel. Keine Mail bekommen? Schau in den Spam-Ordner oder schreib an ${mail}.</p>
<p lang="en"><strong>Thank you, your withdrawal has been received.</strong> A confirmation with date and time is on its way. The full price is refunded within 14 days through Dodo Payments, to the same payment method. No email? Check your spam folder or write to us.</p>
<p><a href="/">Cropwell</a></p>`

  const withdrawError = `<h1>Widerruf nicht gesendet</h1>
<p><strong>Das hat leider nicht geklappt.</strong> Bitte prüfe Name, E-Mail-Adresse und Bestellnummer oder Kaufdatum und <a href="/widerruf/">versuche es noch einmal</a>. Oder widerrufe einfach formlos per E-Mail an ${mail}. Auch das wahrt die Frist.</p>
<p lang="en"><strong>Sorry, that didn’t work.</strong> Please check your name, email and order number or purchase date and <a href="/widerruf/">try again</a>, or simply withdraw by email. That also meets the deadline.</p>`

  return { license, withdrawInfo, withdrawForm, withdrawThanks, withdrawError }
}

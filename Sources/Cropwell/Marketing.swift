import AppKit

/// `open -W --env CROPWELL_MARKETING=/some/dir /Applications/Cropwell.app` renders the website's product pictures
/// at 2x from a made-up sample page (no real screen content), then quits.
enum Marketing {
    static var outputDir: URL? {
        ProcessInfo.processInfo.environment["CROPWELL_MARKETING"].map { URL(fileURLWithPath: $0, isDirectory: true) }
    }

    static func run() {
        guard let dir = outputDir else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        func save(_ c: Capture, _ name: String) {
            if let d = Output.data(c, format: .png) { try? d.write(to: dir.appendingPathComponent(name)) }
        }
        Task { @MainActor in
            let base = samplePage()
            save(base, "sample.png")
            let ed = EditorController.open(base)
            let c = ed.canvas
            func a(_ t: Tool, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, _ col: NSColor, _ w: CGFloat = 4) -> Annotation {
                Annotation(tool: t, start: CGPoint(x: x0, y: y0), end: CGPoint(x: x1, y: y1), points: [], color: col, width: w)
            }
            let red = NSColor(srgbRed: 1, green: 0.23, blue: 0.36, alpha: 1)
            let violet = NSColor(srgbRed: 0.45, green: 0.33, blue: 0.96, alpha: 1)
            // Blur the e-mail column, number the open tasks, point at the ship date, magnify the chart peak.
            c.addForTest(a(.blur, 742, 470, 960, 706, red))
            for (i, y) in [497.0, 556.0, 615.0].enumerated() {
                var n = a(.counter, 262, y, 262, y, violet)
                n.number = i + 1
                c.addForTest(n)
            }
            var hl = a(.highlighter, 300, 556, 700, 556, .systemYellow, 4)
            hl.points = [hl.start, hl.end]
            c.addForTest(hl)
            c.addForTest(a(.rect, 846, 112, 1164, 222, red))
            c.addForTest(a(.arrow, 700, 262, 838, 200, red, 5))
            var t = a(.text, 500, 246, 500, 246, red)
            t.text = "Moved up a week"
            c.addForTest(t)
            c.addForTest(a(.magnify, 610, 300, 750, 440, violet))
            save(c.render(), "annotated.png")

            var b = Backdrop()
            b.enabled = true
            b.padding = 72
            b.cornerRadius = 14
            b.preset = 1
            c.backdrop = b
            save(c.render(), "hero.png")
            b.aspect = .square
            b.preset = 2
            c.backdrop = b
            save(c.render(), "square.png")
            ed.window.close()

            // Redaction before / after.
            let page = secretsPage()
            save(page, "redact-before.png")
            let r = EditorController.open(page)
            let _: Int = await withCheckedContinuation { cont in r.canvas.redactSensitive { cont.resume(returning: $0) } }
            save(r.canvas.render(), "redact-after.png")
            r.window.close()

            // Settings panes (window capture at the display's own scale).
            SettingsWindow.shared.show()
            try? await Task.sleep(nanoseconds: 600_000_000)
            if let w = NSApp.windows.first(where: { $0.title.contains(L("Settings", "Einstellungen")) }) {
                for pane in [SettingsPane.general, .recording, .shortcuts] + (AddOns.settingsPane == nil ? [] : [.addOn]) {
                    SettingsState.shared.pane = pane
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    if let (img, scale) = try? await ScreenCapturer.capture(windowID: CGWindowID(w.windowNumber), shadow: true) {
                        save(Capture(image: img, scale: scale), "settings-\(pane.rawValue).png")
                    }
                }
            }
            NSApp.terminate(nil)
        }
    }

    // MARK: Drawing

    private static func render(_ size: CGSize, _ draw: () -> Void) -> Capture {
        let s: CGFloat = 2
        let ctx = CGContext(data: nil, width: Int(size.width * s), height: Int(size.height * s), bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.translateBy(x: 0, y: size.height * s)
        ctx.scaleBy(x: s, y: -s)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)
        draw()
        NSGraphicsContext.restoreGraphicsState()
        return Capture(image: ctx.makeImage()!, scale: s)
    }

    private static func text(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ weight: NSFont.Weight = .regular, _ color: NSColor = .ink) {
        (s as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: [.font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color])
    }

    private static func box(_ r: CGRect, _ radius: CGFloat, _ fill: NSColor, stroke: NSColor? = nil) {
        let p = NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius)
        fill.setFill()
        p.fill()
        if let stroke { stroke.setStroke(); p.lineWidth = 1; p.stroke() }
    }

    /// A made-up release-planning web app. All names and addresses are samples.
    static func samplePage() -> Capture {
        render(CGSize(width: 1200, height: 760)) {
            box(CGRect(x: 0, y: 0, width: 1200, height: 760), 0, .white)
            // Sidebar
            box(CGRect(x: 0, y: 0, width: 220, height: 760), 0, NSColor(white: 0.965, alpha: 1))
            box(CGRect(x: 24, y: 28, width: 28, height: 28), 8, NSColor(srgbRed: 0.2, green: 0.5, blue: 0.95, alpha: 1))
            text("Shipyard", 62, 31, 17, .semibold)
            for (i, item) in ["Overview", "Releases", "Tasks", "Team", "Settings"].enumerated() {
                if i == 1 { box(CGRect(x: 14, y: 88 + CGFloat(i) * 40, width: 192, height: 34), 8, NSColor(white: 0.9, alpha: 1)) }
                text(item, 30, 95 + CGFloat(i) * 40, 14, i == 1 ? .semibold : .regular, i == 1 ? .ink : .muted)
            }
            // Header
            text("Release 2.4", 260, 34, 30, .bold)
            text("Spring update · 42 tasks · 6 people", 260, 76, 14, .regular, .muted)
            // Stat cards
            let cards = [("Done", "38 / 42"), ("Open bugs", "3"), ("Ship date", "Jan 14")]
            for (i, c) in cards.enumerated() {
                let r = CGRect(x: 260 + CGFloat(i) * 300, y: 120, width: 280, height: 96)
                box(r, 12, NSColor(white: 0.975, alpha: 1), stroke: NSColor(white: 0.9, alpha: 1))
                text(c.0, r.minX + 20, r.minY + 18, 13, .medium, .muted)
                text(c.1, r.minX + 20, r.minY + 40, 30, .bold)
            }
            // Chart
            text("Tasks closed per week", 260, 244, 14, .semibold)
            let vals: [CGFloat] = [4, 6, 5, 9, 7, 11, 8, 12]
            for (i, v) in vals.enumerated() {
                let h = v * 7.5
                box(CGRect(x: 262 + CGFloat(i) * 62, y: 420 - h, width: 40, height: h), 6,
                    i == vals.count - 1 ? NSColor(srgbRed: 0.2, green: 0.5, blue: 0.95, alpha: 1) : NSColor(srgbRed: 0.78, green: 0.86, blue: 0.98, alpha: 1))
            }
            box(CGRect(x: 760, y: 260, width: 404, height: 160), 12, NSColor(white: 0.975, alpha: 1), stroke: NSColor(white: 0.9, alpha: 1))
            text("Release notes", 780, 278, 14, .semibold)
            for (i, l) in ["Faster sync on large boards", "New calendar view", "Offline mode for iPad"].enumerated() {
                text("•  " + l, 780, 310 + CGFloat(i) * 28, 14, .regular, .muted)
            }
            // Task table
            text("Open tasks", 260, 444, 14, .semibold)
            let rows = [("Polish onboarding screens", "mira.lehmann@example.com"),
                        ("Fix crash when exporting PDF", "jonas.k@example.com"),
                        ("Write App Store text", "sam.ortega@example.com"),
                        ("Update privacy policy", "lea.brandt@example.com")]
            for (i, r) in rows.enumerated() {
                let y = 474 + CGFloat(i) * 59
                NSColor(white: 0.91, alpha: 1).setFill()
                NSRect(x: 260, y: y + 52, width: 904, height: 1).fill()
                text(r.0, 300, y + 14, 15, .medium)
                text(r.1, 760, y + 14, 15, .regular, .muted)
                box(CGRect(x: 1080, y: y + 12, width: 84, height: 26), 13, i == 1 ? NSColor(srgbRed: 1, green: 0.9, blue: 0.9, alpha: 1) : NSColor(white: 0.94, alpha: 1))
                text(i == 1 ? "Bug" : "Task", 1104, y + 16, 13, .medium, i == 1 ? .systemRed : .muted)
            }
        }
    }

    static func secretsPage() -> Capture {
        render(CGSize(width: 760, height: 300)) {
            box(CGRect(x: 0, y: 0, width: 760, height: 300), 0, .white)
            let key = ["sk", "live", "Cr0pw3llS4mpl3K3yN0tR3al00"].joined(separator: "_")
            let lines = ["Order 2026-114, total 249.00 EUR",
                         "Contact: anna.beispiel@example.com",
                         "Phone: +49 151 23456789",
                         "IBAN: DE89 3704 0044 0532 0130 00",
                         "API key: " + key]
            for (i, l) in lines.enumerated() { text(l, 32, 26 + CGFloat(i) * 52, 24, .regular) }
        }
    }
}

private extension NSColor {
    static let ink = NSColor(srgbRed: 0.08, green: 0.09, blue: 0.11, alpha: 1)
    static let muted = NSColor(srgbRed: 0.42, green: 0.44, blue: 0.48, alpha: 1)
}

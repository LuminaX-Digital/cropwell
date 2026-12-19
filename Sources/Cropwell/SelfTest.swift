import AVFoundation
import AppKit
import CropwellCore

/// `open --env CROPWELL_SELFTEST=/some/dir /Applications/Cropwell.app` renders the main screens to PNGs and quits.
/// Lets contributors (and CI on a Mac) check drawing without clicking through the app.
enum SelfTest {
    static var outputDir: URL? {
        ProcessInfo.processInfo.environment["CROPWELL_SELFTEST"].map { URL(fileURLWithPath: $0, isDirectory: true) }
    }

    static func log(_ s: String) {
        guard let dir = outputDir else { return }
        let url = dir.appendingPathComponent("log.txt")
        let line = s + "\n"
        if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); h.closeFile() } else {
            try? line.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    static func save(_ img: CGImage, _ name: String) {
        guard let dir = outputDir, let d = Output.data(Capture(image: img, scale: 1), format: .png) else { return }
        try? d.write(to: dir.appendingPathComponent(name))
    }

    static func snapshot(_ v: NSView, _ name: String) {
        v.layoutSubtreeIfNeeded()
        guard let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) else { return }
        v.cacheDisplay(in: v.bounds, to: rep)
        if let cg = rep.cgImage { save(cg, name) }
    }

    /// Real on-screen capture of one of our own windows (SwiftUI text does not show in cacheDisplay).
    static func grab(_ w: NSWindow, _ name: String) async {
        if let (img, _) = try? await ScreenCapturer.capture(windowID: CGWindowID(w.windowNumber), shadow: false) { save(img, name) }
        else { log("grab failed: \(name)") }
    }

    static func run() {
        guard let dir = outputDir else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? FileManager.default.removeItem(at: dir.appendingPathComponent("log.txt"))
        let v = ProcessInfo.processInfo.operatingSystemVersionString
        log("macOS \(v); screen=\(CGPreflightScreenCaptureAccess()) control=\(AXIsProcessTrusted())")
        log("control pane: \(Permissions.shared.naming.controlPane); screen pane: \(Permissions.shared.naming.screenPane)")
        log("hotkeys failed: \(HotKeyCenter.shared.failed.map(\.rawValue))")

        Task { @MainActor in
            var base: Capture
            do {
                let shots = try await ScreenCapturer.captureAll()
                log("captured \(shots.count) display(s): " + shots.map { "\($0.image.width)x\($0.image.height)@\($0.scale)" }.joined(separator: ", "))
                let s = shots[0]
                save(s.image, "1-display.png")
                // Overlay with a selection, magnifier and size label.
                let session = SelectionSession(mode: .region, shots: shots) { _ in }
                let ov = OverlayView(frame: NSRect(origin: .zero, size: s.screen.frame.size), shot: s, session: session)
                let sel = CGRect(x: s.screen.frame.width * 0.2, y: s.screen.frame.height * 0.3, width: 520, height: 300)
                ov.simulate(mouse: CGPoint(x: sel.maxX, y: sel.minY), selection: sel)
                snapshot(ov, "2-overlay-area.png")
                let ruler = SelectionSession(mode: .ruler, shots: shots) { _ in }
                let rv = OverlayView(frame: ov.frame, shot: s, session: ruler)
                rv.simulate(mouse: CGPoint(x: s.screen.frame.width * 0.5, y: s.screen.frame.height * 0.5), selection: nil)
                snapshot(rv, "3-overlay-ruler.png")
                let crop = s.crop(viewRect: CGRect(x: 0, y: s.screen.frame.height - 500, width: 800, height: 500))!
                base = Capture(image: crop, scale: s.scale)
                // Window list
                log("windows: \(ScreenCapturer.visibleWindows().prefix(5).map { "\($0.owner) \(Int($0.frame.width))x\(Int($0.frame.height))" })")
                if let w = ScreenCapturer.visibleWindows().first, let (img, _) = try? await ScreenCapturer.capture(windowID: w.id, shadow: true) {
                    save(img, "4-window.png")
                    log("window capture \(img.width)x\(img.height)")
                }
            } catch {
                log("capture failed: \(error.localizedDescription) — using a synthetic image")
                base = synthetic()
            }

            let ed = EditorController.open(base)
            let c = ed.canvas
            let size = c.imageSize
            func a(_ t: Tool, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, _ col: NSColor = .systemRed) -> Annotation {
                Annotation(tool: t, start: CGPoint(x: size.width * x0, y: size.height * y0), end: CGPoint(x: size.width * x1, y: size.height * y1),
                           points: [], color: col, width: 4)
            }
            c.addForTest(a(.spotlight, 0.05, 0.05, 0.6, 0.5))
            c.addForTest(a(.arrow, 0.8, 0.8, 0.55, 0.45))
            c.addForTest(a(.rect, 0.62, 0.1, 0.95, 0.35, .systemBlue))
            c.addForTest(a(.blur, 0.05, 0.6, 0.3, 0.9))
            c.addForTest(a(.pixelate, 0.32, 0.6, 0.5, 0.9))
            var hl = a(.highlighter, 0.1, 0.55, 0.45, 0.55, .systemYellow)
            hl.points = [hl.start, hl.end]
            c.addForTest(hl)
            var t = a(.text, 0.62, 0.4, 0.62, 0.4, .systemRed)
            t.text = "Cropwell ✓"
            c.addForTest(t)
            for (i, x) in [0.7, 0.8, 0.9].enumerated() {
                var n = a(.counter, x, 0.6, x, 0.6, .systemPurple)
                n.number = i + 1
                c.addForTest(n)
            }
            var m = a(.measure, 0.05, 0.97, 0.45, 0.97, .systemGreen)
            m.pixelScale = base.scale
            c.addForTest(m)
            c.addForTest(a(.magnify, 0.72, 0.62, 0.92, 0.62 + 0.2 * size.width / size.height, .systemOrange))
            save(c.render().image, "5-editor-render.png")
            var b = Backdrop()
            b.enabled = true
            c.backdrop = b
            save(c.render().image, "6-editor-backdrop.png")
            b.aspect = .square
            c.backdrop = b
            save(c.render().image, "6b-editor-backdrop-square.png")
            c.backdrop = Backdrop()
            try? await Task.sleep(nanoseconds: 600_000_000)
            ed.zoomToFit()
            try? await Task.sleep(nanoseconds: 300_000_000)
            await grab(ed.window, "7-editor-window.png")

            PermissionsWindow.shared.show()
            try? await Task.sleep(nanoseconds: 500_000_000)
            if let w = NSApp.windows.first(where: { $0.title.contains("Cropwell") && $0 !== ed.window && $0.isVisible }) {
                await grab(w, "8-permissions.png")
            }
            SettingsWindow.shared.show()
            try? await Task.sleep(nanoseconds: 500_000_000)
            if let w = NSApp.windows.first(where: { $0.title.contains(L("Settings", "Einstellungen")) }) {
                await grab(w, "9-settings.png")
                for (i, pane) in [SettingsPane.capture, .recording, .shortcuts, .permissions, .about].enumerated() {
                    SettingsState.shared.pane = pane
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    await grab(w, "9\(Character(UnicodeScalar(98 + i)!))-settings-\(pane.rawValue).png")
                }
            }

            QuickPreview.show(base)
            try? await Task.sleep(nanoseconds: 500_000_000)
            if let p = NSApp.windows.first(where: { $0 is QuickPreview }), let cv = p.contentView { snapshot(cv, "10-preview.png") }

            // Redaction on a synthetic page with known secrets.
            let page = secretsImage()
            save(page, "11-secrets.png")
            let hits: [CGRect] = await withCheckedContinuation { cont in Redactor.find(in: page) { cont.resume(returning: $0) } }
            log("redact: \(hits.count) match(es) on the secrets page (expect 4)")
            let red = EditorController.open(Capture(image: page, scale: 1))
            let n: Int = await withCheckedContinuation { cont in red.canvas.redactSensitive { cont.resume(returning: $0) } }
            save(red.canvas.render().image, "12-secrets-redacted.png")
            red.window.close()
            log("redact in editor: \(n)")

            // Two seconds of screen recording, then a GIF.
            if let scr = NSScreen.main {
                let f = scr.frame
                let rect = CGRect(x: f.midX - 200, y: f.midY - 150, width: 400, height: 300)
                let url: URL? = await withCheckedContinuation { cont in
                    Recorder.onFinish = { cont.resume(returning: $0) }
                    Recorder.start(rect: rect, screen: scr, countdown: false)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { Recorder.stop() }
                }
                Recorder.onFinish = nil
                if let url {
                    let asset = AVURLAsset(url: url)
                    let d = (try? await asset.load(.duration)).map(CMTimeGetSeconds) ?? 0
                    let tracks = (try? await asset.loadTracks(withMediaType: .video)) ?? []
                    let sz = try? await tracks.first?.load(.naturalSize)
                    log("recording: \(String(format: "%.1f", d)) s, \(sz.map { "\(Int($0.width))x\(Int($0.height))" } ?? "?")")
                    let gif = dir.appendingPathComponent("13-recording.gif")
                    let ok = await GIFMaker.make(from: url, to: gif)
                    log("gif: \(ok) \((try? FileManager.default.attributesOfItem(atPath: gif.path)[.size] as? Int) ?? 0) bytes")
                    try? FileManager.default.removeItem(at: url)
                } else {
                    log("recording: no file")
                }
            }

            for a in AddOns.all {
                let fails = await a.selfTest(into: dir)
                log("add-on \(type(of: a)): " + (fails.isEmpty ? "ok" : "FAILED " + fails.joined(separator: "; ")))
            }
            OCR.recognize(base.image) { r in
                log("OCR: \(r.text.prefix(200).replacingOccurrences(of: "\n", with: " | "))")
                log("done")
                NSApp.terminate(nil)
            }
        }
    }

    static func synthetic() -> Capture {
        let w = 1200, h = 700
        let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        NSColor.white.setFill()
        NSRect(x: 0, y: 0, width: w, height: h).fill()
        NSGradient(colors: [.systemTeal, .systemIndigo])!.draw(in: NSRect(x: 0, y: h - 120, width: w, height: 120), angle: 0)
        ("Hello from Cropwell — OCR test 12345" as NSString).draw(at: CGPoint(x: 60, y: 400),
                                                                 withAttributes: [.font: NSFont.systemFont(ofSize: 48, weight: .semibold)])
        NSGraphicsContext.restoreGraphicsState()
        return Capture(image: ctx.makeImage()!, scale: 2)
    }
}

/// A made-up key, assembled at runtime so secret scanners don't flag the source.
private let fakeKey = ["sk", "live", "Cr0pw3llT3stK3yN0tR3al0000"].joined(separator: "_")

private func secretsImage() -> CGImage {
    let size = NSSize(width: 900, height: 340)
    let img = NSImage(size: size, flipped: true) { r in
        NSColor.white.setFill(); r.fill()
        let lines = ["Invoice 2026-114 — total 249.00 EUR",
                     "Contact: anna.beispiel@example.com",
                     "Phone: +49 151 23456789",
                     "IBAN: DE89 3704 0044 0532 0130 00",
                     "Server 192.168.20.14, key " + fakeKey]
        for (i, l) in lines.enumerated() {
            (l as NSString).draw(at: CGPoint(x: 40, y: 30 + CGFloat(i) * 58),
                                 withAttributes: [.font: NSFont.systemFont(ofSize: 30), .foregroundColor: NSColor.black])
        }
        return true
    }
    return img.cgImage(forProposedRect: nil, context: nil, hints: nil)!
}

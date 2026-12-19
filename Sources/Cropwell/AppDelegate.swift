import AppKit
import Carbon.HIToolbox
import CropwellCore

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate, NSWindowDelegate, NSDraggingDestination {
    private var statusItem: NSStatusItem!
    private var lastArea: (rect: CGRect, screen: NSScreen)?
    private var busy = false

    func applicationDidFinishLaunching(_ n: Notification) {
        buildMainMenu()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let img = NSImage(systemSymbolName: "crop", accessibilityDescription: "Cropwell")
        img?.isTemplate = true
        statusItem.button?.image = img
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        // Drop an image file onto the menu bar icon to open it in the editor.
        statusItem.button?.window?.registerForDraggedTypes([.fileURL, .png, .tiff])
        statusItem.button?.window?.delegate = self
        Recorder.onStateChange = { [weak self] in self?.updateStatusIcon() }

        HotKeyCenter.shared.handler = { [weak self] a in self?.run(a) }
        HotKeyCenter.shared.reload()

        AddOns.all.forEach { $0.didLaunch() }
        if SelfTest.outputDir != nil { SelfTest.run(); return }
        if Marketing.outputDir != nil { Marketing.run(); return }
        OnboardingWindow.shared.model.capture = { [weak self] in self?.run(.area) }
        if !Onboarding.startIfNeeded() && !CGPreflightScreenCaptureAccess() { PermissionsWindow.shared.show() }
    }

    private func updateStatusIcon() {
        let name = Recorder.isRecording ? "record.circle.fill" : "crop"
        let img = NSImage(systemSymbolName: name, accessibilityDescription: "Cropwell")
        img?.isTemplate = !Recorder.isRecording
        statusItem.button?.image = img
        statusItem.button?.contentTintColor = Recorder.isRecording ? .systemRed : nil
    }

    /// "Open With → Cropwell" in Finder, or a file dropped on the Dock/app icon.
    func application(_ application: NSApplication, open urls: [URL]) {
        for u in urls { openImage(at: u) }
    }

    private func openImage(at u: URL) {
        guard let src = CGImageSourceCreateWithURL(u as CFURL, nil), let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return }
        let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any]
        let dpi = (props?[kCGImagePropertyDPIWidth] as? Double) ?? 72
        EditorController.open(Capture(image: cg, scale: max(1, (dpi / 72).rounded())))
    }

    func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { .copy }

    func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let pb = sender.draggingPasteboard
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingContentsConformToTypes: ["public.image"]]) as? [URL], !urls.isEmpty {
            urls.forEach(openImage(at:))
            return true
        }
        if let img = NSImage(pasteboard: pb) {
            var r = CGRect(origin: .zero, size: img.size)
            if let cg = img.cgImage(forProposedRect: &r, context: nil, hints: nil) { EditorController.open(Capture(image: cg, scale: 1)); return true }
        }
        return false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        SettingsWindow.shared.show()
        return true
    }

    // MARK: Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if Recorder.isRecording {
            let stop = menu.addItem(withTitle: L("Stop Recording", "Aufnahme beenden"), action: #selector(stopRecording), keyEquivalent: "")
            stop.image = NSImage(systemSymbolName: "stop.circle.fill", accessibilityDescription: nil)
            stop.target = self
            menu.addItem(.separator())
        }
        if !CGPreflightScreenCaptureAccess() {
            let warn = menu.addItem(withTitle: L("Allow Screen Access…", "Bildschirmzugriff erlauben …"), action: #selector(openPermissions), keyEquivalent: "")
            warn.image = NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: nil)
            warn.target = self
            menu.addItem(.separator())
        }
        for a in CaptureAction.allCases {
            if a == .repeatArea && lastArea == nil { continue }
            let it = menu.addItem(withTitle: a.title, action: #selector(menuAction(_:)), keyEquivalent: "")
            it.target = self
            it.representedObject = a.rawValue
            it.image = NSImage(systemSymbolName: a.symbol, accessibilityDescription: nil)
            if let c = Prefs.shared.hotKey(for: a) { apply(c, to: it) }
            if a == .text || a == .pin || a == .record { menu.addItem(.separator()) }
        }
        let delay = NSMenuItem(title: L("Capture with Timer", "Mit Timer aufnehmen"), action: nil, keyEquivalent: "")
        delay.image = NSImage(systemSymbolName: "timer", accessibilityDescription: nil)
        let sub = NSMenu()
        for s in [3, 5, 10] {
            let it = sub.addItem(withTitle: L("\(s) seconds", "\(s) Sekunden"), action: #selector(delayed(_:)), keyEquivalent: "")
            it.target = self
            it.tag = s
        }
        delay.submenu = sub
        menu.addItem(delay)
        let extra = AddOns.all.flatMap { $0.menuItems() }
        if !extra.isEmpty {
            menu.addItem(.separator())
            extra.forEach(menu.addItem)
        }
        menu.addItem(.separator())

        let open = menu.addItem(withTitle: L("Edit Image from Clipboard", "Bild aus Zwischenablage bearbeiten"), action: #selector(openClipboard), keyEquivalent: "")
        open.target = self
        open.isEnabled = NSImage(pasteboard: .general) != nil
        menu.addItem(withTitle: L("Open Image…", "Bild öffnen …"), action: #selector(openFile), keyEquivalent: "").target = self

        let recent = History.items(limit: 10)
        let hist = NSMenuItem(title: L("Recent Captures", "Letzte Aufnahmen"), action: nil, keyEquivalent: "")
        let hm = NSMenu()
        if recent.isEmpty {
            hm.addItem(withTitle: L("No captures yet", "Noch keine Aufnahmen"), action: nil, keyEquivalent: "").isEnabled = false
        }
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .short
        for u in recent {
            let ms = Double(u.deletingPathExtension().lastPathComponent.split(separator: "@").first ?? "") ?? 0
            let it = hm.addItem(withTitle: df.string(from: Date(timeIntervalSince1970: ms / 1000)), action: #selector(openHistory(_:)), keyEquivalent: "")
            it.target = self
            it.representedObject = u
            if let img = NSImage(contentsOf: u) {
                let h: CGFloat = 36
                img.size = NSSize(width: h * img.size.width / max(img.size.height, 1), height: h)
                if img.size.width > 120 { img.size = NSSize(width: 120, height: 120 * img.size.height / img.size.width) }
                it.image = img
            }
        }
        if !recent.isEmpty {
            hm.addItem(.separator())
            hm.addItem(withTitle: L("Show in Finder", "Im Finder zeigen"), action: #selector(revealHistory), keyEquivalent: "").target = self
            hm.addItem(withTitle: L("Clear History", "Verlauf löschen"), action: #selector(clearHistory), keyEquivalent: "").target = self
        }
        hist.submenu = hm
        menu.addItem(hist)
        menu.addItem(withTitle: L("Close All Pins", "Alle angehefteten schließen"), action: #selector(closePins), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: L("Settings…", "Einstellungen …"), action: #selector(openSettings), keyEquivalent: ",").target = self
        menu.addItem(withTitle: L("Permissions…", "Berechtigungen …"), action: #selector(openPermissions), keyEquivalent: "").target = self
        menu.addItem(withTitle: L("Welcome Tour…", "Einführung …"), action: #selector(openTour), keyEquivalent: "").target = self
        menu.addItem(withTitle: L("Quit Cropwell", "Cropwell beenden"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    private func apply(_ c: HotKeyCombo, to item: NSMenuItem) {
        let keys: [UInt32: String] = [UInt32(kVK_ANSI_0): "0", UInt32(kVK_ANSI_1): "1", UInt32(kVK_ANSI_2): "2", UInt32(kVK_ANSI_3): "3",
                                      UInt32(kVK_ANSI_4): "4", UInt32(kVK_ANSI_5): "5", UInt32(kVK_ANSI_6): "6", UInt32(kVK_ANSI_7): "7",
                                      UInt32(kVK_ANSI_8): "8", UInt32(kVK_ANSI_9): "9"]
        let ch = keys[c.keyCode] ?? (c.display.last.map { String($0).lowercased() } ?? "")
        guard ch.count == 1 else { return }
        item.keyEquivalent = ch
        var m: NSEvent.ModifierFlags = []
        if c.modifiers & UInt32(cmdKey) != 0 { m.insert(.command) }
        if c.modifiers & UInt32(shiftKey) != 0 { m.insert(.shift) }
        if c.modifiers & UInt32(optionKey) != 0 { m.insert(.option) }
        if c.modifiers & UInt32(controlKey) != 0 { m.insert(.control) }
        item.keyEquivalentModifierMask = m
    }

    private func buildMainMenu() {
        let main = NSMenu()
        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: L("Settings…", "Einstellungen …"), action: #selector(openSettings), keyEquivalent: ",").target = self
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: L("Quit Cropwell", "Cropwell beenden"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        main.addItem(appItem)
        let editItem = NSMenuItem()
        let edit = NSMenu(title: L("Edit", "Bearbeiten"))
        edit.addItem(withTitle: L("Cut", "Ausschneiden"), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: L("Copy", "Kopieren"), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: L("Paste", "Einsetzen"), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: L("Select All", "Alles auswählen"), action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = edit
        main.addItem(editItem)
        let winItem = NSMenuItem()
        let win = NSMenu(title: L("Window", "Fenster"))
        win.addItem(withTitle: L("Close", "Schließen"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        win.addItem(withTitle: L("Minimize", "Im Dock ablegen"), action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        winItem.submenu = win
        main.addItem(winItem)
        NSApp.mainMenu = main
    }

    @objc private func openTour() { Onboarding.replay() }

    @objc private func menuAction(_ i: NSMenuItem) {
        guard let raw = i.representedObject as? String, let a = CaptureAction(rawValue: raw) else { return }
        // Let the menu close before the screen is frozen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { self.run(a) }
    }

    @objc private func stopRecording() { Recorder.stop() }

    @objc private func openSettings() { SettingsWindow.shared.show() }
    @objc private func openPermissions() { PermissionsWindow.shared.show() }
    @objc private func closePins() { PinWindow.closeAll() }
    @objc private func clearHistory() { History.clear() }
    @objc private func revealHistory() { NSWorkspace.shared.open(History.folder) }

    @objc private func openHistory(_ i: NSMenuItem) {
        if let u = i.representedObject as? URL, let c = History.load(u) { EditorController.open(c) }
    }

    @objc private func openClipboard() {
        guard let img = NSImage(pasteboard: .general), let rep = img.representations.first else { return }
        let px = CGFloat(rep.pixelsWide), pt = img.size.width
        var rect = CGRect(origin: .zero, size: img.size)
        guard let cg = img.cgImage(forProposedRect: &rect, context: nil, hints: nil) else { return }
        EditorController.open(Capture(image: cg, scale: pt > 0 && px > 0 ? max(1, (px / pt).rounded()) : 1))
    }

    @objc private func openFile() {
        let p = NSOpenPanel()
        p.allowedContentTypes = [.image]
        NSApp.activate(ignoringOtherApps: true)
        guard p.runModal() == .OK, let u = p.url else { return }
        openImage(at: u)
    }

    @objc private func delayed(_ i: NSMenuItem) {
        Countdown.run(seconds: i.tag) { self.run(.area) }
    }

    // MARK: Capture flow

    func run(_ a: CaptureAction) {
        guard CGPreflightScreenCaptureAccess() else {
            Permissions.shared.requestScreen()
            PermissionsWindow.shared.show()
            return
        }
        guard !busy else { return }
        if a == .record, Recorder.isRecording { Recorder.stop(); return }
        if a == .repeatArea {
            guard let last = lastArea else { run(.area); return }
            busy = true
            Task { @MainActor in
                defer { self.busy = false }
                if let (img, sc) = try? await ScreenCapturer.capture(rect: last.rect, on: last.screen) {
                    self.finish(Capture(image: img, scale: sc))
                }
            }
            return
        }
        busy = true
        Task { @MainActor in
            let shots: [DisplayShot]
            do { shots = try await ScreenCapturer.captureAll(cursor: a == .fullscreen && Prefs.shared.cursorInFullscreen) } catch {
                self.busy = false
                Toast.show(error.localizedDescription, symbol: "exclamationmark.triangle.fill")
                if case CaptureError.noPermission = error { PermissionsWindow.shared.show() }
                return
            }
            self.busy = false
            self.handle(a, shots: shots)
        }
    }

    private func handle(_ a: CaptureAction, shots: [DisplayShot]) {
        switch a {
        case .fullscreen:
            let mouse = NSEvent.mouseLocation
            let shot = shots.first { $0.screen.frame.contains(mouse) } ?? shots[0]
            finish(Capture(image: shot.image, scale: shot.scale))
        case .record:
            SelectionSession.start(mode: .region, shots: shots) { r in
                switch r {
                case .region(let shot, let rect):
                    Recorder.start(rect: rect.offsetBy(dx: shot.screen.frame.minX, dy: shot.screen.frame.minY), screen: shot.screen)
                case .window(let shot, _, let visible):
                    Recorder.start(rect: visible.offsetBy(dx: shot.screen.frame.minX, dy: shot.screen.frame.minY), screen: shot.screen)
                case .fullscreen(let shot):
                    Recorder.start(rect: shot.screen.frame, screen: shot.screen)
                case .cancelled:
                    break
                }
            }
        case .colorPicker:
            SelectionSession.start(mode: .color, shots: shots) { _ in }
        case .ruler:
            SelectionSession.start(mode: .ruler, shots: shots) { _ in }
        case .window:
            SelectionSession.start(mode: .windowOnly, shots: shots) { [weak self] r in self?.handleSelection(r, for: a) }
        default:
            SelectionSession.start(mode: .region, shots: shots) { [weak self] r in self?.handleSelection(r, for: a) }
        }
    }

    private func handleSelection(_ r: OverlayResult, for a: CaptureAction) {
        switch r {
        case .cancelled:
            return
        case .fullscreen(let shot):
            deliver(Capture(image: shot.image, scale: shot.scale), for: a, globalRect: shot.screen.frame, screen: shot.screen)
        case .region(let shot, let rect):
            let global = rect.offsetBy(dx: shot.screen.frame.minX, dy: shot.screen.frame.minY)
            lastArea = (global, shot.screen)
            if a == .scrolling {
                ScrollCapture.start(rect: global, screen: shot.screen) { [weak self] c in if let c { self?.finish(c, forceEditor: true) } }
                return
            }
            guard let img = shot.crop(viewRect: rect) else { return }
            deliver(Capture(image: img, scale: shot.scale), for: a, globalRect: global, screen: shot.screen)
        case .window(let shot, let w, let visible):
            if a == .scrolling {
                let global = visible.offsetBy(dx: shot.screen.frame.minX, dy: shot.screen.frame.minY)
                ScrollCapture.start(rect: global, screen: shot.screen) { [weak self] c in if let c { self?.finish(c, forceEditor: true) } }
                return
            }
            let fallback = shot.crop(viewRect: visible).map { Capture(image: $0, scale: shot.scale) }
            if a == .text || a == .pin {
                if let f = fallback { deliver(f, for: a, globalRect: w.frame, screen: shot.screen) }
                return
            }
            Task { @MainActor in
                if let (img, sc) = try? await ScreenCapturer.capture(windowID: w.id, shadow: true) {
                    self.finish(Capture(image: img, scale: sc))
                } else if let f = fallback {
                    self.finish(f)
                }
            }
        }
    }

    private func deliver(_ c: Capture, for a: CaptureAction, globalRect: CGRect, screen: NSScreen) {
        switch a {
        case .text:
            OCR.recognizeAndCopy(c.image)
        case .pin:
            PinWindow.pin(c, at: CGPoint(x: globalRect.minX, y: globalRect.minY))
        default:
            finish(c)
        }
    }

    private func finish(_ raw: Capture, forceEditor: Bool = false) {
        Output.playShutter()
        AddOns.process(raw) { c in self.deliverFinished(c, forceEditor: forceEditor) }
    }

    private func deliverFinished(_ c: Capture, forceEditor: Bool) {
        defer {
            AddOns.all.forEach { $0.didCapture(c) }
            Onboarding.didCapture()
        }
        History.add(c)
        let p = Prefs.shared
        if p.autoCopy { Output.copy(c) }
        if p.autoSave { Output.save(c) }
        if forceEditor { EditorController.open(c); return }
        switch p.afterCapture {
        case .preview: QuickPreview.show(c)
        case .editor: EditorController.open(c)
        case .copyOnly:
            Toast.show(p.autoCopy ? L("Copied to clipboard", "In die Zwischenablage kopiert") : L("Captured", "Aufgenommen"))
            if !p.autoCopy && !p.autoSave { Output.save(c) }
        }
    }
}

/// Big countdown in the middle of the screen before a timed capture.
enum Countdown {
    static func run(seconds: Int, then action: @escaping () -> Void) {
        let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main ?? NSScreen.screens[0]
        let size = NSSize(width: 140, height: 140)
        let p = NSPanel(contentRect: NSRect(x: screen.frame.midX - 70, y: screen.frame.midY - 70, width: size.width, height: size.height),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .statusBar
        p.isOpaque = false
        p.backgroundColor = .clear
        p.ignoresMouseEvents = true
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let bg = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        bg.material = .hudWindow
        bg.appearance = NSAppearance(named: .vibrantDark)
        bg.state = .active
        bg.wantsLayer = true
        bg.layer?.cornerRadius = 28
        let label = NSTextField(labelWithString: "\(seconds)")
        label.font = .monospacedDigitSystemFont(ofSize: 72, weight: .bold)
        label.textColor = .white
        label.alignment = .center
        label.frame = NSRect(x: 0, y: 25, width: size.width, height: 90)
        bg.addSubview(label)
        p.contentView = bg
        p.orderFrontRegardless()
        var left = seconds
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            left -= 1
            if left <= 0 {
                t.invalidate()
                p.orderOut(nil)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: action)
            } else {
                label.stringValue = "\(left)"
            }
        }
    }
}

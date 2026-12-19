import AppKit
import ImageIO
import UniformTypeIdentifiers

/// A finished capture: pixels plus how many pixels make one point.
struct Capture {
    var image: CGImage
    var scale: CGFloat
    var pointSize: NSSize { NSSize(width: CGFloat(image.width) / scale, height: CGFloat(image.height) / scale) }

    var nsImage: NSImage { NSImage(cgImage: image, size: pointSize) }
}

enum Output {
    static func data(_ c: Capture, format: ImageFormat? = nil) -> Data? {
        let fmt = format ?? Prefs.shared.format
        let type = (fmt == .png ? UTType.png : UTType.jpeg).identifier as CFString
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(data, type, 1, nil) else { return nil }
        var props: [CFString: Any] = [:]
        if Prefs.shared.retinaDPI {
            let dpi = 72 * c.scale
            props[kCGImagePropertyDPIWidth] = dpi
            props[kCGImagePropertyDPIHeight] = dpi
        }
        if fmt == .jpg { props[kCGImageDestinationLossyCompressionQuality] = 0.9 }
        CGImageDestinationAddImage(dest, c.image, props as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return data as Data
    }

    static func copy(_ c: Capture) {
        let pb = NSPasteboard.general
        pb.clearContents()
        let item = NSPasteboardItem()
        if let png = data(c, format: .png) { item.setData(png, forType: .png) }
        if let tiff = c.nsImage.tiffRepresentation { item.setData(tiff, forType: .tiff) }
        pb.writeObjects([item])
    }

    static func copy(text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    static func fileName(ext: String, kind: String = "capture") -> String {
        if let custom = AddOns.all.lazy.compactMap({ $0.fileName(kind: kind) }).first { return "\(custom).\(ext)" }
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        return (kind == "recording" ? "Cropwell Recording " : "Cropwell ") + "\(f.string(from: Date())).\(ext)"
    }

    /// Saves into the chosen folder and returns the file.
    @discardableResult
    static func save(_ c: Capture) -> URL? {
        let folder = Prefs.shared.saveFolderURL
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(fileName(ext: Prefs.shared.format.rawValue))
        guard let d = data(c) else { return nil }
        do { try d.write(to: url); return url } catch {
            Toast.show(L("Couldn't save: ", "Sichern fehlgeschlagen: ") + error.localizedDescription)
            return nil
        }
    }

    static func saveAs(_ c: Capture, from window: NSWindow?) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = fileName(ext: Prefs.shared.format.rawValue)
        panel.allowedContentTypes = [.png, .jpeg]
        panel.directoryURL = Prefs.shared.saveFolderURL
        let done: (NSApplication.ModalResponse) -> Void = { r in
            guard r == .OK, let url = panel.url else { return }
            let fmt: ImageFormat = url.pathExtension.lowercased().hasPrefix("jp") ? .jpg : .png
            if let d = data(c, format: fmt) { try? d.write(to: url) }
        }
        if let window { panel.beginSheetModal(for: window, completionHandler: done) } else { done(panel.runModal()) }
    }

    /// A temporary file for drag and drop.
    static func tempFile(_ c: Capture) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName(ext: "png"))
        guard let d = data(c, format: .png) else { return nil }
        try? d.write(to: url)
        return url
    }

    static func playShutter() {
        guard Prefs.shared.playSound else { return }
        let path = "/System/Library/Components/CoreAudio.component/Contents/SharedSupport/SystemSounds/system/Screen Capture.aif"
        if FileManager.default.fileExists(atPath: path) {
            NSSound(contentsOfFile: path, byReference: true)?.play()
        } else {
            NSSound(named: "Tink")?.play()
        }
    }
}

// MARK: - History

enum History {
    static var folder: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Cropwell/History", isDirectory: true)
    }

    static func add(_ c: Capture) {
        guard Prefs.shared.keepHistory else { return }
        DispatchQueue.global(qos: .utility).async {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let name = "\(Int(Date().timeIntervalSince1970 * 1000))@\(Int(c.scale))x.png"
            if let d = Output.data(c, format: .png) { try? d.write(to: folder.appendingPathComponent(name)) }
            prune(keep: 50)
        }
    }

    static func items(limit: Int = 12) -> [URL] {
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return urls.filter { $0.pathExtension == "png" }.sorted { $0.lastPathComponent > $1.lastPathComponent }.prefix(limit).map { $0 }
    }

    static func load(_ url: URL) -> Capture? {
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
              let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return nil }
        let name = url.deletingPathExtension().lastPathComponent
        var scale: CGFloat = 1
        if let at = name.lastIndex(of: "@"), let s = Double(name[name.index(after: at)...].dropLast()) { scale = s }
        return Capture(image: img, scale: scale)
    }

    static func prune(keep: Int) {
        let all = items(limit: 10_000)
        for u in all.dropFirst(keep) { try? FileManager.default.removeItem(at: u) }
    }

    static func clear() { try? FileManager.default.removeItem(at: folder) }
}

// MARK: - Toast

enum Toast {
    private static var panel: NSPanel?

    static func show(_ text: String, symbol: String = "checkmark.circle.fill") {
        panel?.orderOut(nil)
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .white
        label.lineBreakMode = .byTruncatingTail
        label.maximumNumberOfLines = 2
        label.preferredMaxLayoutWidth = 420
        let icon = NSImageView(image: NSImage(systemSymbolName: symbol, accessibilityDescription: nil) ?? NSImage())
        icon.contentTintColor = .white
        icon.symbolConfiguration = .init(pointSize: 16, weight: .semibold)
        let stack = NSStackView(views: [icon, label])
        stack.spacing = 8
        stack.edgeInsets = NSEdgeInsets(top: 10, left: 14, bottom: 10, right: 16)
        let size = stack.fittingSize
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let frame = NSRect(x: screen.frame.midX - size.width / 2, y: screen.visibleFrame.minY + 80, width: size.width, height: size.height)
        let p = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .statusBar
        p.isOpaque = false
        p.backgroundColor = .clear
        p.ignoresMouseEvents = true
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let bg = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        bg.material = .hudWindow
        bg.state = .active
        bg.appearance = NSAppearance(named: .vibrantDark)
        bg.wantsLayer = true
        bg.layer?.cornerRadius = size.height / 2
        bg.layer?.masksToBounds = true
        stack.frame = bg.bounds
        bg.addSubview(stack)
        p.contentView = bg
        p.orderFrontRegardless()
        panel = p
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            guard panel === p else { return }
            NSAnimationContext.runAnimationGroup({ $0.duration = 0.25; p.animator().alphaValue = 0 }) { p.orderOut(nil) }
        }
    }
}

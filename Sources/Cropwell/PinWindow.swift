import AppKit

/// A screenshot floating above all windows. Drag to move, scroll or pinch to resize, double-click or Esc to close.
final class PinWindow: NSPanel {
    private static var pins: [PinWindow] = []
    private var capture: Capture
    private let imageView = NSImageView()
    private let aspect: CGFloat

    static func pin(_ c: Capture, near frame: NSRect? = nil, at origin: CGPoint? = nil) {
        let p = PinWindow(c)
        if let origin {
            p.setFrameOrigin(origin)
        } else if let frame {
            p.setFrameOrigin(CGPoint(x: frame.midX - p.frame.width / 2, y: frame.midY - p.frame.height / 2))
        } else {
            p.center()
        }
        pins.append(p)
        p.orderFrontRegardless()
        p.makeKey()
    }

    static func closeAll() { pins.forEach { $0.close() } }

    private init(_ c: Capture) {
        capture = c
        let size = c.pointSize
        let screen = NSScreen.main?.visibleFrame.size ?? size
        let f = min(1, screen.width * 0.8 / size.width, screen.height * 0.8 / size.height)
        aspect = size.width / max(size.height, 1)
        super.init(contentRect: NSRect(x: 0, y: 0, width: size.width * f, height: size.height * f),
                   styleMask: [.borderless, .nonactivatingPanel, .resizable], backing: .buffered, defer: false)
        level = .floating
        isFloatingPanel = true
        hidesOnDeactivate = false
        isMovableByWindowBackground = true
        hasShadow = true
        backgroundColor = .clear
        isOpaque = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        contentAspectRatio = size
        imageView.image = c.nsImage
        imageView.imageScaling = .scaleProportionallyUpOrDown
        imageView.wantsLayer = true
        imageView.layer?.borderColor = NSColor.white.withAlphaComponent(0.35).cgColor
        imageView.layer?.borderWidth = 1
        imageView.layer?.cornerRadius = 4
        imageView.layer?.masksToBounds = true
        imageView.unregisterDraggedTypes()
        contentView = imageView
    }

    override var canBecomeKey: Bool { true }

    override func close() {
        PinWindow.pins.removeAll { $0 === self }
        super.close()
    }

    override func mouseUp(with e: NSEvent) {
        if e.clickCount == 2 { close() } else { super.mouseUp(with: e) }
    }

    override func keyDown(with e: NSEvent) {
        if e.keyCode == 53 { close(); return }
        if e.modifierFlags.contains(.command), let c = e.charactersIgnoringModifiers?.lowercased() {
            switch c {
            case "c": Output.copy(capture); Toast.show(L("Copied", "Kopiert")); return
            case "w": close(); return
            case "e": edit(); return
            default: break
            }
        }
        super.keyDown(with: e)
    }

    override func scrollWheel(with e: NSEvent) {
        let factor = 1 + e.scrollingDeltaY * (e.hasPreciseScrollingDeltas ? 0.004 : 0.04)
        resize(by: factor)
    }

    override func magnify(with e: NSEvent) { resize(by: 1 + e.magnification) }

    private func resize(by factor: CGFloat) {
        var f = frame
        let w = min(max(60, f.width * factor), 6000)
        let h = w / aspect
        f.origin.x -= (w - f.width) / 2
        f.origin.y -= (h - f.height) / 2
        f.size = NSSize(width: w, height: h)
        setFrame(f, display: true)
    }

    override func rightMouseDown(with e: NSEvent) {
        let m = NSMenu()
        m.addItem(withTitle: L("Copy", "Kopieren"), action: #selector(copyItem), keyEquivalent: "c").target = self
        m.addItem(withTitle: L("Save", "Sichern"), action: #selector(saveItem), keyEquivalent: "s").target = self
        m.addItem(withTitle: L("Edit", "Bearbeiten"), action: #selector(edit), keyEquivalent: "e").target = self
        m.addItem(.separator())
        let o = NSMenuItem(title: L("Opacity", "Deckkraft"), action: nil, keyEquivalent: "")
        let sub = NSMenu()
        for v in [100, 80, 60, 40] {
            let it = sub.addItem(withTitle: "\(v) %", action: #selector(setOpacity(_:)), keyEquivalent: "")
            it.target = self
            it.tag = v
            it.state = Int((alphaValue * 100).rounded()) == v ? .on : .off
        }
        o.submenu = sub
        m.addItem(o)
        let through = m.addItem(withTitle: L("Click Through", "Durchklickbar"), action: #selector(toggleClickThrough), keyEquivalent: "")
        through.target = self
        m.addItem(withTitle: L("Actual Size", "Originalgröße"), action: #selector(actualSize), keyEquivalent: "0").target = self
        m.addItem(.separator())
        m.addItem(withTitle: L("Close", "Schließen"), action: #selector(closeItem), keyEquivalent: "w").target = self
        m.addItem(withTitle: L("Close All Pins", "Alle angehefteten schließen"), action: #selector(closeAllItem), keyEquivalent: "").target = self
        NSMenu.popUpContextMenu(m, with: e, for: imageView)
    }

    @objc private func copyItem() { Output.copy(capture); Toast.show(L("Copied", "Kopiert")) }
    @objc private func saveItem() { if let u = Output.save(capture) { Toast.show(L("Saved ", "Gesichert: ") + u.lastPathComponent) } }
    @objc private func edit() { EditorController.open(capture); close() }
    @objc private func setOpacity(_ i: NSMenuItem) { alphaValue = CGFloat(i.tag) / 100 }
    @objc private func closeItem() { close() }
    @objc private func closeAllItem() { PinWindow.closeAll() }

    @objc private func toggleClickThrough() {
        ignoresMouseEvents = true
        alphaValue = min(alphaValue, 0.6)
        Toast.show(L("Pin is click-through. Use the menu bar to close all pins.",
                     "Durchklickbar. Über die Menüleiste alle angehefteten schließen."), symbol: "pin")
    }

    @objc private func actualSize() {
        let s = capture.pointSize
        setFrame(NSRect(x: frame.midX - s.width / 2, y: frame.midY - s.height / 2, width: s.width, height: s.height), display: true)
    }
}

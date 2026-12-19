import AppKit

/// The small floating thumbnail after a capture: click to edit, drag into any app, or use the buttons.
final class QuickPreview: NSPanel {
    private static var current: QuickPreview?
    private var addOnHandlers: [BlockButton] = []
    private var capture: Capture
    private var closeTimer: Timer?
    private let buttons = NSStackView()
    private var hovering = false

    static func show(_ c: Capture) {
        current?.dismiss(animated: false)
        let p = QuickPreview(c)
        current = p
        p.present()
    }

    private init(_ c: Capture) {
        capture = c
        let s = c.pointSize
        let maxW: CGFloat = 260, maxH: CGFloat = 190
        let f = min(maxW / max(s.width, 1), maxH / max(s.height, 1), 1)
        let size = NSSize(width: max(140, s.width * f), height: max(90, s.height * f))
        super.init(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        level = .floating
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let root = PreviewContentView(frame: NSRect(origin: .zero, size: size), owner: self)
        root.wantsLayer = true
        root.layer?.cornerRadius = 10
        root.layer?.masksToBounds = true
        root.layer?.borderWidth = 1
        root.layer?.borderColor = NSColor.white.withAlphaComponent(0.3).cgColor
        root.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.5).cgColor
        let iv = NSImageView(frame: root.bounds)
        iv.image = c.nsImage
        iv.imageScaling = .scaleProportionallyUpOrDown
        iv.autoresizingMask = [.width, .height]
        iv.unregisterDraggedTypes()
        root.addSubview(iv)

        func btn(_ sym: String, _ tip: String, _ sel: Selector) -> NSButton {
            let b = NSButton(image: NSImage(systemSymbolName: sym, accessibilityDescription: tip)!, target: self, action: sel)
            b.isBordered = false
            b.contentTintColor = .white
            b.toolTip = tip
            b.symbolConfiguration = .init(pointSize: 14, weight: .semibold)
            b.widthAnchor.constraint(equalToConstant: 28).isActive = true
            b.heightAnchor.constraint(equalToConstant: 28).isActive = true
            b.wantsLayer = true
            b.layer?.cornerRadius = 14
            b.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.6).cgColor
            return b
        }
        buttons.setViews([btn("doc.on.doc", L("Copy", "Kopieren"), #selector(copyTapped)),
                          btn("square.and.arrow.down", L("Save", "Sichern"), #selector(saveTapped)),
                          btn("pencil.tip", L("Edit", "Bearbeiten"), #selector(editTapped)),
                          btn("pin", L("Pin", "Anheften"), #selector(pinTapped)),
                          btn("text.viewfinder", L("Text", "Text"), #selector(ocrTapped))]
                         + AddOns.all.flatMap { $0.previewButtons(for: c) }.map { x in
                             let b = btn(x.symbol, x.title, #selector(closeTapped))
                             let run = BlockButton(title: "") { [weak self] in self?.dismiss(animated: true); x.action() }
                             addOnHandlers.append(run)
                             b.target = run
                             b.action = #selector(BlockButton.fire)
                             return b
                         }
                         + [btn("xmark", L("Close", "Schließen"), #selector(closeTapped))], in: .center)
        buttons.spacing = 6
        buttons.frame = NSRect(x: 0, y: 8, width: size.width, height: 28)
        buttons.autoresizingMask = [.width]
        buttons.alphaValue = 0
        root.addSubview(buttons)
        contentView = root
    }

    private func present() {
        let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main ?? NSScreen.screens[0]
        let v = screen.visibleFrame
        let target = NSPoint(x: v.maxX - frame.width - 20, y: v.minY + 20)
        setFrameOrigin(NSPoint(x: v.maxX + 10, y: target.y))
        alphaValue = 0
        orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.22
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            animator().setFrameOrigin(target)
            animator().alphaValue = 1
        }
        scheduleClose()
    }

    private func scheduleClose() {
        closeTimer?.invalidate()
        let secs = Prefs.shared.previewSeconds
        guard secs > 0 else { return }
        closeTimer = Timer.scheduledTimer(withTimeInterval: secs, repeats: false) { [weak self] _ in
            guard let self, !self.hovering else { return }
            self.dismiss(animated: true)
        }
    }

    func hover(_ on: Bool) {
        hovering = on
        NSAnimationContext.runAnimationGroup { $0.duration = 0.15; buttons.animator().alphaValue = on ? 1 : 0 }
        if !on { scheduleClose() }
    }

    func dismiss(animated: Bool) {
        closeTimer?.invalidate()
        if QuickPreview.current === self { QuickPreview.current = nil }
        guard animated else { orderOut(nil); return }
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.2
            animator().alphaValue = 0
            animator().setFrameOrigin(NSPoint(x: frame.minX + 40, y: frame.minY))
        }) { self.orderOut(nil) }
    }

    func dragCapture() -> Capture { capture }

    @objc private func copyTapped() { Output.copy(capture); Toast.show(L("Copied to clipboard", "In die Zwischenablage kopiert")); dismiss(animated: true) }
    @objc private func saveTapped() {
        if let u = Output.save(capture) { Toast.show(L("Saved ", "Gesichert: ") + u.lastPathComponent, symbol: "square.and.arrow.down.fill") }
        dismiss(animated: true)
    }
    @objc func editTapped() { dismiss(animated: false); EditorController.open(capture) }
    @objc private func pinTapped() { dismiss(animated: false); PinWindow.pin(capture) }
    @objc private func ocrTapped() { OCR.recognizeAndCopy(capture.image) }
    @objc private func closeTapped() { dismiss(animated: true) }
}

private final class PreviewContentView: NSView, NSDraggingSource {
    weak var owner: QuickPreview?
    private var downPoint: NSPoint?

    init(frame: NSRect, owner: QuickPreview) {
        self.owner = owner
        super.init(frame: frame)
        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self, userInfo: nil))
    }

    required init?(coder: NSCoder) { fatalError() }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseEntered(with e: NSEvent) { owner?.hover(true) }
    override func mouseExited(with e: NSEvent) { owner?.hover(false) }
    override func mouseDown(with e: NSEvent) { downPoint = e.locationInWindow }

    override func mouseUp(with e: NSEvent) {
        if downPoint != nil { owner?.editTapped() }
        downPoint = nil
    }

    override func mouseDragged(with e: NSEvent) {
        guard let d = downPoint, hypot(e.locationInWindow.x - d.x, e.locationInWindow.y - d.y) > 4,
              let c = owner?.dragCapture(), let url = Output.tempFile(c) else { return }
        downPoint = nil
        let item = NSDraggingItem(pasteboardWriter: url as NSURL)
        item.setDraggingFrame(bounds, contents: c.nsImage)
        beginDraggingSession(with: [item], event: e, source: self)
    }

    func draggingSession(_ s: NSDraggingSession, sourceOperationMaskFor c: NSDraggingContext) -> NSDragOperation { .copy }

    func draggingSession(_ s: NSDraggingSession, endedAt p: NSPoint, operation: NSDragOperation) {
        if operation != [] { owner?.dismiss(animated: true) }
    }
}

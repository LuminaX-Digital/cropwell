import AppKit
import CropwellCore

/// Captures a region again and again while it scrolls, and stitches the frames.
/// Manual: the user scrolls. Auto: Cropwell posts scroll events (needs control permission).
final class ScrollCapture {
    private static var current: ScrollCapture?

    private let rect: CGRect   // Cocoa global points
    private let screen: NSScreen
    private let completion: (Capture?) -> Void
    private var stitcher: Stitcher?
    private var scale: CGFloat = 2
    private var timer: Timer?
    private var busy = false
    private var auto = false
    private var idleFrames = 0
    private var frameWindow: NSWindow?
    private var panel: NSPanel?
    private var status: NSTextField?
    private var autoButton: NSButton?

    static func start(rect: CGRect, screen: NSScreen, completion: @escaping (Capture?) -> Void) {
        current?.finish(cancelled: true)
        let s = ScrollCapture(rect: rect, screen: screen, completion: completion)
        current = s
        s.begin()
    }

    private init(rect: CGRect, screen: NSScreen, completion: @escaping (Capture?) -> Void) {
        self.rect = rect
        self.screen = screen
        self.completion = completion
    }

    private func begin() {
        showChrome()
        timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { [weak self] _ in self?.tick() }
        tick()
    }

    private func showChrome() {
        // Dashed frame around the area. Cropwell's own windows are left out of every capture.
        let fw = NSWindow(contentRect: rect.insetBy(dx: -3, dy: -3), styleMask: .borderless, backing: .buffered, defer: false)
        fw.isOpaque = false
        fw.backgroundColor = .clear
        fw.ignoresMouseEvents = true
        fw.level = .statusBar
        fw.hasShadow = false
        fw.isReleasedWhenClosed = false
        fw.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        fw.contentView = DashedFrameView()
        fw.orderFrontRegardless()
        frameWindow = fw

        let status = NSTextField(labelWithString: L("Scroll down slowly…", "Langsam nach unten scrollen …"))
        status.font = .systemFont(ofSize: 13, weight: .medium)
        status.textColor = .white
        self.status = status
        let auto = NSButton(title: L("Auto-Scroll", "Auto-Scroll"), target: self, action: #selector(toggleAuto))
        auto.bezelStyle = .rounded
        autoButton = auto
        let done = NSButton(title: L("Done", "Fertig"), target: self, action: #selector(doneTapped))
        done.bezelStyle = .rounded
        done.keyEquivalent = "\r"
        let cancel = NSButton(title: L("Cancel", "Abbrechen"), target: self, action: #selector(cancelTapped))
        cancel.bezelStyle = .rounded
        cancel.keyEquivalent = "\u{1b}"
        let stack = NSStackView(views: [status, auto, cancel, done])
        stack.spacing = 10
        stack.edgeInsets = NSEdgeInsets(top: 8, left: 14, bottom: 8, right: 10)
        let size = NSSize(width: max(stack.fittingSize.width, 380), height: stack.fittingSize.height)
        var origin = CGPoint(x: rect.midX - size.width / 2, y: rect.minY - size.height - 12)
        if origin.y < screen.visibleFrame.minY + 4 { origin.y = rect.maxY + 12 }
        if origin.y + size.height > screen.visibleFrame.maxY { origin.y = rect.minY + 12 }
        origin.x = min(max(origin.x, screen.visibleFrame.minX + 4), screen.visibleFrame.maxX - size.width - 4)
        let p = NSPanel(contentRect: NSRect(origin: origin, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .statusBar
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hidesOnDeactivate = false
        p.isReleasedWhenClosed = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let bg = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        bg.material = .hudWindow
        bg.appearance = NSAppearance(named: .vibrantDark)
        bg.state = .active
        bg.wantsLayer = true
        bg.layer?.cornerRadius = 12
        stack.frame = bg.bounds
        bg.addSubview(stack)
        p.contentView = bg
        p.orderFrontRegardless()
        panel = p
    }

    private func tick() {
        guard !busy else { return }
        busy = true
        Task { @MainActor in
            defer { self.busy = false }
            guard let (img, sc) = try? await ScreenCapturer.capture(rect: rect, on: screen), let buf = PixelBuffer(image: img) else { return }
            if self.stitcher == nil {
                self.scale = sc
                self.stitcher = Stitcher(width: buf.width, height: buf.height)
            }
            guard let st = self.stitcher, buf.width == st.width, buf.height == st.height else { return }
            let added = st.add(buf)
            let h = Int(CGFloat(st.outputHeight) / self.scale)
            self.status?.stringValue = L("\(h) pt captured", "\(h) pt aufgenommen")
            if self.auto {
                self.idleFrames = added == 0 ? self.idleFrames + 1 : 0
                if self.idleFrames >= 4 || st.isFull { self.finish(cancelled: false); return }
                self.scrollOnce()
            }
            if st.isFull { self.finish(cancelled: false) }
        }
    }

    private func scrollOnce() {
        let primaryH = NSScreen.screens.first?.frame.height ?? 0
        let center = CGPoint(x: rect.midX, y: primaryH - rect.midY)
        CGWarpMouseCursorPosition(center)
        let amount = Int32(max(40, rect.height * 0.35))
        if let e = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: -amount, wheel2: 0, wheel3: 0) {
            e.location = center
            e.post(tap: .cghidEventTap)
        }
    }

    @objc private func toggleAuto() {
        guard AXIsProcessTrusted() else {
            Permissions.shared.requestControl()
            PermissionsWindow.shared.show()
            return
        }
        auto.toggle()
        idleFrames = 0
        autoButton?.title = auto ? L("Stop", "Stopp") : L("Auto-Scroll", "Auto-Scroll")
    }

    @objc private func doneTapped() { finish(cancelled: false) }
    @objc private func cancelTapped() { finish(cancelled: true) }

    private func finish(cancelled: Bool) {
        timer?.invalidate()
        timer = nil
        frameWindow?.orderOut(nil)
        panel?.orderOut(nil)
        if ScrollCapture.current === self { ScrollCapture.current = nil }
        guard !cancelled, let buf = stitcher?.result(), let img = buf.makeImage() else { completion(nil); return }
        completion(Capture(image: img, scale: scale))
    }
}

private final class DashedFrameView: NSView {
    override func draw(_ dirtyRect: NSRect) {
        let p = NSBezierPath(rect: bounds.insetBy(dx: 1.5, dy: 1.5))
        p.lineWidth = 2
        NSColor.white.setStroke()
        p.stroke()
        p.setLineDash([6, 6], count: 2, phase: 0)
        NSColor.systemPink.setStroke()
        p.stroke()
    }
}

import AppKit
import CropwellCore

enum OverlayMode { case region, windowOnly, color, ruler }

enum OverlayResult {
    case region(DisplayShot, CGRect)
    case window(DisplayShot, WindowInfo, CGRect)
    case fullscreen(DisplayShot)
    case cancelled
}

final class OverlayWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

/// Freezes all displays and lets the user pick an area, a window, a colour or measure distances.
final class SelectionSession {
    private static var current: SelectionSession?

    let mode: OverlayMode
    let shots: [DisplayShot]
    let windows: [WindowInfo]
    private var overlays: [OverlayWindow] = []
    private var views: [OverlayView] = []
    private let completion: (OverlayResult) -> Void
    private var finished = false
    var windowMode: Bool

    static func start(mode: OverlayMode, shots: [DisplayShot], completion: @escaping (OverlayResult) -> Void) {
        current?.finish(.cancelled)
        let s = SelectionSession(mode: mode, shots: shots, completion: completion)
        current = s
        s.show()
    }

    init(mode: OverlayMode, shots: [DisplayShot], completion: @escaping (OverlayResult) -> Void) {
        self.mode = mode
        self.shots = shots
        self.completion = completion
        windows = (mode == .region || mode == .windowOnly) ? ScreenCapturer.visibleWindows() : []
        windowMode = mode == .windowOnly
    }

    private func show() {
        for shot in shots {
            let w = OverlayWindow(contentRect: shot.screen.frame, styleMask: .borderless, backing: .buffered, defer: false, screen: shot.screen)
            w.setFrame(shot.screen.frame, display: false)
            w.level = .screenSaver
            w.isOpaque = true
            w.backgroundColor = .black
            w.hasShadow = false
            w.animationBehavior = .none
            w.acceptsMouseMovedEvents = true
            w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            w.isReleasedWhenClosed = false
            let v = OverlayView(frame: NSRect(origin: .zero, size: shot.screen.frame.size), shot: shot, session: self)
            w.contentView = v
            overlays.append(w)
            views.append(v)
        }
        NSApp.activate(ignoringOtherApps: true)
        let mouse = NSEvent.mouseLocation
        for (w, v) in zip(overlays, views) {
            w.orderFrontRegardless()
            if w.frame.contains(mouse) { w.makeKeyAndOrderFront(nil); w.makeFirstResponder(v) }
        }
        if !overlays.contains(where: { $0.isKeyWindow }), let w = overlays.first {
            w.makeKeyAndOrderFront(nil)
            w.makeFirstResponder(views.first)
        }
        NSCursor.hide()
        refreshAll()
    }

    func refreshAll() { views.forEach { $0.needsDisplay = true } }

    /// Moves keyboard focus to the overlay under the mouse.
    func focus(_ v: OverlayView) {
        guard let w = v.window, !w.isKeyWindow else { return }
        w.makeKeyAndOrderFront(nil)
        w.makeFirstResponder(v)
    }

    func finish(_ r: OverlayResult) {
        guard !finished else { return }
        finished = true
        NSCursor.unhide()
        overlays.forEach { $0.orderOut(nil) }
        overlays.removeAll()
        views.removeAll()
        if SelectionSession.current === self { SelectionSession.current = nil }
        // Let the window server drop the overlays before anything else captures the screen.
        DispatchQueue.main.async { self.completion(r) }
    }

    func window(at globalPoint: CGPoint) -> WindowInfo? {
        windows.first { $0.frame.contains(globalPoint) }
    }
}

final class OverlayView: NSView {
    let shot: DisplayShot
    unowned let session: SelectionSession

    private var mouse: CGPoint?            // view coordinates, nil when the cursor is on another screen
    private var dragStart: CGPoint?
    private var selection: CGRect?
    private var moving = false
    private var lastDrag: CGPoint?
    private var hovered: WindowInfo?

    init(frame: NSRect, shot: DisplayShot, session: SelectionSession) {
        self.shot = shot
        self.session = session
        super.init(frame: frame)
        let loc = NSEvent.mouseLocation
        if shot.screen.frame.contains(loc) { mouse = toView(loc) }
        updateHover()
    }

    required init?(coder: NSCoder) { fatalError() }

    /// Used by the self-test to draw a frozen state.
    func simulate(mouse m: CGPoint, selection s: CGRect?) {
        mouse = m
        selection = s
        dragStart = s == nil ? nil : s!.origin
        updateHover()
    }

    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }

    private func toView(_ global: CGPoint) -> CGPoint {
        CGPoint(x: global.x - shot.screen.frame.minX, y: global.y - shot.screen.frame.minY)
    }

    private func toGlobal(_ p: CGPoint) -> CGPoint {
        CGPoint(x: p.x + shot.screen.frame.minX, y: p.y + shot.screen.frame.minY)
    }

    /// Pixel position (top-left origin) for a view point.
    private func pixel(_ p: CGPoint) -> (Int, Int) {
        (Int(p.x * shot.scale), Int((bounds.height - p.y) * shot.scale))
    }

    private func updateHover() {
        guard session.mode == .region || session.mode == .windowOnly, let m = mouse, dragStart == nil else {
            hovered = nil
            return
        }
        hovered = (session.windowMode || session.mode == .region) ? session.window(at: toGlobal(m)) : nil
    }

    // MARK: Mouse

    override func mouseEntered(with event: NSEvent) { session.focus(self) }

    override func mouseExited(with event: NSEvent) {
        mouse = nil
        needsDisplay = true
    }

    override func mouseMoved(with event: NSEvent) {
        mouse = convert(event.locationInWindow, from: nil)
        session.focus(self)
        updateHover()
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        mouse = p
        switch session.mode {
        case .color:
            copyColor(at: p)
            session.finish(.cancelled)
        case .ruler:
            dragStart = p
            selection = nil
        case .region, .windowOnly:
            if session.windowMode { return }
            dragStart = p
            lastDrag = p
            selection = nil
        }
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        mouse = p
        guard var start = dragStart else { return }
        if moving, let last = lastDrag, let sel = selection {
            let dx = p.x - last.x, dy = p.y - last.y
            selection = sel.offsetBy(dx: dx, dy: dy)
            start.x += dx
            start.y += dy
            dragStart = start
        } else {
            var r = CGRect(x: min(start.x, p.x), y: min(start.y, p.y), width: abs(p.x - start.x), height: abs(p.y - start.y))
            let f = event.modifierFlags
            if f.contains(.shift) {
                let s = max(r.width, r.height)
                r = CGRect(x: p.x < start.x ? start.x - s : start.x, y: p.y < start.y ? start.y - s : start.y, width: s, height: s)
            }
            if f.contains(.option) {
                r = CGRect(x: start.x - abs(p.x - start.x), y: start.y - abs(p.y - start.y),
                           width: abs(p.x - start.x) * 2, height: abs(p.y - start.y) * 2)
            }
            selection = r.intersection(bounds)
        }
        lastDrag = p
        hovered = nil
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        defer { dragStart = nil; moving = false; needsDisplay = true }
        if session.mode == .ruler {
            if let sel = selection, sel.width > 2 {
                let txt = "\(Int(sel.width.rounded())) × \(Int(sel.height.rounded()))"
                Output.copy(text: txt)
                Toast.show(L("Copied \(txt) pt", "\(txt) pt kopiert"), symbol: "ruler")
            }
            selection = nil
            return
        }
        if session.windowMode || (selection.map { $0.width < 4 || $0.height < 4 } ?? true) {
            if let w = hovered ?? (mouse.flatMap { session.window(at: toGlobal($0)) }) {
                session.finish(.window(shot, w, w.frame.offsetBy(dx: -shot.screen.frame.minX, dy: -shot.screen.frame.minY).intersection(bounds)))
            }
            return
        }
        if let sel = selection?.integral { session.finish(.region(shot, sel)) }
    }

    override func rightMouseDown(with event: NSEvent) { session.finish(.cancelled) }

    // MARK: Keys

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 53: session.finish(.cancelled)  // Esc
        case 36, 76:  // Return: whole screen, or the current selection
            if let sel = selection?.integral, sel.width > 3 { session.finish(.region(shot, sel)) } else { session.finish(.fullscreen(shot)) }
        case 49:  // Space: move the selection while dragging, otherwise toggle window picking
            if dragStart != nil, selection != nil { moving = true } else if session.mode == .region || session.mode == .windowOnly {
                session.windowMode.toggle()
                updateHover()
                session.refreshAll()
            }
        case 8:  // C copies the colour under the cursor
            if let m = mouse { copyColor(at: m); if session.mode == .color { session.finish(.cancelled) } }
        case 123, 124, 125, 126:  // arrows nudge the cursor by one point (Shift: ten)
            let step: CGFloat = event.modifierFlags.contains(.shift) ? 10 : 1
            var d = CGPoint.zero
            switch event.keyCode {
            case 123: d.x = -step
            case 124: d.x = step
            case 125: d.y = step
            default: d.y = -step
            }
            let cur = NSEvent.mouseLocation
            let primaryH = NSScreen.screens.first?.frame.height ?? 0
            CGWarpMouseCursorPosition(CGPoint(x: cur.x + d.x, y: primaryH - cur.y + d.y))
            mouse = toView(CGPoint(x: cur.x + d.x, y: cur.y - d.y))
            needsDisplay = true
        default: super.keyDown(with: event)
        }
    }

    override func keyUp(with event: NSEvent) {
        if event.keyCode == 49 { moving = false }
    }

    private func copyColor(at p: CGPoint) {
        guard let px = shot.pixels else { return }
        let (x, y) = pixel(p)
        let s = Prefs.shared.colorFormat.string(px.rgb(x, y))
        Output.copy(text: s)
        Toast.show(L("Copied \(s)", "\(s) kopiert"), symbol: "eyedropper")
    }

    // MARK: Drawing

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.interpolationQuality = .none
        ctx.draw(shot.image, in: bounds)

        let dim = NSColor.black.withAlphaComponent(0.32)
        switch session.mode {
        case .region, .windowOnly:
            if let sel = selection {
                dim.setFill()
                let p = NSBezierPath(rect: bounds)
                p.append(NSBezierPath(rect: sel))
                p.windingRule = .evenOdd
                p.fill()
                drawSelectionFrame(sel)
                drawSizeLabel(for: sel)
            } else if let h = hovered {
                let r = h.frame.offsetBy(dx: -shot.screen.frame.minX, dy: -shot.screen.frame.minY)
                dim.setFill()
                let p = NSBezierPath(rect: bounds)
                p.append(NSBezierPath(rect: r))
                p.windingRule = .evenOdd
                p.fill()
                NSColor.systemBlue.withAlphaComponent(0.18).setFill()
                r.fill()
                NSColor.systemBlue.setStroke()
                let b = NSBezierPath(rect: r.insetBy(dx: 1.5, dy: 1.5))
                b.lineWidth = 3
                b.stroke()
                if session.windowMode || selection == nil {
                    drawPill(h.owner.isEmpty ? h.title : h.owner, at: CGPoint(x: r.midX, y: r.maxY - 26), center: true)
                }
            } else {
                dim.withAlphaComponent(session.windowMode ? 0.32 : 0.12).setFill()
                bounds.fill()
            }
            if let m = mouse, !session.windowMode, dragStart == nil { drawCrosshair(at: m) }
            if let m = mouse, dragStart != nil, !moving { drawCrosshair(at: m, full: false) }
        case .color:
            break
        case .ruler:
            if let m = mouse { drawRuler(at: m) }
            if let sel = selection {
                NSColor.systemPink.withAlphaComponent(0.15).setFill()
                sel.fill()
                NSColor.systemPink.setStroke()
                NSBezierPath(rect: sel.insetBy(dx: 0.5, dy: 0.5)).stroke()
                drawSizeLabel(for: sel)
            }
        }

        if let m = mouse, Prefs.shared.showMagnifier || session.mode == .color || session.mode == .ruler {
            drawLoupe(at: m)
        }
        if mouse != nil { drawHint() }
    }

    private func drawSelectionFrame(_ sel: CGRect) {
        NSColor.white.setStroke()
        let p = NSBezierPath(rect: sel.insetBy(dx: -0.5, dy: -0.5))
        p.lineWidth = 1
        p.stroke()
        NSColor.black.withAlphaComponent(0.5).setStroke()
        let o = NSBezierPath(rect: sel.insetBy(dx: -1.5, dy: -1.5))
        o.lineWidth = 1
        o.setLineDash([4, 4], count: 2, phase: 0)
        o.stroke()
    }

    private func drawSizeLabel(for sel: CGRect) {
        let w = Int((sel.width * shot.scale).rounded()), h = Int((sel.height * shot.scale).rounded())
        var y = sel.minY - 26
        if y < 4 { y = sel.minY + 6 }
        drawPill("\(w) × \(h)", at: CGPoint(x: sel.minX, y: y))
    }

    private func drawPill(_ text: String, at p: CGPoint, center: Bool = false) {
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold),
                                                    .foregroundColor: NSColor.white]
        let s = NSAttributedString(string: text, attributes: attrs)
        let size = s.size()
        var r = CGRect(x: p.x, y: p.y, width: size.width + 14, height: size.height + 6)
        if center { r.origin.x -= r.width / 2 }
        r.origin.x = min(max(r.minX, 4), bounds.width - r.width - 4)
        NSColor.black.withAlphaComponent(0.75).setFill()
        NSBezierPath(roundedRect: r, xRadius: r.height / 2, yRadius: r.height / 2).fill()
        s.draw(at: CGPoint(x: r.minX + 7, y: r.minY + 3))
    }

    private func drawCrosshair(at m: CGPoint, full: Bool = true) {
        let ctx = NSGraphicsContext.current!.cgContext
        ctx.saveGState()
        ctx.setLineWidth(1)
        let x = floor(m.x) + 0.5, y = floor(m.y) + 0.5
        for (color, dash) in [(NSColor.white, CGFloat(0)), (NSColor.black, CGFloat(4))] {
            ctx.setStrokeColor(color.withAlphaComponent(0.85).cgColor)
            ctx.setLineDash(phase: dash, lengths: [4, 4])
            if full {
                ctx.move(to: CGPoint(x: 0, y: y)); ctx.addLine(to: CGPoint(x: bounds.width, y: y))
                ctx.move(to: CGPoint(x: x, y: 0)); ctx.addLine(to: CGPoint(x: x, y: bounds.height))
            } else {
                ctx.move(to: CGPoint(x: x - 12, y: y)); ctx.addLine(to: CGPoint(x: x + 12, y: y))
                ctx.move(to: CGPoint(x: x, y: y - 12)); ctx.addLine(to: CGPoint(x: x, y: y + 12))
            }
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    private func drawRuler(at m: CGPoint) {
        guard let px = shot.pixels else { return }
        let (x, y) = pixel(m)
        let s = Ruler.span(in: px, x: x, y: y)
        let sc = shot.scale
        let left = CGFloat(s.left) / sc, right = CGFloat(s.right + 1) / sc
        let top = bounds.height - CGFloat(s.top) / sc, bottom = bounds.height - CGFloat(s.bottom + 1) / sc
        let ctx = NSGraphicsContext.current!.cgContext
        ctx.saveGState()
        ctx.setStrokeColor(NSColor.systemPink.cgColor)
        ctx.setLineWidth(1)
        let my = floor(m.y) + 0.5, mx = floor(m.x) + 0.5
        ctx.move(to: CGPoint(x: left, y: my)); ctx.addLine(to: CGPoint(x: right, y: my))
        ctx.move(to: CGPoint(x: mx, y: bottom)); ctx.addLine(to: CGPoint(x: mx, y: top))
        for (a, b) in [(CGPoint(x: left, y: my - 5), CGPoint(x: left, y: my + 5)), (CGPoint(x: right, y: my - 5), CGPoint(x: right, y: my + 5)),
                       (CGPoint(x: mx - 5, y: top), CGPoint(x: mx + 5, y: top)), (CGPoint(x: mx - 5, y: bottom), CGPoint(x: mx + 5, y: bottom))] {
            ctx.move(to: a); ctx.addLine(to: b)
        }
        ctx.strokePath()
        ctx.restoreGState()
        let wPt = Int(((right - left)).rounded()), hPt = Int(((top - bottom)).rounded())
        drawPill("\(wPt) × \(hPt) pt", at: CGPoint(x: mx + 14, y: my + 12))
    }

    private func drawLoupe(at m: CGPoint) {
        guard let px = shot.pixels else { return }
        let cells = 15, cell: CGFloat = 9
        let size = CGFloat(cells) * cell
        let (cx, cy) = pixel(m)
        var origin = CGPoint(x: m.x + 22, y: m.y - size - 22 - 22)
        if origin.x + size > bounds.width - 4 { origin.x = m.x - size - 22 }
        if origin.y < 4 { origin.y = m.y + 22 }
        let box = CGRect(origin: origin, size: CGSize(width: size, height: size))
        let ctx = NSGraphicsContext.current!.cgContext
        ctx.saveGState()
        let clip = NSBezierPath(roundedRect: box, xRadius: 10, yRadius: 10)
        NSShadow.loupe.set()
        NSColor.black.setFill()
        clip.fill()
        ctx.restoreGState()
        ctx.saveGState()
        clip.addClip()
        ctx.interpolationQuality = .none
        let half = cells / 2
        let src = CGRect(x: cx - half, y: cy - half, width: cells, height: cells)
        if let sub = shot.image.cropping(to: src.intersection(CGRect(x: 0, y: 0, width: shot.image.width, height: shot.image.height))) {
            // Place the cropped part where it belongs inside the box (it may be clipped at screen edges).
            let offX = CGFloat(max(0, -Int(src.minX))), offY = CGFloat(max(0, -Int(src.minY)))
            let r = CGRect(x: box.minX + offX * cell, y: box.maxY - (offY + CGFloat(sub.height)) * cell,
                           width: CGFloat(sub.width) * cell, height: CGFloat(sub.height) * cell)
            ctx.draw(sub, in: r)
        }
        ctx.setStrokeColor(NSColor.black.withAlphaComponent(0.12).cgColor)
        ctx.setLineWidth(0.5)
        for i in 1..<cells {
            let o = CGFloat(i) * cell
            ctx.move(to: CGPoint(x: box.minX + o, y: box.minY)); ctx.addLine(to: CGPoint(x: box.minX + o, y: box.maxY))
            ctx.move(to: CGPoint(x: box.minX, y: box.minY + o)); ctx.addLine(to: CGPoint(x: box.maxX, y: box.minY + o))
        }
        ctx.strokePath()
        let center = CGRect(x: box.minX + CGFloat(half) * cell, y: box.minY + CGFloat(half) * cell, width: cell, height: cell)
        ctx.setStrokeColor(NSColor.white.cgColor)
        ctx.setLineWidth(1.5)
        ctx.stroke(center.insetBy(dx: -0.75, dy: -0.75))
        ctx.setStrokeColor(NSColor.black.cgColor)
        ctx.setLineWidth(0.75)
        ctx.stroke(center.insetBy(dx: -2, dy: -2))
        ctx.restoreGState()
        NSColor.white.withAlphaComponent(0.9).setStroke()
        let border = NSBezierPath(roundedRect: box, xRadius: 10, yRadius: 10)
        border.lineWidth = 1.5
        border.stroke()

        let c = px.rgb(cx, cy)
        let label = "\(Prefs.shared.colorFormat.string(c))   \(Int(m.x)), \(Int(bounds.height - m.y))"
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedSystemFont(ofSize: 11, weight: .medium), .foregroundColor: NSColor.white]
        let s = NSAttributedString(string: label, attributes: attrs)
        let lr = CGRect(x: box.minX, y: box.minY - 24, width: box.width, height: 20)
        NSColor.black.withAlphaComponent(0.8).setFill()
        NSBezierPath(roundedRect: lr, xRadius: 6, yRadius: 6).fill()
        let sw = CGRect(x: lr.minX + 6, y: lr.minY + 5, width: 10, height: 10)
        NSColor(srgbRed: CGFloat(c.r) / 255, green: CGFloat(c.g) / 255, blue: CGFloat(c.b) / 255, alpha: 1).setFill()
        NSBezierPath(roundedRect: sw, xRadius: 2, yRadius: 2).fill()
        s.draw(at: CGPoint(x: sw.maxX + 6, y: lr.minY + 3))
    }

    private func drawHint() {
        let text: String
        switch session.mode {
        case .region:
            text = session.windowMode
                ? L("Click a window  ·  Space: area  ·  Esc: cancel", "Fenster klicken  ·  Leertaste: Bereich  ·  Esc: abbrechen")
                : L("Drag an area  ·  Click a window  ·  ↩ full screen  ·  C copy color  ·  Esc",
                    "Bereich ziehen  ·  Fenster klicken  ·  ↩ ganzer Bildschirm  ·  C Farbe kopieren  ·  Esc")
        case .windowOnly: text = L("Click a window  ·  Esc: cancel", "Fenster klicken  ·  Esc: abbrechen")
        case .color: text = L("Click to copy the color  ·  Esc", "Klicken kopiert die Farbe  ·  Esc")
        case .ruler: text = L("Hover to measure, drag for a box, click to copy  ·  Esc", "Zeigen misst, Ziehen misst einen Kasten  ·  Esc")
        }
        drawPill(text, at: CGPoint(x: bounds.midX, y: 24), center: true)
    }
}

extension NSShadow {
    static let loupe: NSShadow = {
        let s = NSShadow()
        s.shadowColor = NSColor.black.withAlphaComponent(0.45)
        s.shadowBlurRadius = 12
        s.shadowOffset = NSSize(width: 0, height: -3)
        return s
    }()
}

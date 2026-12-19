import AppKit
import CoreImage
import CropwellCore

/// The editable screenshot: base image, marks on top, optional backdrop. Coordinates are image points, y down.
final class CanvasView: NSView, NSTextFieldDelegate {
    struct Snapshot {
        var base: CGImage
        var annotations: [Annotation]
        var backdrop: Backdrop
    }

    private(set) var base: CGImage
    let scale: CGFloat
    private(set) var annotations: [Annotation] = []
    var backdrop = Backdrop() { didSet { if backdrop != oldValue { resize(); changed() } } }

    var tool: Tool = .arrow { didSet { if tool != .crop { cropRect = nil }; if tool != .select { selected = nil }; commitText(); needsDisplay = true } }
    var color: NSColor = .systemRed
    var strokeWidth: CGFloat = 4

    var selected: Int? { didSet { needsDisplay = true; onSelection?() } }
    var onChange: (() -> Void)?
    var onSelection: (() -> Void)?
    var onToolKey: ((Tool) -> Void)?

    private var current: Annotation?
    private var cropStart: CGPoint?
    private(set) var cropRect: CGRect? { didSet { needsDisplay = true; onChange?() } }
    private var dragOrigin: CGPoint?
    private var pushedForDrag = false
    private var undoStack: [Snapshot] = []
    private var redoStack: [Snapshot] = []
    private var blurred: CGImage?
    private var pixelated: CGImage?
    private var pixels: PixelBuffer?
    private var textField: NSTextField?
    private var editingIndex: Int?

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }
    var imageSize: CGSize { CGSize(width: CGFloat(base.width) / scale, height: CGFloat(base.height) / scale) }

    init(capture: Capture) {
        base = capture.image
        scale = capture.scale
        super.init(frame: .zero)
        resize()
    }

    required init?(coder: NSCoder) { fatalError() }

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    /// Where the screenshot sits inside the canvas (centred inside the backdrop).
    var imageOrigin: CGPoint {
        let c = backdrop.canvasSize(for: imageSize)
        let i = AddOns.frameInsets(for: backdrop)
        let fw = imageSize.width + i.left + i.right, fh = imageSize.height + i.top + i.bottom
        return CGPoint(x: ((c.width - fw) / 2).rounded() + i.left, y: ((c.height - fh) / 2).rounded() + i.top)
    }

    private func resize() {
        setFrameSize(backdrop.canvasSize(for: imageSize))
        needsDisplay = true
    }

    /// Adds a mark from code (redaction, add-ons) with undo.
    func addAnnotation(_ a: Annotation) {
        pushUndo()
        annotations.append(a)
        changed()
    }

    private func changed() {
        needsDisplay = true
        onChange?()
    }

    // MARK: Undo

    private func snapshot() -> Snapshot { Snapshot(base: base, annotations: annotations, backdrop: backdrop) }

    private func pushUndo() {
        undoStack.append(snapshot())
        if undoStack.count > 200 { undoStack.removeFirst() }
        redoStack.removeAll()
    }

    private func restore(_ s: Snapshot) {
        if s.base !== base { setBase(s.base) }
        annotations = s.annotations
        backdrop = s.backdrop
        selected = nil
        resize()
        changed()
    }

    func undo() {
        commitText()
        guard let s = undoStack.popLast() else { return }
        redoStack.append(snapshot())
        restore(s)
    }

    func redo() {
        guard let s = redoStack.popLast() else { return }
        undoStack.append(snapshot())
        restore(s)
    }

    private func setBase(_ img: CGImage) {
        base = img
        blurred = nil
        pixelated = nil
        pixels = nil
    }

    // MARK: Editing API

    func deleteSelected() {
        guard let i = selected, i < annotations.count else { return }
        pushUndo()
        annotations.remove(at: i)
        selected = nil
        changed()
    }

    func applyStyleToSelection() {
        guard let i = selected, i < annotations.count else { return }
        pushUndo()
        annotations[i].color = color
        annotations[i].width = strokeWidth
        changed()
    }

    /// Used by the self-test to place marks without a mouse.
    func addForTest(_ a: Annotation) {
        annotations.append(a)
        changed()
    }

    func clearAll() {
        guard !annotations.isEmpty else { return }
        pushUndo()
        annotations.removeAll()
        selected = nil
        changed()
    }

    func applyCrop() {
        guard let r = cropRect?.integral, r.width >= 2, r.height >= 2 else { return }
        let px = CGRect(x: r.minX * scale, y: r.minY * scale, width: r.width * scale, height: r.height * scale).integral
        guard let img = base.cropping(to: px) else { return }
        pushUndo()
        setBase(img)
        let d = CGPoint(x: -r.minX, y: -r.minY)
        for i in annotations.indices { annotations[i].offset(by: d) }
        cropRect = nil
        resize()
        changed()
    }

    // MARK: Rendering

    func render() -> Capture {
        commitText()
        let sel = selected, crop = cropRect
        selected = nil
        cropRect = nil
        defer { selected = sel; cropRect = crop }
        let w = Int((bounds.width * scale).rounded()), h = Int((bounds.height * scale).rounded())
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return Capture(image: base, scale: scale) }
        ctx.translateBy(x: 0, y: CGFloat(h))
        ctx.scaleBy(x: scale, y: -scale)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)
        drawContent(export: true)
        NSGraphicsContext.restoreGraphicsState()
        return Capture(image: ctx.makeImage() ?? base, scale: scale)
    }

    override func draw(_ dirtyRect: NSRect) { drawContent(export: false) }

    private func drawImage(_ img: CGImage, in r: CGRect, _ ctx: CGContext) {
        ctx.saveGState()
        ctx.translateBy(x: 0, y: r.maxY)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(img, in: CGRect(x: r.minX, y: 0, width: r.width, height: r.height))
        ctx.restoreGState()
    }

    private func drawContent(export: Bool) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let o = imageOrigin
        let imgRect = CGRect(origin: o, size: imageSize)
        let radius = backdrop.enabled ? backdrop.cornerRadius : 0

        let insets = AddOns.frameInsets(for: backdrop)
        let framed = CGRect(x: imgRect.minX - insets.left, y: imgRect.minY - insets.top,
                            width: imgRect.width + insets.left + insets.right, height: imgRect.height + insets.top + insets.bottom)
        let hasFrame = framed != imgRect
        if backdrop.enabled {
            let cs = Backdrop.presets[backdrop.preset % Backdrop.presets.count]
            NSGradient(colors: cs)?.draw(in: bounds, angle: 45)
            if backdrop.shadow {
                ctx.saveGState()
                ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 30, color: NSColor.black.withAlphaComponent(0.4).cgColor)
                NSColor.black.setFill()
                NSBezierPath(roundedRect: framed, xRadius: radius, yRadius: radius).fill()
                ctx.restoreGState()
            }
        }

        ctx.saveGState()
        if hasFrame {
            NSBezierPath(roundedRect: framed, xRadius: radius, yRadius: radius).addClip()
            for a in AddOns.all { a.drawFrame(for: backdrop, framed: framed, image: imgRect, in: ctx) }
            ctx.clip(to: imgRect)
        } else if radius > 0 { NSBezierPath(roundedRect: imgRect, xRadius: radius, yRadius: radius).addClip() } else { ctx.clip(to: imgRect) }
        ctx.interpolationQuality = export ? .high : (scale >= 2 ? .high : .medium)
        drawImage(base, in: imgRect, ctx)
        ctx.translateBy(x: o.x, y: o.y)

        var all = annotations.enumerated().map { ($0.offset, $0.element) }
        if let c = current { all.append((-1, c)) }
        let imageBounds = CGRect(origin: .zero, size: imageSize)

        // 1. Things that change the picture itself.
        for (_, a) in all where [.blur, .pixelate, .eraser].contains(a.tool) {
            switch a.tool {
            case .blur, .pixelate:
                guard let img = a.tool == .blur ? blurredImage() : pixelatedImage() else { continue }
                ctx.saveGState()
                ctx.clip(to: a.rect)
                drawImage(img, in: imageBounds, ctx)
                ctx.restoreGState()
            default:
                a.draw(selected: false)
            }
        }
        // 2. Spotlight dims everything outside its boxes.
        let spots = all.filter { $0.1.tool == .spotlight }.map { $0.1.rect }
        if !spots.isEmpty {
            let p = NSBezierPath(rect: imageBounds)
            spots.forEach { p.append(NSBezierPath(roundedRect: $0, xRadius: 6, yRadius: 6)) }
            p.windingRule = .evenOdd
            NSColor.black.withAlphaComponent(0.55).setFill()
            p.fill()
        }
        // 3. Marks.
        for (i, a) in all where ![.blur, .pixelate, .eraser, .spotlight].contains(a.tool) {
            if i == editingIndex { continue }
            if a.tool == .magnify { drawMagnifier(a, imageBounds: imageBounds, ctx: ctx, selected: !export && i == selected); continue }
            a.draw(selected: !export && i == selected)
        }
        if !export, let i = selected, i < annotations.count, [.blur, .pixelate, .eraser, .spotlight].contains(annotations[i].tool) {
            NSColor.controlAccentColor.setStroke()
            let b = NSBezierPath(rect: annotations[i].rect.insetBy(dx: -3, dy: -3))
            b.setLineDash([4, 3], count: 2, phase: 0)
            b.stroke()
        }
        // 4. Crop preview.
        if !export, let c = cropRect {
            let p = NSBezierPath(rect: imageBounds)
            p.append(NSBezierPath(rect: c))
            p.windingRule = .evenOdd
            NSColor.black.withAlphaComponent(0.55).setFill()
            p.fill()
            NSColor.white.setStroke()
            let b = NSBezierPath(rect: c)
            b.lineWidth = 1.5 / max(enclosingScrollView?.magnification ?? 1, 0.1)
            b.stroke()
            let label = "\(Int(c.width * scale)) × \(Int(c.height * scale))  —  ↩ " + L("crop", "zuschneiden")
            let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 12, weight: .semibold), .foregroundColor: NSColor.white,
                                                        .backgroundColor: NSColor.black.withAlphaComponent(0.6)]
            (label as NSString).draw(at: CGPoint(x: c.minX + 4, y: c.minY + 4), withAttributes: attrs)
        }
        ctx.restoreGState()
        if backdrop.enabled { for a in AddOns.all { a.drawOverlay(for: backdrop, canvas: bounds, image: imgRect, in: ctx) } }
    }

    /// A round callout showing the area under it at 2× (or more with thicker width).
    private func drawMagnifier(_ a: Annotation, imageBounds: CGRect, ctx: CGContext, selected: Bool) {
        let r = a.rect
        guard r.width > 2, r.height > 2 else { return }
        let zoom = 1.6 + a.width * 0.15
        let c = CGPoint(x: r.midX, y: r.midY)
        let zoomed = CGRect(x: c.x - (c.x - imageBounds.minX) * zoom, y: c.y - (c.y - imageBounds.minY) * zoom,
                            width: imageBounds.width * zoom, height: imageBounds.height * zoom)
        let circle = NSBezierPath(ovalIn: r)
        ctx.saveGState()
        NSShadow.loupe.set()
        NSColor.white.setFill()
        circle.fill()
        ctx.restoreGState()
        ctx.saveGState()
        circle.addClip()
        ctx.interpolationQuality = .high
        drawImage(base, in: zoomed, ctx)
        ctx.restoreGState()
        a.color.setStroke()
        circle.lineWidth = max(2, a.width)
        circle.stroke()
        if selected {
            NSColor.controlAccentColor.setStroke()
            let b = NSBezierPath(rect: r.insetBy(dx: -4, dy: -4))
            b.setLineDash([4, 3], count: 2, phase: 0)
            b.stroke()
        }
    }

    // MARK: Redaction

    /// Finds e-mail addresses, phone numbers, IBANs, card numbers, IP addresses and long tokens with OCR,
    /// and pixelates each one. Returns how many were covered.
    func redactSensitive(completion: @escaping (Int) -> Void) {
        let img = base
        let size = imageSize
        Redactor.find(in: img) { found in
          AddOns.extraRedactions(in: img) { [weak self] extra in
            let boxes = found + extra
            guard let self, !boxes.isEmpty else { completion(0); return }
            self.pushUndo()
            for b in boxes {
                // Vision boxes are normalised with a bottom-left origin.
                let r = CGRect(x: b.minX * size.width, y: (1 - b.maxY) * size.height, width: b.width * size.width, height: b.height * size.height)
                    .insetBy(dx: -3, dy: -3)
                self.annotations.append(Annotation(tool: .pixelate, start: r.origin, end: CGPoint(x: r.maxX, y: r.maxY), color: self.color, width: self.strokeWidth))
            }
            self.changed()
            completion(boxes.count)
          }
        }
    }

    private lazy var ciContext = CIContext(options: [.workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!])

    private func blurredImage() -> CGImage? {
        if let blurred { return blurred }
        let ci = CIImage(cgImage: base)
        let out = ci.clampedToExtent().applyingGaussianBlur(sigma: Double(10 * scale)).cropped(to: ci.extent)
        blurred = ciContext.createCGImage(out, from: ci.extent)
        return blurred
    }

    private func pixelatedImage() -> CGImage? {
        if let pixelated { return pixelated }
        let ci = CIImage(cgImage: base)
        guard let f = CIFilter(name: "CIPixellate") else { return nil }
        f.setValue(ci.clampedToExtent(), forKey: kCIInputImageKey)
        f.setValue(Double(12 * scale), forKey: kCIInputScaleKey)
        f.setValue(CIVector(x: 0, y: 0), forKey: kCIInputCenterKey)
        guard let out = f.outputImage?.cropped(to: ci.extent) else { return nil }
        pixelated = ciContext.createCGImage(out, from: ci.extent)
        return pixelated
    }

    // MARK: Mouse

    private func imagePoint(_ e: NSEvent) -> CGPoint {
        let p = convert(e.locationInWindow, from: nil)
        return CGPoint(x: p.x - imageOrigin.x, y: p.y - imageOrigin.y)
    }

    private func hit(_ p: CGPoint) -> Int? {
        for i in annotations.indices.reversed() where annotations[i].bounds.insetBy(dx: -6, dy: -6).contains(p) { return i }
        return nil
    }

    override func mouseDown(with e: NSEvent) {
        window?.makeFirstResponder(self)
        commitText()
        let p = imagePoint(e)
        switch tool {
        case .select:
            selected = hit(p)
            dragOrigin = selected == nil ? nil : p
            pushedForDrag = false
            if e.clickCount == 2, let i = selected, annotations[i].tool == .text { editText(index: i) }
            if let i = selected { color = annotations[i].color; strokeWidth = annotations[i].width; onSelection?() }
        case .text:
            if let i = hit(p), annotations[i].tool == .text { editText(index: i) } else { beginText(at: p) }
        case .counter:
            pushUndo()
            let n = (annotations.filter { $0.tool == .counter }.map(\.number).max() ?? 0) + 1
            annotations.append(Annotation(tool: .counter, start: p, end: p, color: color, width: strokeWidth, number: n))
            changed()
        case .crop:
            cropStart = p
            cropRect = nil
        default:
            current = Annotation(tool: tool, start: p, end: p, points: [p], color: color, width: strokeWidth)
            current?.pixelScale = scale
        }
    }

    override func mouseDragged(with e: NSEvent) {
        var p = imagePoint(e)
        switch tool {
        case .select:
            guard let i = selected, let o = dragOrigin else { return }
            if !pushedForDrag { pushUndo(); pushedForDrag = true }
            annotations[i].offset(by: CGPoint(x: p.x - o.x, y: p.y - o.y))
            dragOrigin = p
            changed()
        case .crop:
            guard let s = cropStart else { return }
            if e.modifierFlags.contains(.shift) { p = constrainSquare(from: s, to: p) }
            cropRect = CGRect(x: min(s.x, p.x), y: min(s.y, p.y), width: abs(p.x - s.x), height: abs(p.y - s.y))
                .intersection(CGRect(origin: .zero, size: imageSize))
        default:
            guard var c = current else { return }
            let shift = e.modifierFlags.contains(.shift)
            switch c.tool {
            case .pen, .highlighter:
                if shift { c.points = [c.start, CGPoint(x: p.x, y: c.tool == .highlighter ? c.start.y : p.y)] } else { c.points.append(p) }
                c.end = p
            case .arrow, .line, .measure:
                c.end = shift ? constrainAngle(from: c.start, to: p) : p
            default:
                c.end = shift ? constrainSquare(from: c.start, to: p) : p
            }
            current = c
            needsDisplay = true
        }
    }

    override func mouseUp(with e: NSEvent) {
        dragOrigin = nil
        guard var c = current else { return }
        current = nil
        let r = c.rect
        let valid: Bool
        switch c.tool {
        case .pen, .highlighter: valid = c.points.count > 1
        case .arrow, .line, .measure: valid = hypot(c.end.x - c.start.x, c.end.y - c.start.y) > 4
        default: valid = r.width > 3 && r.height > 3
        }
        guard valid else { needsDisplay = true; return }
        if c.tool == .eraser {
            if pixels == nil { pixels = PixelBuffer(image: base) }
            if let px = pixels {
                let pr = CGRect(x: r.minX * scale, y: r.minY * scale, width: r.width * scale, height: r.height * scale)
                let rgb = px.averageBorderColor(of: pr)
                c.fill = NSColor(srgbRed: CGFloat(rgb.r) / 255, green: CGFloat(rgb.g) / 255, blue: CGFloat(rgb.b) / 255, alpha: 1)
            }
        }
        pushUndo()
        annotations.append(c)
        changed()
    }

    private func constrainAngle(from a: CGPoint, to b: CGPoint) -> CGPoint {
        let dx = b.x - a.x, dy = b.y - a.y
        let angle = (atan2(dy, dx) / (.pi / 4)).rounded() * (.pi / 4)
        let len = hypot(dx, dy)
        return CGPoint(x: a.x + cos(angle) * len, y: a.y + sin(angle) * len)
    }

    private func constrainSquare(from a: CGPoint, to b: CGPoint) -> CGPoint {
        let s = max(abs(b.x - a.x), abs(b.y - a.y))
        return CGPoint(x: a.x + (b.x >= a.x ? s : -s), y: a.y + (b.y >= a.y ? s : -s))
    }

    // MARK: Keys

    override func keyDown(with e: NSEvent) {
        let mods = e.modifierFlags.intersection([.command, .control, .option])
        switch e.keyCode {
        case 51, 117: deleteSelected()
        case 36, 76: if cropRect != nil { applyCrop() }
        case 53:
            if cropRect != nil { cropRect = nil } else if selected != nil { selected = nil } else { super.keyDown(with: e) }
        case 123, 124, 125, 126:
            guard let i = selected else { return }
            let s: CGFloat = e.modifierFlags.contains(.shift) ? 10 : 1
            pushUndo()
            let d: CGPoint = [123: CGPoint(x: -s, y: 0), 124: CGPoint(x: s, y: 0), 125: CGPoint(x: 0, y: s), 126: CGPoint(x: 0, y: -s)][e.keyCode]!
            annotations[i].offset(by: d)
            changed()
        default:
            if mods.isEmpty, let ch = e.charactersIgnoringModifiers?.lowercased().first,
               let t = Tool.allCases.first(where: { $0.key == ch }) {
                onToolKey?(t)
            } else {
                super.keyDown(with: e)
            }
        }
    }

    // MARK: Text

    private func beginText(at p: CGPoint, index: Int? = nil) {
        let a = index.map { annotations[$0] } ?? Annotation(tool: .text, start: p, end: p, color: color, width: strokeWidth)
        let f = NSTextField(string: a.text)
        f.font = a.font
        f.textColor = a.color
        f.isBordered = false
        f.drawsBackground = true
        f.backgroundColor = NSColor.white.withAlphaComponent(a.color.isLight ? 0.25 : 0.7)
        f.focusRingType = .none
        f.delegate = self
        f.placeholderString = L("Text", "Text")
        f.cell?.wraps = false
        f.cell?.isScrollable = true
        f.frame = CGRect(x: p.x + imageOrigin.x - 2, y: p.y + imageOrigin.y - 1, width: 260, height: a.font.pointSize * 1.35)
        addSubview(f)
        window?.makeFirstResponder(f)
        textField = f
        editingIndex = index
        needsDisplay = true
    }

    private func editText(index: Int) { beginText(at: annotations[index].start, index: index) }

    func controlTextDidChange(_ n: Notification) {
        guard let f = textField else { return }
        let w = max(260, f.attributedStringValue.size().width + 30)
        f.setFrameSize(NSSize(width: w, height: f.frame.height))
    }

    func controlTextDidEndEditing(_ n: Notification) { commitText() }

    func commitText() {
        guard let f = textField else { return }
        textField = nil
        let text = f.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let origin = CGPoint(x: f.frame.minX - imageOrigin.x + 2, y: f.frame.minY - imageOrigin.y + 1)
        f.removeFromSuperview()
        let idx = editingIndex
        editingIndex = nil
        if let i = idx {
            pushUndo()
            if text.isEmpty { annotations.remove(at: i) } else { annotations[i].text = text }
        } else if !text.isEmpty {
            pushUndo()
            annotations.append(Annotation(tool: .text, start: origin, end: origin, color: color, width: strokeWidth, text: text))
        }
        window?.makeFirstResponder(self)
        changed()
    }
}

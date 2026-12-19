import AppKit

enum Tool: String, CaseIterable {
    case select, arrow, line, measure, rect, filledRect, oval, pen, highlighter, text, counter, blur, pixelate, spotlight, magnify, eraser, crop

    var symbol: String {
        switch self {
        case .select: return "cursorarrow"
        case .arrow: return "arrow.up.right"
        case .line: return "line.diagonal"
        case .measure: return "ruler"
        case .rect: return "rectangle"
        case .filledRect: return "rectangle.fill"
        case .oval: return "circle"
        case .pen: return "scribble"
        case .highlighter: return "highlighter"
        case .text: return "textformat"
        case .counter: return "1.circle"
        case .blur: return "drop.halffull"
        case .pixelate: return "square.grid.3x3"
        case .spotlight: return "flashlight.on.fill"
        case .magnify: return "plus.magnifyingglass"
        case .eraser: return "eraser"
        case .crop: return "crop"
        }
    }

    var title: String {
        switch self {
        case .select: return L("Select & move (V)", "Auswählen & verschieben (V)")
        case .arrow: return L("Arrow (A)", "Pfeil (A)")
        case .line: return L("Line (L)", "Linie (L)")
        case .measure: return L("Measure distance in pixels (D)", "Abstand in Pixeln messen (D)")
        case .rect: return L("Rectangle (R)", "Rechteck (R)")
        case .filledRect: return L("Filled box (F)", "Gefülltes Rechteck (F)")
        case .oval: return L("Ellipse (O)", "Ellipse (O)")
        case .pen: return L("Pen (P)", "Stift (P)")
        case .highlighter: return L("Highlighter (H)", "Textmarker (H)")
        case .text: return L("Text (T)", "Text (T)")
        case .counter: return L("Step counter (N)", "Schrittzähler (N)")
        case .blur: return L("Blur (B)", "Weichzeichnen (B)")
        case .pixelate: return L("Pixelate (X)", "Verpixeln (X)")
        case .spotlight: return L("Spotlight (S)", "Spotlight (S)")
        case .magnify: return L("Magnifier callout (M)", "Lupe (M)")
        case .eraser: return L("Erase with surrounding color (E)", "Mit Umgebungsfarbe löschen (E)")
        case .crop: return L("Crop (K)", "Zuschneiden (K)")
        }
    }

    var key: Character {
        switch self {
        case .select: return "v"
        case .arrow: return "a"
        case .line: return "l"
        case .measure: return "d"
        case .rect: return "r"
        case .filledRect: return "f"
        case .oval: return "o"
        case .pen: return "p"
        case .highlighter: return "h"
        case .text: return "t"
        case .counter: return "n"
        case .blur: return "b"
        case .pixelate: return "x"
        case .spotlight: return "s"
        case .magnify: return "m"
        case .eraser: return "e"
        case .crop: return "k"
        }
    }
}

/// One mark on the image, in image points (top-left origin).
struct Annotation {
    var tool: Tool
    var start: CGPoint
    var end: CGPoint
    var points: [CGPoint] = []
    var color: NSColor
    var width: CGFloat
    var text: String = ""
    var number: Int = 0
    var fill: NSColor?  // eraser fill
    /// Pixels per point of the image, for the measure label.
    var pixelScale: CGFloat = 1

    var rect: CGRect {
        CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y))
    }

    var font: NSFont { .systemFont(ofSize: 10 + width * 4, weight: .bold) }

    var counterRadius: CGFloat { 11 + width * 1.5 }

    var textAttributes: [NSAttributedString.Key: Any] {
        let shadow = NSShadow()
        shadow.shadowColor = (color.isLight ? NSColor.black : NSColor.white).withAlphaComponent(0.6)
        shadow.shadowBlurRadius = 2
        shadow.shadowOffset = .zero
        return [.font: font, .foregroundColor: color, .shadow: shadow]
    }

    var bounds: CGRect {
        switch tool {
        case .pen, .highlighter:
            guard let f = points.first else { return .zero }
            var r = CGRect(origin: f, size: .zero)
            for p in points { r = r.union(CGRect(origin: p, size: .zero)) }
            return r.insetBy(dx: -width * 3, dy: -width * 3)
        case .text:
            let s = (text as NSString).size(withAttributes: textAttributes)
            return CGRect(origin: start, size: s)
        case .counter:
            let r = counterRadius
            return CGRect(x: start.x - r, y: start.y - r, width: r * 2, height: r * 2)
        case .arrow, .line, .measure:
            return rect.insetBy(dx: -max(14, width * 3), dy: -max(14, width * 3))
        default:
            return rect
        }
    }

    mutating func offset(by d: CGPoint) {
        start.x += d.x; start.y += d.y
        end.x += d.x; end.y += d.y
        points = points.map { CGPoint(x: $0.x + d.x, y: $0.y + d.y) }
    }

    /// Draws into a flipped context (y down). Blur, pixelate and spotlight are drawn by the canvas.
    func draw(selected: Bool) {
        color.setStroke()
        color.setFill()
        switch tool {
        case .rect:
            let p = NSBezierPath(roundedRect: rect, xRadius: 3, yRadius: 3)
            p.lineWidth = width
            p.lineJoinStyle = .round
            p.stroke()
        case .filledRect:
            NSBezierPath(roundedRect: rect, xRadius: 3, yRadius: 3).fill()
        case .oval:
            let p = NSBezierPath(ovalIn: rect)
            p.lineWidth = width
            p.stroke()
        case .line:
            let p = NSBezierPath()
            p.move(to: start)
            p.line(to: end)
            p.lineWidth = width
            p.lineCapStyle = .round
            p.stroke()
        case .arrow:
            Annotation.arrowPath(from: start, to: end, width: width).fill()
        case .pen:
            let p = smoothPath()
            p.lineWidth = width
            p.lineCapStyle = .round
            p.lineJoinStyle = .round
            p.stroke()
        case .highlighter:
            let ctx = NSGraphicsContext.current!.cgContext
            ctx.saveGState()
            ctx.setBlendMode(.multiply)
            color.withAlphaComponent(0.45).setStroke()
            let p = smoothPath()
            p.lineWidth = width * 6
            p.lineCapStyle = .square
            p.lineJoinStyle = .round
            p.stroke()
            ctx.restoreGState()
        case .text:
            (text as NSString).draw(at: start, withAttributes: textAttributes)
        case .counter:
            let r = counterRadius
            let c = CGRect(x: start.x - r, y: start.y - r, width: r * 2, height: r * 2)
            NSShadow.soft.set()
            NSBezierPath(ovalIn: c).fill()
            NSShadow().set()
            NSColor.white.setStroke()
            let ring = NSBezierPath(ovalIn: c.insetBy(dx: 1, dy: 1))
            ring.lineWidth = 2
            ring.stroke()
            let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: r * 1.1, weight: .heavy),
                                                        .foregroundColor: color.isLight ? NSColor.black : NSColor.white]
            let s = "\(number)" as NSString
            let sz = s.size(withAttributes: attrs)
            s.draw(at: CGPoint(x: start.x - sz.width / 2, y: start.y - sz.height / 2), withAttributes: attrs)
        case .eraser:
            (fill ?? .white).setFill()
            NSBezierPath(rect: rect).fill()
        case .measure:
            drawMeasure(scale: pixelScale)
        case .blur, .pixelate, .spotlight, .select, .crop, .magnify:
            break
        }
        if selected {
            NSColor.controlAccentColor.setStroke()
            let b = NSBezierPath(rect: bounds.insetBy(dx: -4, dy: -4))
            b.lineWidth = 1
            b.setLineDash([4, 3], count: 2, phase: 0)
            b.stroke()
        }
    }

    private func drawMeasure(scale: CGFloat) {
        let dx = end.x - start.x, dy = end.y - start.y
        let len = hypot(dx, dy)
        guard len > 0.5 else { return }
        let nx = -dy / len * 7, ny = dx / len * 7
        let p = NSBezierPath()
        p.move(to: start); p.line(to: end)
        for q in [start, end] {
            p.move(to: CGPoint(x: q.x - nx, y: q.y - ny))
            p.line(to: CGPoint(x: q.x + nx, y: q.y + ny))
        }
        p.lineWidth = max(1.5, width / 2)
        p.lineCapStyle = .round
        p.stroke()
        let px = Int((len * scale).rounded())
        let label = "\(px) px" as NSString
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedDigitSystemFont(ofSize: 11 + width, weight: .semibold),
                                                    .foregroundColor: color.isLight ? NSColor.black : NSColor.white]
        let sz = label.size(withAttributes: attrs)
        let mid = CGPoint(x: (start.x + end.x) / 2, y: (start.y + end.y) / 2)
        let box = CGRect(x: mid.x - sz.width / 2 - 6, y: mid.y - sz.height / 2 - 3, width: sz.width + 12, height: sz.height + 6)
        NSBezierPath(roundedRect: box, xRadius: box.height / 2, yRadius: box.height / 2).fill()
        label.draw(at: CGPoint(x: box.minX + 6, y: box.minY + 3), withAttributes: attrs)
    }

    private func smoothPath() -> NSBezierPath {
        let p = NSBezierPath()
        guard let first = points.first else { return p }
        p.move(to: first)
        if points.count < 3 {
            points.dropFirst().forEach { p.line(to: $0) }
            return p
        }
        for i in 1..<points.count - 1 {
            let mid = CGPoint(x: (points[i].x + points[i + 1].x) / 2, y: (points[i].y + points[i + 1].y) / 2)
            p.curve(to: mid, controlPoint1: points[i], controlPoint2: points[i])
        }
        p.line(to: points[points.count - 1])
        return p
    }

    /// A tapered arrow: thin tail, solid head.
    static func arrowPath(from a: CGPoint, to b: CGPoint, width w: CGFloat) -> NSBezierPath {
        let dx = b.x - a.x, dy = b.y - a.y
        let len = max(hypot(dx, dy), 0.01)
        let ux = dx / len, uy = dy / len
        let nx = -uy, ny = ux
        let head = min(max(w * 4.5, 14), len * 0.6)
        let headW = head * 0.62
        let shaftW = max(w, 1.5)
        let base = CGPoint(x: b.x - ux * head, y: b.y - uy * head)
        let p = NSBezierPath()
        p.move(to: CGPoint(x: a.x + nx * shaftW * 0.15, y: a.y + ny * shaftW * 0.15))
        p.line(to: CGPoint(x: base.x + nx * shaftW / 2, y: base.y + ny * shaftW / 2))
        p.line(to: CGPoint(x: base.x + nx * headW, y: base.y + ny * headW))
        p.line(to: b)
        p.line(to: CGPoint(x: base.x - nx * headW, y: base.y - ny * headW))
        p.line(to: CGPoint(x: base.x - nx * shaftW / 2, y: base.y - ny * shaftW / 2))
        p.line(to: CGPoint(x: a.x - nx * shaftW * 0.15, y: a.y - ny * shaftW * 0.15))
        p.close()
        p.lineJoinStyle = .round
        return p
    }
}

extension NSColor {
    var isLight: Bool {
        guard let c = usingColorSpace(.sRGB) else { return false }
        return 0.2126 * c.redComponent + 0.7152 * c.greenComponent + 0.0722 * c.blueComponent > 0.6
    }
}

extension NSShadow {
    static let soft: NSShadow = {
        let s = NSShadow()
        s.shadowColor = NSColor.black.withAlphaComponent(0.35)
        s.shadowBlurRadius = 3
        s.shadowOffset = NSSize(width: 0, height: -1)
        return s
    }()
}

/// Background ("backdrop") around the screenshot for sharing.
struct Backdrop: Equatable {
    var enabled = false
    var padding: CGFloat = 48
    var cornerRadius: CGFloat = 10
    var shadow = true
    var preset = 0
    var aspect: BackdropAspect = .auto
    /// Settings owned by add-ons (frames, watermark). Ignored by the open-source build.
    var extras: [String: String] = [:]

    static let presets: [[NSColor]] = [
        [NSColor(srgbRed: 0.42, green: 0.36, blue: 0.95, alpha: 1), NSColor(srgbRed: 0.93, green: 0.36, blue: 0.62, alpha: 1)],
        [NSColor(srgbRed: 0.10, green: 0.62, blue: 0.92, alpha: 1), NSColor(srgbRed: 0.33, green: 0.88, blue: 0.68, alpha: 1)],
        [NSColor(srgbRed: 0.98, green: 0.63, blue: 0.25, alpha: 1), NSColor(srgbRed: 0.95, green: 0.32, blue: 0.33, alpha: 1)],
        [NSColor(srgbRed: 0.13, green: 0.14, blue: 0.18, alpha: 1), NSColor(srgbRed: 0.30, green: 0.32, blue: 0.40, alpha: 1)],
        [NSColor(srgbRed: 0.93, green: 0.94, blue: 0.96, alpha: 1), NSColor(srgbRed: 0.80, green: 0.83, blue: 0.88, alpha: 1)],
        [NSColor(srgbRed: 0.05, green: 0.25, blue: 0.20, alpha: 1), NSColor(srgbRed: 0.55, green: 0.80, blue: 0.35, alpha: 1)],
    ]

    var pad: CGFloat { enabled ? padding : 0 }

    /// Canvas size for an image, honouring padding and the chosen aspect ratio.
    func canvasSize(for img: CGSize) -> CGSize {
        let i = AddOns.frameInsets(for: self)
        var s = CGSize(width: img.width + pad * 2 + i.left + i.right, height: img.height + pad * 2 + i.top + i.bottom)
        guard enabled, let r = aspect.ratio else { return s }
        if s.width / s.height < r { s.width = s.height * r } else { s.height = s.width / r }
        return s
    }
}

enum BackdropAspect: String, CaseIterable, Equatable {
    case auto, wide, classic, square, portrait, social
    var ratio: CGFloat? {
        switch self {
        case .auto: return nil
        case .wide: return 16.0 / 9
        case .classic: return 4.0 / 3
        case .square: return 1
        case .portrait: return 4.0 / 5
        case .social: return 1.91
        }
    }
    var title: String {
        switch self {
        case .auto: return L("Auto", "Auto")
        case .wide: return "16:9"
        case .classic: return "4:3"
        case .square: return "1:1"
        case .portrait: return "4:5"
        case .social: return "1.91:1"
        }
    }
}

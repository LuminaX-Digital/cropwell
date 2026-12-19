import CoreGraphics
import Foundation

/// An 8-bit RGBA (premultiplied last, sRGB) copy of an image, rows top to bottom.
public struct PixelBuffer {
    public let width: Int
    public let height: Int
    public var data: [UInt8]

    public var bytesPerRow: Int { width * 4 }

    public init(width: Int, height: Int, data: [UInt8]) {
        precondition(data.count == width * height * 4)
        self.width = width
        self.height = height
        self.data = data
    }

    public init(width: Int, height: Int, fill: (UInt8, UInt8, UInt8)) {
        self.width = width
        self.height = height
        var d = [UInt8](repeating: 255, count: width * height * 4)
        var i = 0
        while i < d.count { d[i] = fill.0; d[i + 1] = fill.1; d[i + 2] = fill.2; i += 4 }
        data = d
    }

    /// Renders any CGImage into sRGB RGBA8.
    public init?(image: CGImage) {
        let w = image.width, h = image.height
        guard w > 0, h > 0, let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        var d = [UInt8](repeating: 0, count: w * h * 4)
        let ok = d.withUnsafeMutableBytes { raw -> Bool in
            guard let ctx = CGContext(data: raw.baseAddress, width: w, height: h, bitsPerComponent: 8,
                                      bytesPerRow: w * 4, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.interpolationQuality = .none
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        guard ok else { return nil }
        width = w
        height = h
        data = d
    }

    public func rgb(_ x: Int, _ y: Int) -> RGB {
        let cx = min(max(x, 0), width - 1), cy = min(max(y, 0), height - 1)
        let i = (cy * width + cx) * 4
        return RGB(r: data[i], g: data[i + 1], b: data[i + 2])
    }

    public func makeImage() -> CGImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let provider = CGDataProvider(data: Data(data) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                       space: space, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }

    /// Average colour of the one-pixel ring around `rect` (pixel coordinates, top-left origin).
    public func averageBorderColor(of rect: CGRect) -> RGB {
        let x0 = max(0, Int(rect.minX) - 1), x1 = min(width - 1, Int(rect.maxX))
        let y0 = max(0, Int(rect.minY) - 1), y1 = min(height - 1, Int(rect.maxY))
        guard x1 > x0, y1 > y0 else { return rgb(x0, y0) }
        var r = 0, g = 0, b = 0, n = 0
        func add(_ x: Int, _ y: Int) { let c = rgb(x, y); r += Int(c.r); g += Int(c.g); b += Int(c.b); n += 1 }
        for x in x0...x1 { add(x, y0); add(x, y1) }
        for y in y0...y1 { add(x0, y); add(x1, y) }
        return RGB(r: UInt8(r / n), g: UInt8(g / n), b: UInt8(b / n))
    }
}

public struct RGB: Equatable {
    public var r: UInt8, g: UInt8, b: UInt8
    public init(r: UInt8, g: UInt8, b: UInt8) { self.r = r; self.g = g; self.b = b }

    public var hex: String { String(format: "#%02X%02X%02X", r, g, b) }
    public var rgbString: String { "rgb(\(r), \(g), \(b))" }
    public var hsl: String {
        let rf = Double(r) / 255, gf = Double(g) / 255, bf = Double(b) / 255
        let mx = max(rf, gf, bf), mn = min(rf, gf, bf)
        let l = (mx + mn) / 2
        var h = 0.0, s = 0.0
        if mx != mn {
            let d = mx - mn
            s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn)
            if mx == rf { h = (gf - bf) / d + (gf < bf ? 6 : 0) } else if mx == gf { h = (bf - rf) / d + 2 } else { h = (rf - gf) / d + 4 }
            h /= 6
        }
        return "hsl(\(Int((h * 360).rounded())), \(Int((s * 100).rounded()))%, \(Int((l * 100).rounded()))%)"
    }

    public func distance(to o: RGB) -> Int {
        abs(Int(r) - Int(o.r)) + abs(Int(g) - Int(o.g)) + abs(Int(b) - Int(o.b))
    }

    /// Relative luminance 0…1, used to pick readable label colours.
    public var luminance: Double { (0.2126 * Double(r) + 0.7152 * Double(g) + 0.0722 * Double(b)) / 255 }
}

public enum ColorFormat: String, CaseIterable, Codable {
    case hex, rgb, hsl
    public func string(_ c: RGB) -> String {
        switch self {
        case .hex: return c.hex
        case .rgb: return c.rgbString
        case .hsl: return c.hsl
        }
    }
}

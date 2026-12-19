import Foundation

/// Edge-aware ruler: from a pixel, walks in each direction until the colour changes.
public struct RulerSpan: Equatable {
    /// Inclusive pixel bounds of the uniform area around the start pixel.
    public var left: Int, right: Int, top: Int, bottom: Int
    public var width: Int { right - left + 1 }
    public var height: Int { bottom - top + 1 }
}

public enum Ruler {
    public static func span(in buf: PixelBuffer, x: Int, y: Int, tolerance: Int = 24) -> RulerSpan {
        let x = min(max(x, 0), buf.width - 1), y = min(max(y, 0), buf.height - 1)
        let start = buf.rgb(x, y)
        var l = x, r = x, t = y, b = y
        while l > 0, buf.rgb(l - 1, y).distance(to: start) <= tolerance { l -= 1 }
        while r < buf.width - 1, buf.rgb(r + 1, y).distance(to: start) <= tolerance { r += 1 }
        while t > 0, buf.rgb(x, t - 1).distance(to: start) <= tolerance { t -= 1 }
        while b < buf.height - 1, buf.rgb(x, b + 1).distance(to: start) <= tolerance { b += 1 }
        return RulerSpan(left: l, right: r, top: t, bottom: b)
    }
}

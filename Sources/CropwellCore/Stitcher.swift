import Foundation

/// Joins frames of a scrolling region into one tall image.
///
/// Every frame has the same size. For each new frame the stitcher finds how far the content
/// moved up by voting over identical rows, ignoring rows that stay put at the top or bottom
/// (sticky headers, footers) and rows of one flat colour (they match everywhere).
public final class Stitcher {
    public let width: Int
    public let height: Int
    public let maxHeight: Int

    private var output: [UInt8] = []
    private var last: PixelBuffer?
    private var lastRows: [RowHash] = []
    private var trimmedBottom = 0
    public private(set) var frameCount = 0

    public init(width: Int, height: Int, maxHeight: Int = 40_000) {
        self.width = width
        self.height = height
        self.maxHeight = maxHeight
    }

    public var outputHeight: Int { output.count / (width * 4) + trimmedBottom }
    public var isFull: Bool { outputHeight >= maxHeight }

    /// Adds a frame. Returns the number of new rows (0 when nothing moved or no match was found).
    @discardableResult
    public func add(_ frame: PixelBuffer) -> Int {
        precondition(frame.width == width && frame.height == height)
        let hashes = Self.rowHashes(frame)
        defer { frameCount += 1 }
        guard last != nil else {
            output = frame.data
            last = frame
            lastRows = hashes
            return height
        }
        let hp = lastRows.map { $0.hash }
        let hf = hashes.map { $0.hash }
        var fixedTop = 0
        while fixedTop < height, hp[fixedTop] == hf[fixedTop] { fixedTop += 1 }
        if fixedTop == height { return 0 }
        var fixedBottom = 0
        while fixedBottom < height - fixedTop, hp[height - 1 - fixedBottom] == hf[height - 1 - fixedBottom] { fixedBottom += 1 }
        // Big unchanged bands are sticky bars only when they are short; cap them.
        fixedTop = min(fixedTop, height / 3)
        fixedBottom = min(fixedBottom, height / 3)

        let bandEnd = height - fixedBottom
        var index: [UInt64: [Int]] = [:]
        for j in fixedTop..<bandEnd where !lastRows[j].flat {
            index[hp[j], default: []].append(j)
        }
        var votes: [Int: Int] = [:]
        var considered = 0
        for i in fixedTop..<bandEnd where !hashes[i].flat {
            guard let js = index[hf[i]], js.count <= 4 else { continue }
            considered += 1
            for j in js where j > i { votes[j - i, default: 0] += 1 }
        }
        guard let best = votes.max(by: { $0.value < $1.value || ($0.value == $1.value && $0.key > $1.key) }),
              best.value >= max(3, considered / 5) else { return 0 }
        let shift = best.key

        if fixedBottom > 0, trimmedBottom == 0 {
            output.removeLast(min(output.count, fixedBottom * width * 4))
            trimmedBottom = fixedBottom
        }
        let bottomBand = max(trimmedBottom, 0)
        let newStart = max(fixedTop, height - bottomBand - shift)
        let newEnd = height - bottomBand
        guard newEnd > newStart else { last = frame; lastRows = hashes; return 0 }
        let room = max(0, maxHeight - outputHeight)
        let rows = min(newEnd - newStart, room)
        if rows > 0 {
            output.append(contentsOf: frame.data[(newStart * width * 4)..<((newStart + rows) * width * 4)])
        }
        last = frame
        lastRows = hashes
        return rows
    }

    public func result() -> PixelBuffer? {
        guard let last else { return nil }
        var data = output
        if trimmedBottom > 0 {
            data.append(contentsOf: last.data[((height - trimmedBottom) * width * 4)..<(height * width * 4)])
        }
        return PixelBuffer(width: width, height: data.count / (width * 4), data: data)
    }

    // MARK: - Hashing

    struct RowHash { var hash: UInt64; var flat: Bool }

    static func rowHashes(_ f: PixelBuffer) -> [RowHash] {
        var out = [RowHash]()
        out.reserveCapacity(f.height)
        f.data.withUnsafeBufferPointer { p in
            let bpr = f.width * 4
            for y in 0..<f.height {
                var h: UInt64 = 0xcbf2_9ce4_8422_2325
                let base = y * bpr
                let r0 = p[base], g0 = p[base + 1], b0 = p[base + 2]
                var flat = true
                var x = 0
                while x < bpr {
                    let r = p[base + x], g = p[base + x + 1], b = p[base + x + 2]
                    if flat, r != r0 || g != g0 || b != b0 { flat = false }
                    h = (h ^ UInt64(r)) &* 0x100_0000_01b3
                    h = (h ^ UInt64(g)) &* 0x100_0000_01b3
                    h = (h ^ UInt64(b)) &* 0x100_0000_01b3
                    x += 4
                }
                out.append(RowHash(hash: h, flat: flat))
            }
        }
        return out
    }
}

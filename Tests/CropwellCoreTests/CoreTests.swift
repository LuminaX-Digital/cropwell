import XCTest
@testable import CropwellCore

final class CoreTests: XCTestCase {
    /// A tall synthetic "page" whose rows all differ, viewed through a window.
    private func page(width: Int, height: Int) -> PixelBuffer {
        var d = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let i = (y * width + x) * 4
                d[i] = UInt8((y * 7 + x) % 251)
                d[i + 1] = UInt8((y * 13) % 241)
                d[i + 2] = UInt8((x * 3 + y) % 239)
            }
        }
        return PixelBuffer(width: width, height: height, data: d)
    }

    private func window(_ p: PixelBuffer, top: Int, height: Int, header: Int = 0, footer: Int = 0) -> PixelBuffer {
        var d = [UInt8]()
        for y in 0..<height {
            if y < header {
                d += [UInt8](repeating: UInt8(10 + y), count: p.width * 4)
            } else if y >= height - footer {
                d += [UInt8](repeating: UInt8(200 - y % 50), count: p.width * 4)
            } else {
                let sy = top + y
                d += p.data[(sy * p.width * 4)..<((sy + 1) * p.width * 4)]
            }
        }
        return PixelBuffer(width: p.width, height: height, data: d)
    }

    func testStitchPlainScroll() {
        let p = page(width: 40, height: 400)
        let s = Stitcher(width: 40, height: 100)
        for top in stride(from: 0, through: 300, by: 37) { s.add(window(p, top: top, height: 100)) }
        s.add(window(p, top: 300, height: 100))
        let r = s.result()!
        XCTAssertEqual(r.height, 400)
        XCTAssertEqual(r.data, p.data)
    }

    func testStitchWithStickyHeaderAndFooter() {
        let p = page(width: 30, height: 320)
        let s = Stitcher(width: 30, height: 120)
        for top in [0, 25, 60, 90, 130, 170, 200] { s.add(window(p, top: top, height: 120, header: 10, footer: 8)) }
        let r = s.result()!
        // header (10) + content rows 10..<(200+112) + footer (8)
        XCTAssertEqual(r.height, 10 + (200 + 112 - 10) + 8)
    }

    func testNoMovementAddsNothing() {
        let p = page(width: 20, height: 100)
        let s = Stitcher(width: 20, height: 50)
        s.add(window(p, top: 0, height: 50))
        XCTAssertEqual(s.add(window(p, top: 0, height: 50)), 0)
    }

    func testRulerSpan() {
        var b = PixelBuffer(width: 20, height: 10, fill: (255, 255, 255))
        for y in 2...6 { for x in 3...12 { let i = (y * 20 + x) * 4; b.data[i] = 0; b.data[i + 1] = 0; b.data[i + 2] = 0 } }
        let s = Ruler.span(in: b, x: 5, y: 4)
        XCTAssertEqual(s, RulerSpan(left: 3, right: 12, top: 2, bottom: 6))
        XCTAssertEqual(s.width, 10)
    }

    func testColorFormats() {
        let c = RGB(r: 255, g: 128, b: 0)
        XCTAssertEqual(c.hex, "#FF8000")
        XCTAssertEqual(ColorFormat.rgb.string(c), "rgb(255, 128, 0)")
        XCTAssertEqual(c.hsl, "hsl(30, 100%, 50%)")
    }

    func testPermissionNaming() {
        XCTAssertEqual(PermissionNaming(major: 26, minor: 4, german: false).controlPane, "Accessibility")
        XCTAssertEqual(PermissionNaming(major: 27, minor: 2, german: false).controlPane, "Device Control and Data Access")
        let n = PermissionNaming(major: 27, minor: 3, german: false)
        XCTAssertEqual(n.controlPane, "System & App Protection Override")
        XCTAssertEqual(n.systemWideChoice, "Override System Protections")
        XCTAssertNil(PermissionNaming(major: 27, minor: 2, german: true).systemWideSwitch)
        XCTAssertEqual(PermissionNaming(major: 27, minor: 3, german: true).systemWideSwitch, "Den gesamten Mac und alle Apps steuern")
    }
}

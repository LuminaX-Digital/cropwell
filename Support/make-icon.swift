// Builds Support/AppIcon.icns: violet-to-teal squircle with white crop marks and a pink selection.
// Usage: swift Support/make-icon.swift Support/AppIcon.icns Support/AppIcon-1024.png
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Support/AppIcon.icns")
let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("CropwellIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

func draw(_ px: Int) -> Data {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let inset = s * 100 / 1024
    let rect = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let path = NSBezierPath(roundedRect: rect, xRadius: rect.width * 0.225, yRadius: rect.width * 0.225)
    let sh = NSShadow()
    sh.shadowColor = NSColor.black.withAlphaComponent(0.3)
    sh.shadowBlurRadius = s * 0.02
    sh.shadowOffset = NSSize(width: 0, height: -s * 0.01)
    sh.set()
    NSGradient(colors: [NSColor(srgbRed: 0.33, green: 0.22, blue: 0.86, alpha: 1),
                        NSColor(srgbRed: 0.05, green: 0.62, blue: 0.72, alpha: 1)])!.draw(in: path, angle: -60)
    NSShadow().set()

    // Selection rectangle (pink, dashed feel through a solid translucent fill).
    let sel = rect.insetBy(dx: rect.width * 0.27, dy: rect.width * 0.27)
    NSColor.white.withAlphaComponent(0.16).setFill()
    NSBezierPath(roundedRect: sel, xRadius: s * 0.02, yRadius: s * 0.02).fill()

    // Crop marks: two L shapes.
    let w = rect.width
    let lw = w * 0.075
    NSColor.white.setFill()
    func corner(_ x: CGFloat, _ y: CGFloat, _ dx: CGFloat, _ dy: CGFloat) {
        let long = w * 0.24
        NSBezierPath(roundedRect: NSRect(x: dx > 0 ? x : x - long, y: y - lw / 2, width: long, height: lw), xRadius: lw / 2, yRadius: lw / 2).fill()
        NSBezierPath(roundedRect: NSRect(x: x - lw / 2, y: dy > 0 ? y : y - long, width: lw, height: long), xRadius: lw / 2, yRadius: lw / 2).fill()
    }
    corner(sel.minX, sel.maxY, 1, -1)
    corner(sel.maxX, sel.minY, -1, 1)
    // A small accent dot: the "well".
    NSColor(srgbRed: 1, green: 0.38, blue: 0.62, alpha: 1).setFill()
    let d = w * 0.11
    NSBezierPath(ovalIn: NSRect(x: sel.midX - d / 2, y: sel.midY - d / 2, width: d, height: d)).fill()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for base in [16, 32, 128, 256, 512] {
    try draw(base).write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try draw(base * 2).write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
if CommandLine.arguments.count > 2 { try draw(1024).write(to: URL(fileURLWithPath: CommandLine.arguments[2])) }
let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", iconset.path, "-o", out.path]
try p.run()
p.waitUntilExit()
print("Icon: \(out.path)")

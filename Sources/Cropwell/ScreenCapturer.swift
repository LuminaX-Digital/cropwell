import AppKit
import CropwellCore
import ScreenCaptureKit

/// A frozen picture of one display, taken before the selection overlay appears.
final class DisplayShot {
    let screen: NSScreen
    let display: SCDisplay
    let image: CGImage
    /// Pixels per point.
    let scale: CGFloat
    lazy var pixels: PixelBuffer? = PixelBuffer(image: image)

    init(screen: NSScreen, display: SCDisplay, image: CGImage, scale: CGFloat) {
        self.screen = screen
        self.display = display
        self.image = image
        self.scale = scale
    }

    /// Crops a rect given in the screen's own view coordinates (points, bottom-left origin).
    func crop(viewRect r: CGRect) -> CGImage? {
        let h = screen.frame.height
        let px = CGRect(x: r.minX * scale, y: (h - r.maxY) * scale, width: r.width * scale, height: r.height * scale).integral
        return image.cropping(to: px)
    }
}

struct WindowInfo {
    let id: CGWindowID
    let frame: CGRect  // Cocoa global coordinates
    let title: String
    let owner: String
}

enum CaptureError: LocalizedError {
    case noPermission, noDisplay
    var errorDescription: String? {
        switch self {
        case .noPermission: return L("Cropwell can't see the screen yet.", "Cropwell kann den Bildschirm noch nicht sehen.")
        case .noDisplay: return L("No display found.", "Kein Bildschirm gefunden.")
        }
    }
}

enum ScreenCapturer {
    static func displayID(of screen: NSScreen) -> CGDirectDisplayID {
        (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? CGMainDisplayID()
    }

    /// Cropwell's own windows, plus the desktop icons when the user hides them.
    static func hiddenWindows(in content: SCShareableContent) -> [SCWindow] {
        let me = ProcessInfo.processInfo.processIdentifier
        let hideIcons = Prefs.shared.hideDesktopIcons
        let extra = Set(AddOns.all.flatMap { $0.hiddenWindows(in: content) }.map(\.windowID))
        return content.windows.filter { w in
            if w.owningApplication?.processID == me { return true }
            if hideIcons, w.owningApplication?.bundleIdentifier == "com.apple.finder", w.windowLayer < 0 { return true }
            return extra.contains(w.windowID)
        }
    }

    static func ownApp(in content: SCShareableContent) -> [SCRunningApplication] {
        content.applications.filter { $0.processID == ProcessInfo.processInfo.processIdentifier }
    }

    /// Cropwell plus the apps add-ons leave out of recordings.
    static func hiddenApps(in content: SCShareableContent) -> [SCRunningApplication] {
        let extra = Set(AddOns.all.flatMap { $0.hiddenApps(in: content) }.map(\.processID))
        return content.applications.filter { $0.processID == ProcessInfo.processInfo.processIdentifier || extra.contains($0.processID) }
    }

    /// Captures every display at full resolution, without the cursor and without Cropwell's own windows.
    static func captureAll(cursor: Bool = false) async throws -> [DisplayShot] {
        guard CGPreflightScreenCaptureAccess() else { throw CaptureError.noPermission }
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        let hidden = hiddenWindows(in: content)
        var shots: [DisplayShot] = []
        for screen in NSScreen.screens {
            let id = displayID(of: screen)
            guard let d = content.displays.first(where: { $0.displayID == id }) else { continue }
            let filter = SCContentFilter(display: d, excludingWindows: hidden)
            let scale = CGFloat(filter.pointPixelScale)
            let cfg = SCStreamConfiguration()
            cfg.width = Int(CGFloat(d.width) * scale)
            cfg.height = Int(CGFloat(d.height) * scale)
            cfg.showsCursor = cursor
            cfg.captureResolution = .best
            cfg.colorSpaceName = CGColorSpace.sRGB
            let img = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg)
            shots.append(DisplayShot(screen: screen, display: d, image: img, scale: scale))
        }
        if shots.isEmpty { throw CaptureError.noDisplay }
        return shots
    }

    /// Captures a rect of one display (points, Cocoa global coordinates), excluding Cropwell's windows.
    static func capture(rect: CGRect, on screen: NSScreen) async throws -> (CGImage, CGFloat) {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        let id = displayID(of: screen)
        guard let d = content.displays.first(where: { $0.displayID == id }) else { throw CaptureError.noDisplay }
        let filter = SCContentFilter(display: d, excludingApplications: hiddenApps(in: content), exceptingWindows: [])
        let scale = CGFloat(filter.pointPixelScale)
        let f = screen.frame
        let local = CGRect(x: rect.minX - f.minX, y: f.maxY - rect.maxY, width: rect.width, height: rect.height)
        let cfg = SCStreamConfiguration()
        cfg.sourceRect = local
        cfg.width = Int((rect.width * scale).rounded())
        cfg.height = Int((rect.height * scale).rounded())
        cfg.showsCursor = false
        cfg.captureResolution = .best
        cfg.colorSpaceName = CGColorSpace.sRGB
        let img = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg)
        return (img, scale)
    }

    /// Captures one window on its own, with transparent corners and its shadow.
    static func capture(windowID: CGWindowID, shadow: Bool) async throws -> (CGImage, CGFloat) {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let w = content.windows.first(where: { $0.windowID == windowID }) else { throw CaptureError.noDisplay }
        let filter = SCContentFilter(desktopIndependentWindow: w)
        let scale = CGFloat(filter.pointPixelScale)
        let cfg = SCStreamConfiguration()
        cfg.width = Int(filter.contentRect.width * scale)
        cfg.height = Int(filter.contentRect.height * scale)
        cfg.showsCursor = false
        cfg.ignoreShadowsSingleWindow = !shadow
        cfg.shouldBeOpaque = false
        cfg.captureResolution = .best
        cfg.colorSpaceName = CGColorSpace.sRGB
        let img = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg)
        return (img, scale)
    }

    /// Normal windows on screen, front to back, in Cocoa global coordinates.
    static func visibleWindows() -> [WindowInfo] {
        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
            as? [[String: Any]] else { return [] }
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        let me = ProcessInfo.processInfo.processIdentifier
        var out: [WindowInfo] = []
        for w in list {
            guard (w[kCGWindowLayer as String] as? Int) == 0,
                  (w[kCGWindowOwnerPID as String] as? Int32) != me,
                  (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.01,
                  let b = w[kCGWindowBounds as String] as? [String: CGFloat],
                  let id = w[kCGWindowNumber as String] as? CGWindowID else { continue }
            let r = CGRect(x: b["X"] ?? 0, y: b["Y"] ?? 0, width: b["Width"] ?? 0, height: b["Height"] ?? 0)
            guard r.width > 40, r.height > 30 else { continue }
            let cocoa = CGRect(x: r.minX, y: primaryHeight - r.maxY, width: r.width, height: r.height)
            out.append(WindowInfo(id: id, frame: cocoa, title: w[kCGWindowName as String] as? String ?? "",
                                  owner: w[kCGWindowOwnerName as String] as? String ?? ""))
        }
        return out
    }
}

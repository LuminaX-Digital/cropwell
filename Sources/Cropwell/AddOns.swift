import AppKit
import ScreenCaptureKit
import SwiftUI

/// Optional add-ons compiled into the same app.
///
/// The open-source build has none and works the same without them. The official download adds Cropwell Pro, a separate
/// closed-source module (not in this repository) that subclasses `CropwellAddOn`. Every hook has a do-nothing default.
/// Drawing hooks use the editor canvas coordinates: points, origin top left, y down.
class CropwellAddOn: NSObject {
    required override init() { super.init() }

    /// Called once after launch.
    func didLaunch() {}

    /// Extra items for the menu bar menu, shown below the capture actions.
    func menuItems() -> [NSMenuItem] { [] }

    /// May change a finished capture before it is copied, saved or shown (for example automatic redaction).
    func process(_ c: Capture, completion: @escaping (Capture) -> Void) { completion(c) }

    /// After every finished capture, once it is copied/saved.
    func didCapture(_ c: Capture) {}

    /// Custom file name (without extension) for saved captures and recordings, or nil for the default.
    func fileName(kind: String) -> String? { nil }

    /// Windows to leave out of screenshots (for example notification banners).
    func hiddenWindows(in content: SCShareableContent) -> [SCWindow] { [] }
    /// Apps to leave out of screen recordings and area re-captures.
    func hiddenApps(in content: SCShareableContent) -> [SCRunningApplication] { [] }

    // MARK: Editor

    func editorButtons(for e: EditorController) -> [NSView] { [] }
    func backdropControls(_ m: BackdropModel) -> AnyView? { nil }
    /// Space a frame (mockup) takes around the image.
    func frameInsets(for b: Backdrop) -> NSEdgeInsets? { nil }
    /// Draws the frame. `framed` is the image plus insets, `image` the image area. Clipped to the rounded frame.
    func drawFrame(for b: Backdrop, framed: CGRect, image: CGRect, in ctx: CGContext) {}
    /// Draws on top of everything (for example a watermark). `canvas` is the whole picture.
    func drawOverlay(for b: Backdrop, canvas: CGRect, image: CGRect, in ctx: CGContext) {}
    /// Extra areas to hide when the user asks to redact sensitive data. Normalised Vision boxes (origin bottom left).
    func extraRedactions(in image: CGImage, completion: @escaping ([CGRect]) -> Void) { completion([]) }

    // MARK: Previews

    /// Extra buttons for the floating preview: SF Symbol, tooltip, action.
    func previewButtons(for c: Capture) -> [(symbol: String, title: String, action: () -> Void)] { [] }
    /// Extra buttons for the card after a screen recording.
    func videoButtons(for url: URL) -> [(title: String, action: () -> Void)] { [] }

    // MARK: Recording

    /// Called before the recording starts. Windows returned by `recordingWindowIDs` are included in the video.
    func recordingWillStart(rect: CGRect, screen: NSScreen) {}
    func recordingWindowIDs() -> [CGWindowID] { [] }
    /// Record the microphone as an extra audio track (macOS 15 or later).
    var recordsMicrophone: Bool { false }
    /// Return true if the add-on shows its own card for the finished video. `clicks`: seconds since start, global point.
    func recordingDidFinish(url: URL, rect: CGRect, clicks: [(time: Double, point: CGPoint)]) -> Bool { false }
    func recordingDidStop() {}

    // MARK: Settings

    /// One extra settings pane: title, SF Symbol, tint and content.
    func settingsPane() -> (title: String, symbol: String, tint: Color, view: AnyView)? { nil }

    /// Self-test hook (`CROPWELL_SELFTEST`): write checks into `dir`, return failures.
    func selfTest(into dir: URL) async -> [String] { [] }
}

/// The loaded add-ons and helpers that combine them.
enum AddOns {
    /// Looked up by class name so the open-source code never references closed code.
    static let all: [CropwellAddOn] = ["Cropwell.ProAddOn"]
        .compactMap { NSClassFromString($0) as? CropwellAddOn.Type }
        .map { $0.init() }

    static var isEmpty: Bool { all.isEmpty }

    static var settingsPane: (title: String, symbol: String, tint: Color, view: AnyView)? {
        all.lazy.compactMap { $0.settingsPane() }.first
    }

    static func process(_ c: Capture, completion: @escaping (Capture) -> Void) {
        var rest = all[...]
        func next(_ c: Capture) {
            guard let a = rest.popFirst() else { completion(c); return }
            a.process(c) { out in DispatchQueue.main.async { next(out) } }
        }
        next(c)
    }

    static func frameInsets(for b: Backdrop) -> NSEdgeInsets {
        guard b.enabled else { return NSEdgeInsets() }
        for a in all { if let i = a.frameInsets(for: b) { return i } }
        return NSEdgeInsets()
    }

    static func extraRedactions(in image: CGImage, completion: @escaping ([CGRect]) -> Void) {
        guard !all.isEmpty else { completion([]); return }
        let group = DispatchGroup()
        var boxes: [CGRect] = []
        for a in all {
            group.enter()
            a.extraRedactions(in: image) { b in DispatchQueue.main.async { boxes += b; group.leave() } }
        }
        group.notify(queue: .main) { completion(boxes) }
    }
}

/// A button that runs a closure (for add-on buttons in AppKit panels).
final class BlockButton: NSButton {
    private var handler: (() -> Void)?

    convenience init(title: String, handler: @escaping () -> Void) {
        self.init(frame: .zero)
        self.title = title
        self.handler = handler
        target = self
        action = #selector(fire)
    }

    convenience init(symbol: String, tip: String, handler: @escaping () -> Void) {
        self.init(frame: .zero)
        image = NSImage(systemSymbolName: symbol, accessibilityDescription: tip)
        toolTip = tip
        self.handler = handler
        target = self
        action = #selector(fire)
    }

    @objc func fire() { handler?() }
}

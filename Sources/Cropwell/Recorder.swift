import AVFoundation
import AppKit
import ImageIO
import ScreenCaptureKit
import UniformTypeIdentifiers

/// Screen recording of an area or a whole display to MP4 (H.264), with optional system audio and click rings.
final class Recorder: NSObject, SCStreamOutput, SCStreamDelegate {
    static private(set) var current: Recorder?
    static var isRecording: Bool { current != nil }
    static var onStateChange: (() -> Void)?
    /// Test hook: called with the finished file (or nil) instead of showing the preview.
    static var onFinish: ((URL?) -> Void)?

    private let rect: CGRect        // Cocoa global points
    private let screen: NSScreen
    private var stream: SCStream?
    private var writer: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private var micInput: AVAssetWriterInput?
    private var started = false
    private let queue = DispatchQueue(label: "cropwell.recorder")
    private let url: URL
    private var startDate = Date()
    private var frameWindow: NSWindow?
    private var panel: NSPanel?
    private var timeLabel: NSTextField?
    private var tick: Timer?
    private var clickMonitor: Any?
    /// Clicks inside the recorded area: seconds since the recording started, global point.
    private var clicks: [(time: Double, point: CGPoint)] = []

    static func start(rect: CGRect, screen: NSScreen, countdown: Bool = true) {
        guard current == nil else { return }
        let r = Recorder(rect: rect, screen: screen)
        current = r
        onStateChange?()
        if countdown { Countdown.run(seconds: 3) { r.begin() } } else { r.begin() }
    }

    static func stop() { current?.finish() }

    private init(rect: CGRect, screen: NSScreen) {
        self.rect = rect.integral
        self.screen = screen
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("Cropwell-\(UUID().uuidString).mp4")
        url = tmp
    }

    private func begin() {
        Task { @MainActor in
            do {
                try await self.startStream()
                self.showChrome()
                self.startClickRings()
            } catch {
                Toast.show(L("Recording failed: ", "Aufnahme fehlgeschlagen: ") + error.localizedDescription, symbol: "exclamationmark.triangle.fill")
                self.cleanup()
                Recorder.onFinish?(nil)
            }
        }
    }

    private func startStream() async throws {
        AddOns.all.forEach { $0.recordingWillStart(rect: rect, screen: screen) }
        let mic = AddOns.all.contains { $0.recordsMicrophone }
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        let id = ScreenCapturer.displayID(of: screen)
        guard let d = content.displays.first(where: { $0.displayID == id }) else { throw CaptureError.noDisplay }
        // Our own windows stay out of the video, except the ones an add-on puts there on purpose (camera, keys).
        let keep = Set(AddOns.all.flatMap { $0.recordingWindowIDs() })
        let filter = SCContentFilter(display: d, excludingApplications: ScreenCapturer.hiddenApps(in: content),
                                     exceptingWindows: content.windows.filter { keep.contains($0.windowID) })
        let scale = CGFloat(filter.pointPixelScale)
        let f = screen.frame
        let local = CGRect(x: rect.minX - f.minX, y: f.maxY - rect.maxY, width: rect.width, height: rect.height)
        let w = Int(rect.width * scale) & ~1, h = Int(rect.height * scale) & ~1
        let fps = max(10, min(60, Prefs.shared.recordFPS))

        let cfg = SCStreamConfiguration()
        cfg.sourceRect = local
        cfg.width = w
        cfg.height = h
        cfg.minimumFrameInterval = CMTime(value: 1, timescale: CMTimeScale(fps))
        cfg.showsCursor = true
        cfg.queueDepth = 6
        cfg.pixelFormat = kCVPixelFormatType_32BGRA
        cfg.colorSpaceName = CGColorSpace.sRGB
        if Prefs.shared.recordAudio {
            cfg.capturesAudio = true
            cfg.excludesCurrentProcessAudio = true
            cfg.sampleRate = 48_000
            cfg.channelCount = 2
        }

        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        let v = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: w,
            AVVideoHeightKey: h,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: max(2_000_000, w * h * fps / 8),
                AVVideoExpectedSourceFrameRateKey: fps,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
            ],
        ])
        v.expectsMediaDataInRealTime = true
        writer.add(v)
        if Prefs.shared.recordAudio {
            let a = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 48_000, AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 160_000,
            ])
            a.expectsMediaDataInRealTime = true
            writer.add(a)
            audioInput = a
        }
        if mic, #available(macOS 15.0, *) {
            cfg.captureMicrophone = true
            let m = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 48_000, AVNumberOfChannelsKey: 1, AVEncoderBitRateKey: 96_000,
            ])
            m.expectsMediaDataInRealTime = true
            writer.add(m)
            micInput = m
        }
        guard writer.startWriting() else { throw writer.error ?? CaptureError.noDisplay }
        self.writer = writer
        videoInput = v

        let s = SCStream(filter: filter, configuration: cfg, delegate: self)
        try s.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
        if Prefs.shared.recordAudio { try s.addStreamOutput(self, type: .audio, sampleHandlerQueue: queue) }
        if micInput != nil, #available(macOS 15.0, *) { try s.addStreamOutput(self, type: .microphone, sampleHandlerQueue: queue) }
        try await s.startCapture()
        stream = s
        startDate = Date()
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sb: CMSampleBuffer, of type: SCStreamOutputType) {
        guard let writer, sb.isValid else { return }
        switch type {
        case .screen:
            guard let attachments = CMSampleBufferGetSampleAttachmentsArray(sb, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
                  let raw = attachments.first?[.status] as? Int, SCFrameStatus(rawValue: raw) == .complete else { return }
            if !started {
                writer.startSession(atSourceTime: sb.presentationTimeStamp)
                started = true
            }
            if videoInput?.isReadyForMoreMediaData == true { videoInput?.append(sb) }
        case .audio:
            guard started, audioInput?.isReadyForMoreMediaData == true else { return }
            audioInput?.append(sb)
        default:
            if #available(macOS 15.0, *), type == .microphone, started, micInput?.isReadyForMoreMediaData == true { micInput?.append(sb) }
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        DispatchQueue.main.async { self.finish() }
    }

    // MARK: UI

    private func showChrome() {
        let fw = NSWindow(contentRect: rect.insetBy(dx: -3, dy: -3), styleMask: .borderless, backing: .buffered, defer: false)
        fw.isOpaque = false
        fw.backgroundColor = .clear
        fw.ignoresMouseEvents = true
        fw.level = .statusBar
        fw.hasShadow = false
        fw.isReleasedWhenClosed = false
        fw.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let v = RecordingFrameView()
        fw.contentView = v
        // A full-screen recording needs no frame.
        if rect.size != screen.frame.size { fw.orderFrontRegardless() }
        frameWindow = fw

        let dot = NSImageView(image: NSImage(systemSymbolName: "record.circle.fill", accessibilityDescription: nil)!)
        dot.contentTintColor = .systemRed
        dot.symbolConfiguration = .init(pointSize: 15, weight: .bold)
        let time = NSTextField(labelWithString: "0:00")
        time.font = .monospacedDigitSystemFont(ofSize: 14, weight: .semibold)
        time.textColor = .white
        timeLabel = time
        let stop = NSButton(title: L("Stop", "Stopp"), target: self, action: #selector(stopTapped))
        stop.bezelStyle = .rounded
        stop.keyEquivalent = "\r"
        let stack = NSStackView(views: [dot, time, stop])
        stack.spacing = 10
        stack.edgeInsets = NSEdgeInsets(top: 8, left: 12, bottom: 8, right: 8)
        let size = stack.fittingSize
        let vf = screen.visibleFrame
        var origin = CGPoint(x: rect.midX - size.width / 2, y: rect.minY - size.height - 12)
        if origin.y < vf.minY + 4 { origin.y = min(rect.maxY + 12, vf.maxY - size.height - 4) }
        if rect.size == screen.frame.size { origin = CGPoint(x: vf.midX - size.width / 2, y: vf.minY + 16) }
        origin.x = min(max(origin.x, vf.minX + 4), vf.maxX - size.width - 4)
        let p = NSPanel(contentRect: NSRect(origin: origin, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .statusBar
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hidesOnDeactivate = false
        p.isReleasedWhenClosed = false
        p.isMovableByWindowBackground = true
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let bg = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        bg.material = .hudWindow
        bg.appearance = NSAppearance(named: .vibrantDark)
        bg.state = .active
        bg.wantsLayer = true
        bg.layer?.cornerRadius = size.height / 2
        stack.frame = bg.bounds
        bg.addSubview(stack)
        p.contentView = bg
        p.orderFrontRegardless()
        panel = p
        tick = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self else { return }
            let s = Int(Date().timeIntervalSince(self.startDate))
            self.timeLabel?.stringValue = String(format: "%d:%02d", s / 60, s % 60)
        }
    }

    private func startClickRings() {
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] e in
            guard let self else { return }
            let p = NSEvent.mouseLocation
            guard self.rect.contains(p) else { return }
            self.clicks.append((Date().timeIntervalSince(self.startDate), p))
            if Prefs.shared.recordClicks { ClickRing.show(at: p, right: e.type == .rightMouseDown) }
        }
    }

    @objc private func stopTapped() { finish() }

    private func finish() {
        guard Recorder.current === self else { return }
        tick?.invalidate()
        if let m = clickMonitor { NSEvent.removeMonitor(m) }
        clickMonitor = nil
        frameWindow?.orderOut(nil)
        panel?.orderOut(nil)
        AddOns.all.forEach { $0.recordingDidStop() }
        let s = stream
        stream = nil
        Task { @MainActor in
            try? await s?.stopCapture()
            self.queue.sync {}
            self.videoInput?.markAsFinished()
            self.audioInput?.markAsFinished()
            self.micInput?.markAsFinished()
            guard let w = self.writer, self.started else {
                self.writer?.cancelWriting()
                Toast.show(L("Nothing was recorded", "Nichts aufgenommen"), symbol: "exclamationmark.triangle.fill")
                self.cleanup()
                Recorder.onFinish?(nil)
                return
            }
            await w.finishWriting()
            if let hook = Recorder.onFinish { self.cleanup(); hook(self.url); return }
            let folder = Prefs.shared.saveFolderURL
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let dest = folder.appendingPathComponent(Output.fileName(ext: "mp4", kind: "recording"))
            try? FileManager.default.moveItem(at: self.url, to: dest)
            Output.playShutter()
            self.cleanup()
            let rect = self.rect, clicks = self.clicks
            if AddOns.all.contains(where: { $0.recordingDidFinish(url: dest, rect: rect, clicks: clicks) }) { return }
            VideoPreview.show(dest)
        }
    }

    private func cleanup() {
        Recorder.current = nil
        Recorder.onStateChange?()
    }
}

private final class RecordingFrameView: NSView {
    override func draw(_ dirtyRect: NSRect) {
        let p = NSBezierPath(roundedRect: bounds.insetBy(dx: 1.5, dy: 1.5), xRadius: 4, yRadius: 4)
        p.lineWidth = 2
        NSColor.systemRed.withAlphaComponent(0.9).setStroke()
        p.setLineDash([8, 5], count: 2, phase: 0)
        p.stroke()
    }
}

/// A short expanding ring where the mouse clicked, visible in the recording.
enum ClickRing {
    static func show(at p: CGPoint, right: Bool) {
        let size: CGFloat = 56
        let w = NSPanel(contentRect: NSRect(x: p.x - size / 2, y: p.y - size / 2, width: size, height: size),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        w.isOpaque = false
        w.backgroundColor = .clear
        w.ignoresMouseEvents = true
        w.level = .screenSaver
        w.hasShadow = false
        w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let v = NSView(frame: NSRect(x: 0, y: 0, width: size, height: size))
        v.wantsLayer = true
        let ring = CAShapeLayer()
        ring.path = CGPath(ellipseIn: CGRect(x: 8, y: 8, width: size - 16, height: size - 16), transform: nil)
        ring.fillColor = (right ? NSColor.systemOrange : NSColor.systemYellow).withAlphaComponent(0.35).cgColor
        ring.strokeColor = (right ? NSColor.systemOrange : NSColor.systemYellow).cgColor
        ring.lineWidth = 3
        ring.frame = v.bounds
        v.layer?.addSublayer(ring)
        w.contentView = v
        w.orderFrontRegardless()
        let grow = CABasicAnimation(keyPath: "transform.scale")
        grow.fromValue = 0.4
        grow.toValue = 1.1
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 1
        fade.toValue = 0
        let g = CAAnimationGroup()
        g.animations = [grow, fade]
        g.duration = 0.45
        g.isRemovedOnCompletion = false
        g.fillMode = .forwards
        ring.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        ring.position = CGPoint(x: size / 2, y: size / 2)
        ring.bounds = v.bounds
        ring.add(g, forKey: "click")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { w.orderOut(nil) }
    }
}

// MARK: - Finished video

/// Floating card after a recording: show in Finder, copy the file, make a GIF.
final class VideoPreview: NSPanel {
    private static var current: VideoPreview?
    private let url: URL

    static func show(_ url: URL) {
        current?.orderOut(nil)
        let p = VideoPreview(url)
        current = p
        p.orderFrontRegardless()
    }

    private init(_ url: URL) {
        self.url = url
        let extra = AddOns.all.flatMap { $0.videoButtons(for: url) }
        let size = NSSize(width: extra.isEmpty ? 300 : 300 + CGFloat(extra.count) * 64, height: 220)
        super.init(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = .floating
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main ?? NSScreen.screens[0]
        setFrameOrigin(NSPoint(x: screen.visibleFrame.maxX - size.width - 20, y: screen.visibleFrame.minY + 20))

        let bg = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        bg.material = .hudWindow
        bg.appearance = NSAppearance(named: .vibrantDark)
        bg.state = .active
        bg.wantsLayer = true
        bg.layer?.cornerRadius = 12
        let thumb = NSImageView(frame: NSRect(x: 10, y: 56, width: size.width - 20, height: size.height - 66))
        thumb.imageScaling = .scaleProportionallyUpOrDown
        thumb.wantsLayer = true
        thumb.layer?.cornerRadius = 6
        bg.addSubview(thumb)
        let gen = AVAssetImageGenerator(asset: AVURLAsset(url: url))
        gen.appliesPreferredTrackTransform = true
        gen.generateCGImageAsynchronously(for: CMTime(seconds: 0.2, preferredTimescale: 600)) { img, _, _ in
            if let img { DispatchQueue.main.async { thumb.image = NSImage(cgImage: img, size: .zero) } }
        }
        func btn(_ title: String, _ sel: Selector) -> NSButton {
            let b = NSButton(title: title, target: self, action: sel)
            b.bezelStyle = .rounded
            b.controlSize = .small
            return b
        }
        let addOnButtons: [NSView] = extra.map { x in
            let b = BlockButton(title: x.title) { [weak self] in self?.dismiss(); x.action() }
            b.bezelStyle = .rounded
            b.controlSize = .small
            return b
        }
        let row = NSStackView(views: [btn(L("Show", "Zeigen"), #selector(reveal)), btn(L("Copy", "Kopieren"), #selector(copyFile)),
                                      btn("GIF", #selector(makeGIF))] + addOnButtons + [btn("✕", #selector(dismiss))])
        row.spacing = 6
        row.frame = NSRect(x: 10, y: 14, width: size.width - 20, height: 30)
        row.distribution = .fillEqually
        bg.addSubview(row)
        contentView = bg
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) { [weak self] in self?.dismiss() }
    }

    @objc private func reveal() { NSWorkspace.shared.activateFileViewerSelecting([url]); dismiss() }

    @objc private func copyFile() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([url as NSURL])
        Toast.show(L("Video copied", "Video kopiert"))
    }

    @objc private func makeGIF() {
        Toast.show(L("Making GIF…", "GIF wird erstellt …"), symbol: "film")
        let src = url
        Task.detached {
            let out = src.deletingPathExtension().appendingPathExtension("gif")
            let ok = await GIFMaker.make(from: src, to: out)
            await MainActor.run {
                if ok {
                    NSWorkspace.shared.activateFileViewerSelecting([out])
                    Toast.show(L("GIF saved", "GIF gesichert"), symbol: "photo.on.rectangle")
                } else {
                    Toast.show(L("GIF failed", "GIF fehlgeschlagen"), symbol: "exclamationmark.triangle.fill")
                }
            }
        }
    }

    @objc func dismiss() {
        orderOut(nil)
        if VideoPreview.current === self { VideoPreview.current = nil }
    }
}

enum GIFMaker {
    /// 12 fps, at most 960 px wide, looping.
    static func make(from video: URL, to out: URL, fps: Double = 12, maxWidth: CGFloat = 960) async -> Bool {
        let asset = AVURLAsset(url: video)
        guard let duration = try? await asset.load(.duration) else { return false }
        let secs = min(CMTimeGetSeconds(duration), 120)
        let count = max(1, Int(secs * fps))
        let gen = AVAssetImageGenerator(asset: asset)
        gen.maximumSize = CGSize(width: maxWidth, height: 10_000)
        gen.requestedTimeToleranceBefore = CMTime(value: 1, timescale: 60)
        gen.requestedTimeToleranceAfter = CMTime(value: 1, timescale: 60)
        guard let dest = CGImageDestinationCreateWithURL(out as CFURL, UTType.gif.identifier as CFString, count, nil) else { return false }
        CGImageDestinationSetProperties(dest, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        let frameProps = [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 1 / fps]] as CFDictionary
        for i in 0..<count {
            let t = CMTime(seconds: Double(i) / fps, preferredTimescale: 600)
            if let (img, _) = try? await gen.image(at: t) { CGImageDestinationAddImage(dest, img, frameProps) }
        }
        return CGImageDestinationFinalize(dest)
    }
}

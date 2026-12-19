import AppKit
import SwiftUI

final class EditorWindow: NSWindow {
    weak var editor: EditorController?

    override func performKeyEquivalent(with e: NSEvent) -> Bool {
        let f = e.modifierFlags.intersection([.command, .shift, .option, .control])
        guard f.contains(.command), let ch = e.charactersIgnoringModifiers?.lowercased(), let ed = editor else {
            return super.performKeyEquivalent(with: e)
        }
        if firstResponder is NSTextView { return super.performKeyEquivalent(with: e) }  // text editing
        switch (ch, f.contains(.shift)) {
        case ("c", false): ed.copyImage(); return true
        case ("s", false): ed.saveImage(); return true
        case ("s", true): ed.saveAs(); return true
        case ("z", false): ed.canvas.undo(); return true
        case ("z", true): ed.canvas.redo(); return true
        case ("w", false): close(); return true
        case ("p", false): ed.pin(); return true
        case ("t", true): ed.recognizeText(); return true
        case ("0", false): ed.zoomToFit(); return true
        case ("1", false): ed.scroll.magnification = 1; return true
        case ("=", _), ("+", _): ed.scroll.magnification *= 1.25; return true
        case ("-", false): ed.scroll.magnification /= 1.25; return true
        default: return super.performKeyEquivalent(with: e)
        }
    }
}

/// Keeps the image centred when it is smaller than the window.
final class CenteringClipView: NSClipView {
    override func constrainBoundsRect(_ proposed: NSRect) -> NSRect {
        var r = super.constrainBoundsRect(proposed)
        guard let doc = documentView else { return r }
        if r.width > doc.frame.width { r.origin.x = (doc.frame.width - r.width) / 2 }
        if r.height > doc.frame.height { r.origin.y = (doc.frame.height - r.height) / 2 }
        return r
    }
}

final class BackdropModel: ObservableObject {
    @Published var backdrop: Backdrop { didSet { onChange?(backdrop) } }
    var onChange: ((Backdrop) -> Void)?
    init(_ b: Backdrop) { backdrop = b }
}

struct BackdropView: View {
    @ObservedObject var model: BackdropModel
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(L("Background", "Hintergrund"), isOn: $model.backdrop.enabled).toggleStyle(.switch)
            HStack(spacing: 8) {
                ForEach(0..<Backdrop.presets.count, id: \.self) { i in
                    let cs = Backdrop.presets[i].map { Color(nsColor: $0) }
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(colors: cs, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 28, height: 28)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(model.backdrop.preset == i ? Color.accentColor : .clear, lineWidth: 2.5))
                        .onTapGesture { model.backdrop.preset = i; model.backdrop.enabled = true }
                }
            }
            Picker(L("Size", "Format"), selection: $model.backdrop.aspect) {
                ForEach(BackdropAspect.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            LabeledContent(L("Padding", "Abstand")) {
                Slider(value: $model.backdrop.padding, in: 8...160)
            }
            LabeledContent(L("Corners", "Ecken")) {
                Slider(value: $model.backdrop.cornerRadius, in: 0...32)
            }
            Toggle(L("Shadow", "Schatten"), isOn: $model.backdrop.shadow)
            ForEach(AddOns.all.indices, id: \.self) { i in
                if let v = AddOns.all[i].backdropControls(model) { Divider(); v }
            }
        }
        .padding(16)
        .frame(width: 280)
    }
}

/// The annotation editor for one capture.
final class EditorController: NSObject, NSWindowDelegate {
    private static var open: [EditorController] = []

    let window: EditorWindow
    let canvas: CanvasView
    let scroll: NSScrollView
    private var toolButtons: [Tool: NSButton] = [:]
    private var undoButton: NSButton!
    private var redoButton: NSButton!
    private var widthControl: NSSegmentedControl!
    private var colorWell: NSColorWell!
    private var sizeLabel: NSTextField!
    private let backdropModel: BackdropModel
    private var backdropPopover: NSPopover?

    static let palette: [NSColor] = [.systemRed, .systemOrange, .systemYellow, .systemGreen, .systemBlue, .systemPurple, .black, .white]
    static let widths: [CGFloat] = [2, 4, 7, 11]

    @discardableResult
    static func open(_ c: Capture) -> EditorController {
        let e = EditorController(capture: c)
        open.append(e)
        e.show()
        return e
    }

    private init(capture: Capture) {
        canvas = CanvasView(capture: capture)
        scroll = NSScrollView()
        backdropModel = BackdropModel(Backdrop())
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let maxW = screen.width * 0.85, maxH = screen.height * 0.85 - 56
        let img = capture.pointSize
        let fit = min(1, maxW / max(img.width, 1), maxH / max(img.height, 1))
        let w = max(960, img.width * fit + 2), h = max(460, img.height * fit + 92)
        window = EditorWindow(contentRect: NSRect(x: 0, y: 0, width: w, height: h),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                              backing: .buffered, defer: false)
        super.init()
        window.editor = self
        window.title = "Cropwell"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.minSize = NSSize(width: 940, height: 400)
        window.tabbingMode = .disallowed
        build()
        canvas.onChange = { [weak self] in self?.refresh() }
        canvas.onSelection = { [weak self] in self?.syncStyleControls() }
        canvas.onToolKey = { [weak self] t in self?.select(tool: t) }
        backdropModel.onChange = { [weak self] b in self?.canvas.backdrop = b; self?.zoomToFitIfSmaller() }
        select(tool: .arrow)
        refresh()
    }

    private func show() {
        window.center()
        AppActivation.show(window)
        window.makeFirstResponder(canvas)
        DispatchQueue.main.async { self.zoomToFit() }
    }

    func windowWillClose(_ n: Notification) {
        canvas.commitText()
        EditorController.open.removeAll { $0 === self }
    }

    // MARK: Layout

    private func symbolButton(_ symbol: String, _ tip: String, _ action: Selector, toggle: Bool = false) -> NSButton {
        let b = NSButton(image: NSImage(systemSymbolName: symbol, accessibilityDescription: tip) ?? NSImage(), target: self, action: action)
        b.bezelStyle = .texturedRounded
        b.isBordered = toggle ? true : true
        b.setButtonType(toggle ? .pushOnPushOff : .momentaryPushIn)
        b.toolTip = tip
        b.imageScaling = .scaleProportionallyDown
        b.widthAnchor.constraint(equalToConstant: 30).isActive = true
        return b
    }

    private func build() {
        let content = NSView()
        window.contentView = content

        let bar = NSVisualEffectView()
        bar.material = .titlebar
        bar.blendingMode = .withinWindow
        bar.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(bar)

        var tools: [NSView] = []
        for (i, t) in Tool.allCases.enumerated() {
            let b = symbolButton(t.symbol, t.title, #selector(toolClicked(_:)), toggle: true)
            b.tag = i
            toolButtons[t] = b
            tools.append(b)
            if t == .select || t == .text || t == .eraser {
                let s = NSBox(); s.boxType = .separator
                tools.append(s)
            }
        }

        var colors: [NSView] = []
        for (i, c) in EditorController.palette.enumerated() {
            let b = NSButton(title: "", target: self, action: #selector(swatchClicked(_:)))
            b.tag = i
            b.isBordered = false
            b.wantsLayer = true
            b.layer?.backgroundColor = c.cgColor
            b.layer?.cornerRadius = 8
            b.layer?.borderWidth = 1
            b.layer?.borderColor = NSColor.black.withAlphaComponent(0.25).cgColor
            b.toolTip = L("Color", "Farbe")
            b.widthAnchor.constraint(equalToConstant: 16).isActive = true
            b.heightAnchor.constraint(equalToConstant: 16).isActive = true
            colors.append(b)
        }
        colorWell = NSColorWell(style: .minimal)
        colorWell.color = .systemRed
        colorWell.target = self
        colorWell.action = #selector(colorWellChanged(_:))
        colorWell.widthAnchor.constraint(equalToConstant: 30).isActive = true
        colors.append(colorWell)

        widthControl = NSSegmentedControl(labels: ["S", "M", "L", "XL"], trackingMode: .selectOne, target: self, action: #selector(widthChanged(_:)))
        widthControl.selectedSegment = 1
        widthControl.segmentStyle = .texturedRounded
        widthControl.toolTip = L("Line width / text size", "Linienstärke / Textgröße")

        undoButton = symbolButton("arrow.uturn.backward", L("Undo (⌘Z)", "Widerrufen (⌘Z)"), #selector(undoClicked))
        redoButton = symbolButton("arrow.uturn.forward", L("Redo (⇧⌘Z)", "Wiederholen (⇧⌘Z)"), #selector(redoClicked))

        let actions: [NSView] = [
            undoButton, redoButton,
            symbolButton("text.viewfinder", L("Recognize text (⇧⌘T)", "Text erkennen (⇧⌘T)"), #selector(ocrClicked)),
            symbolButton("square.on.square.dashed", L("Background / beautify", "Hintergrund / verschönern"), #selector(backdropClicked(_:))),
            symbolButton("eye.slash", L("Hide sensitive data (e-mail, phone, IBAN, keys)", "Sensible Daten verbergen (E-Mail, Telefon, IBAN, Schlüssel)"), #selector(redactClicked)),
            symbolButton("pin", L("Pin on screen (⌘P)", "Auf dem Bildschirm anheften (⌘P)"), #selector(pinClicked)),
        ] + AddOns.all.flatMap { $0.editorButtons(for: self) } + [
            DragOutButton(editor: self),
            symbolButton("doc.on.doc", L("Copy (⌘C)", "Kopieren (⌘C)"), #selector(copyClicked)),
            symbolButton("square.and.arrow.down", L("Save (⌘S, Save As: ⇧⌘S)", "Sichern (⌘S, Sichern unter: ⇧⌘S)"), #selector(saveClicked)),
        ]

        sizeLabel = NSTextField(labelWithString: "")
        sizeLabel.font = .monospacedDigitSystemFont(ofSize: 11, weight: .regular)
        sizeLabel.textColor = .secondaryLabelColor

        let left = NSStackView(views: tools)
        left.spacing = 2
        let mid = NSStackView(views: colors + [widthControl])
        mid.spacing = 6
        let right = NSStackView(views: [sizeLabel] + actions)
        right.spacing = 2
        // Two rows: tools and actions on top, style and size below.
        right.removeView(sizeLabel)
        let top = NSStackView(views: [left, NSView(), right])
        top.spacing = 12
        let bottom = NSStackView(views: [mid, NSView(), sizeLabel])
        bottom.spacing = 12
        let row = NSStackView(views: [top, bottom])
        row.orientation = .vertical
        row.alignment = .leading
        row.spacing = 6
        row.translatesAutoresizingMaskIntoConstraints = false
        top.widthAnchor.constraint(equalTo: row.widthAnchor).isActive = true
        bottom.widthAnchor.constraint(equalTo: row.widthAnchor).isActive = true
        bar.addSubview(row)

        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.contentView = CenteringClipView()
        scroll.documentView = canvas
        scroll.hasVerticalScroller = true
        scroll.hasHorizontalScroller = true
        scroll.autohidesScrollers = true
        scroll.allowsMagnification = true
        scroll.minMagnification = 0.05
        scroll.maxMagnification = 16
        scroll.drawsBackground = true
        scroll.backgroundColor = NSColor(name: nil) { $0.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? NSColor(white: 0.11, alpha: 1) : NSColor(white: 0.86, alpha: 1) }
        content.addSubview(scroll)

        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: content.topAnchor),
            bar.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            bar.heightAnchor.constraint(equalToConstant: 88),
            row.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 78),
            row.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -10),
            row.bottomAnchor.constraint(equalTo: bar.bottomAnchor, constant: -8),
            scroll.topAnchor.constraint(equalTo: bar.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: content.bottomAnchor),
        ])
        NotificationCenter.default.addObserver(forName: NSScrollView.didEndLiveMagnifyNotification, object: scroll, queue: .main) { [weak self] _ in
            self?.refresh()
        }
    }

    func zoomToFit() {
        let avail = scroll.contentView.bounds.size
        let doc = canvas.frame.size
        guard doc.width > 0, avail.width > 0 else { return }
        let m = min(1, (avail.width * scroll.magnification - 24) / doc.width, (avail.height * scroll.magnification - 24) / doc.height)
        scroll.magnification = max(m, 0.05)
        refresh()
    }

    private func zoomToFitIfSmaller() { DispatchQueue.main.async { self.zoomToFit() } }

    // MARK: State

    private func refresh() {
        undoButton?.isEnabled = canvas.canUndo
        redoButton?.isEnabled = canvas.canRedo
        let px = "\(canvas.base.width) × \(canvas.base.height)"
        sizeLabel?.stringValue = "\(px)  \(Int((scroll.magnification * 100).rounded()))%"
    }

    private func syncStyleControls() {
        colorWell.color = canvas.color
        if let i = EditorController.widths.firstIndex(of: canvas.strokeWidth) { widthControl.selectedSegment = i }
    }

    func select(tool t: Tool) {
        canvas.tool = t
        for (k, b) in toolButtons { b.state = k == t ? .on : .off }
        window.makeFirstResponder(canvas)
    }

    // MARK: Actions

    @objc private func toolClicked(_ b: NSButton) { select(tool: Tool.allCases[b.tag]) }

    @objc private func swatchClicked(_ b: NSButton) {
        canvas.color = EditorController.palette[b.tag]
        colorWell.color = canvas.color
        canvas.applyStyleToSelection()
    }

    @objc private func colorWellChanged(_ w: NSColorWell) {
        canvas.color = w.color
        canvas.applyStyleToSelection()
    }

    @objc private func widthChanged(_ s: NSSegmentedControl) {
        canvas.strokeWidth = EditorController.widths[max(0, s.selectedSegment)]
        canvas.applyStyleToSelection()
    }

    @objc private func undoClicked() { canvas.undo() }
    @objc private func redoClicked() { canvas.redo() }
    @objc private func ocrClicked() { recognizeText() }
    @objc private func pinClicked() { pin() }

    @objc private func redactClicked() {
        Toast.show(L("Looking for sensitive data…", "Suche sensible Daten …"), symbol: "eye.slash")
        canvas.redactSensitive { n in
            Toast.show(n == 0 ? L("Nothing sensitive found", "Nichts Sensibles gefunden")
                              : L("Hid \(n) item(s)", "\(n) Stelle(n) verborgen"), symbol: "eye.slash.fill")
        }
    }
    @objc private func copyClicked() { copyImage() }
    @objc private func saveClicked() { saveImage() }

    @objc private func backdropClicked(_ b: NSButton) {
        if backdropPopover?.isShown == true { backdropPopover?.close(); return }
        backdropModel.backdrop = canvas.backdrop
        let p = NSPopover()
        p.behavior = .transient
        p.contentViewController = NSHostingController(rootView: BackdropView(model: backdropModel))
        p.show(relativeTo: b.bounds, of: b, preferredEdge: .maxY)
        backdropPopover = p
        if !canvas.backdrop.enabled { backdropModel.backdrop.enabled = true }
    }

    func copyImage() {
        Output.copy(canvas.render())
        Toast.show(L("Copied to clipboard", "In die Zwischenablage kopiert"))
    }

    func saveImage() {
        if let url = Output.save(canvas.render()) {
            Toast.show(L("Saved ", "Gesichert: ") + url.lastPathComponent, symbol: "square.and.arrow.down.fill")
        }
    }

    func saveAs() { Output.saveAs(canvas.render(), from: window) }

    func pin() { PinWindow.pin(canvas.render(), near: window.frame) }

    func recognizeText() {
        let c = canvas.render()
        OCR.recognize(c.image) { result in TextResultWindow.show(result) }
    }

    func renderForDrag() -> Capture { canvas.render() }
}

/// Drag this button into Finder, Mail, Slack… to drop the edited image as a PNG file.
final class DragOutButton: NSButton, NSDraggingSource {
    weak var editor: EditorController?

    init(editor: EditorController) {
        self.editor = editor
        super.init(frame: .zero)
        image = NSImage(systemSymbolName: "hand.draw", accessibilityDescription: nil)
        bezelStyle = .texturedRounded
        toolTip = L("Drag the image into another app", "Bild in eine andere App ziehen")
        widthAnchor.constraint(equalToConstant: 30).isActive = true
    }

    required init?(coder: NSCoder) { fatalError() }

    override func mouseDown(with event: NSEvent) {
        guard let c = editor?.renderForDrag(), let url = Output.tempFile(c) else { return }
        let item = NSDraggingItem(pasteboardWriter: url as NSURL)
        let thumb = c.nsImage
        let s = NSSize(width: 120, height: 120 * thumb.size.height / max(thumb.size.width, 1))
        item.setDraggingFrame(NSRect(origin: .zero, size: s), contents: thumb)
        beginDraggingSession(with: [item], event: event, source: self)
    }

    func draggingSession(_ s: NSDraggingSession, sourceOperationMaskFor c: NSDraggingContext) -> NSDragOperation { .copy }
}

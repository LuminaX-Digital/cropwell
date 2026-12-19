import AppKit
import Vision

struct OCRResult {
    var text: String
    var codes: [String]
}

/// On-device text and QR/barcode recognition with Apple's Vision framework.
enum OCR {
    static func recognize(_ image: CGImage, completion: @escaping (OCRResult) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let text = VNRecognizeTextRequest()
            text.recognitionLevel = .accurate
            text.usesLanguageCorrection = true
            text.automaticallyDetectsLanguage = true
            let codes = VNDetectBarcodesRequest()
            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            try? handler.perform([text, codes])
            let lines = (text.results ?? []).compactMap { $0.topCandidates(1).first?.string }
            let payloads = (codes.results ?? []).compactMap(\.payloadStringValue)
            let joiner = Prefs.shared.ocrLineBreaks ? "\n" : " "
            let r = OCRResult(text: lines.joined(separator: joiner), codes: Array(NSOrderedSet(array: payloads)) as? [String] ?? payloads)
            DispatchQueue.main.async { completion(r) }
        }
    }

    /// Used by the "Recognize Text" shortcut: copies right away and shows the result.
    static func recognizeAndCopy(_ image: CGImage) {
        recognize(image) { r in
            if let code = r.codes.first {
                Output.copy(text: code)
                Toast.show(L("Copied QR code: ", "QR-Code kopiert: ") + code, symbol: "qrcode")
            } else if !r.text.isEmpty {
                Output.copy(text: r.text)
                Toast.show(L("Copied text: ", "Text kopiert: ") + r.text.replacingOccurrences(of: "\n", with: " "), symbol: "text.viewfinder")
            } else {
                Toast.show(L("No text found", "Kein Text gefunden"), symbol: "text.magnifyingglass")
                return
            }
            TextResultWindow.show(r)
        }
    }
}

final class TextResultWindow: NSObject, NSWindowDelegate {
    private static var open: [TextResultWindow] = []
    private let window: NSWindow
    private let textView: NSTextView

    static func show(_ r: OCRResult) {
        let w = TextResultWindow(r)
        open.append(w)
        w.window.center()
        AppActivation.show(w.window)
    }

    private init(_ r: OCRResult) {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 520, height: 380), styleMask: [.titled, .closable, .resizable],
                          backing: .buffered, defer: false)
        window.title = L("Recognized Text", "Erkannter Text")
        window.isReleasedWhenClosed = false
        let scroll = NSTextView.scrollableTextView()
        textView = scroll.documentView as! NSTextView
        super.init()
        window.delegate = self
        var s = r.text
        if !r.codes.isEmpty { s = r.codes.map { "QR: " + $0 }.joined(separator: "\n") + (s.isEmpty ? "" : "\n\n" + s) }
        if s.isEmpty { s = L("No text found.", "Kein Text gefunden.") }
        textView.string = s
        textView.font = .systemFont(ofSize: 14)
        textView.textContainerInset = NSSize(width: 10, height: 10)
        let copy = NSButton(title: L("Copy All", "Alles kopieren"), target: self, action: #selector(copyAll))
        copy.keyEquivalent = "\r"
        var buttons: [NSView] = [NSView(), copy]
        if let link = r.codes.first(where: { URL(string: $0)?.scheme?.hasPrefix("http") == true }) {
            let open = NSButton(title: L("Open Link", "Link öffnen"), target: self, action: #selector(openLink(_:)))
            open.identifier = NSUserInterfaceItemIdentifier(link)
            buttons.insert(open, at: 1)
        }
        let bar = NSStackView(views: buttons)
        let stack = NSStackView(views: [scroll, bar])
        stack.orientation = .vertical
        stack.edgeInsets = NSEdgeInsets(top: 0, left: 0, bottom: 12, right: 12)
        window.contentView = stack
    }

    @objc private func copyAll() {
        Output.copy(text: textView.string)
        Toast.show(L("Copied", "Kopiert"))
    }

    @objc private func openLink(_ b: NSButton) {
        if let s = b.identifier?.rawValue, let u = URL(string: s) { NSWorkspace.shared.open(u) }
    }

    func windowWillClose(_ n: Notification) { TextResultWindow.open.removeAll { $0 === self } }
}

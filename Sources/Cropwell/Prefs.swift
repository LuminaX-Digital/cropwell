import AppKit
import CropwellCore

/// English first, German when the Mac's first language is German.
let isGerman: Bool = {
    let langs = UserDefaults.standard.persistentDomain(forName: UserDefaults.globalDomain)?["AppleLanguages"] as? [String]
        ?? Locale.preferredLanguages
    return (langs.first ?? "en").hasPrefix("de")
}()

func L(_ en: String, _ de: String) -> String { isGerman ? de : en }

enum AfterCapture: String, CaseIterable {
    case preview, editor, copyOnly
    var title: String {
        switch self {
        case .preview: return L("Show floating preview", "Schwebende Vorschau zeigen")
        case .editor: return L("Open editor", "Editor öffnen")
        case .copyOnly: return L("Only copy / save", "Nur kopieren / sichern")
        }
    }
}

enum ImageFormat: String, CaseIterable {
    case png, jpg
    var title: String { rawValue.uppercased() }
}

/// User settings, stored in UserDefaults.
final class Prefs: ObservableObject {
    static let shared = Prefs()
    private let d = UserDefaults.standard

    /// Registered before any stored property reads UserDefaults (property initializers run before init's body).
    private static let ud: UserDefaults = {
        UserDefaults.standard.register(defaults: [
            "afterCapture": AfterCapture.preview.rawValue,
            "autoCopy": true,
            "autoSave": false,
            "format": ImageFormat.png.rawValue,
            "colorFormat": ColorFormat.hex.rawValue,
            "previewSeconds": 6.0,
            "playSound": true,
            "keepHistory": true,
            "retinaDPI": true,
            "showMagnifier": true,
            "hideDesktopIcons": false,
            "cursorInFullscreen": false,
            "ocrLineBreaks": true,
            "recordAudio": false,
            "recordFPS": 30,
            "recordClicks": true,
            "saveFolder": FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0].path,
        ])
        return UserDefaults.standard
    }()

    private init() {}

    @Published var afterCapture: AfterCapture = AfterCapture(rawValue: Prefs.ud.string(forKey: "afterCapture") ?? "") ?? .preview {
        didSet { d.set(afterCapture.rawValue, forKey: "afterCapture") }
    }
    @Published var autoCopy: Bool = Prefs.ud.bool(forKey: "autoCopy") { didSet { d.set(autoCopy, forKey: "autoCopy") } }
    @Published var autoSave: Bool = Prefs.ud.bool(forKey: "autoSave") { didSet { d.set(autoSave, forKey: "autoSave") } }
    @Published var format: ImageFormat = ImageFormat(rawValue: Prefs.ud.string(forKey: "format") ?? "") ?? .png {
        didSet { d.set(format.rawValue, forKey: "format") }
    }
    @Published var colorFormat: ColorFormat = ColorFormat(rawValue: Prefs.ud.string(forKey: "colorFormat") ?? "") ?? .hex {
        didSet { d.set(colorFormat.rawValue, forKey: "colorFormat") }
    }
    @Published var previewSeconds: Double = Prefs.ud.double(forKey: "previewSeconds") {
        didSet { d.set(previewSeconds, forKey: "previewSeconds") }
    }
    @Published var playSound: Bool = Prefs.ud.bool(forKey: "playSound") { didSet { d.set(playSound, forKey: "playSound") } }
    @Published var keepHistory: Bool = Prefs.ud.bool(forKey: "keepHistory") { didSet { d.set(keepHistory, forKey: "keepHistory") } }
    /// Write 144 dpi into Retina PNGs so they paste at their on-screen size.
    @Published var retinaDPI: Bool = Prefs.ud.bool(forKey: "retinaDPI") { didSet { d.set(retinaDPI, forKey: "retinaDPI") } }
    @Published var showMagnifier: Bool = Prefs.ud.bool(forKey: "showMagnifier") { didSet { d.set(showMagnifier, forKey: "showMagnifier") } }
    @Published var hideDesktopIcons: Bool = Prefs.ud.bool(forKey: "hideDesktopIcons") { didSet { d.set(hideDesktopIcons, forKey: "hideDesktopIcons") } }
    @Published var cursorInFullscreen: Bool = Prefs.ud.bool(forKey: "cursorInFullscreen") { didSet { d.set(cursorInFullscreen, forKey: "cursorInFullscreen") } }
    @Published var ocrLineBreaks: Bool = Prefs.ud.bool(forKey: "ocrLineBreaks") { didSet { d.set(ocrLineBreaks, forKey: "ocrLineBreaks") } }
    @Published var recordAudio: Bool = Prefs.ud.bool(forKey: "recordAudio") { didSet { d.set(recordAudio, forKey: "recordAudio") } }
    @Published var recordFPS: Int = Prefs.ud.integer(forKey: "recordFPS") { didSet { d.set(recordFPS, forKey: "recordFPS") } }
    /// Draw a ring where the mouse clicks while recording.
    @Published var recordClicks: Bool = Prefs.ud.bool(forKey: "recordClicks") { didSet { d.set(recordClicks, forKey: "recordClicks") } }
    @Published var saveFolder: String = Prefs.ud.string(forKey: "saveFolder") ?? "" {
        didSet { d.set(saveFolder, forKey: "saveFolder") }
    }

    var saveFolderURL: URL { URL(fileURLWithPath: (saveFolder as NSString).expandingTildeInPath, isDirectory: true) }

    // MARK: Shortcuts

    func hotKey(for a: CaptureAction) -> HotKeyCombo? {
        if let data = d.data(forKey: "hotkey." + a.rawValue) {
            return try? JSONDecoder().decode(HotKeyCombo?.self, from: data)
        }
        return a.defaultHotKey
    }

    func setHotKey(_ combo: HotKeyCombo?, for a: CaptureAction) {
        d.set(try? JSONEncoder().encode(combo), forKey: "hotkey." + a.rawValue)
        objectWillChange.send()
        HotKeyCenter.shared.reload()
    }
}

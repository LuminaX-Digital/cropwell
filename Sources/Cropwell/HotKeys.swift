import AppKit
import Carbon.HIToolbox

/// Everything Cropwell can start from a shortcut or the menu.
enum CaptureAction: String, CaseIterable {
    case area, fullscreen, window, scrolling, text, colorPicker, ruler, pin, repeatArea, record

    var title: String {
        switch self {
        case .area: return L("Capture Area", "Bereich aufnehmen")
        case .fullscreen: return L("Capture Full Screen", "Ganzen Bildschirm aufnehmen")
        case .window: return L("Capture Window", "Fenster aufnehmen")
        case .scrolling: return L("Scrolling Capture", "Scrollende Aufnahme")
        case .text: return L("Recognize Text (OCR)", "Text erkennen (OCR)")
        case .colorPicker: return L("Pick Color", "Farbe aufnehmen")
        case .ruler: return L("Measure (Ruler)", "Messen (Lineal)")
        case .pin: return L("Capture and Pin", "Aufnehmen und anheften")
        case .repeatArea: return L("Repeat Last Area", "Letzten Bereich wiederholen")
        case .record: return L("Record Screen", "Bildschirm aufnehmen (Video)")
        }
    }

    var symbol: String {
        switch self {
        case .area: return "viewfinder"
        case .fullscreen: return "display"
        case .window: return "macwindow"
        case .scrolling: return "arrow.up.and.down.text.horizontal"
        case .text: return "text.viewfinder"
        case .colorPicker: return "eyedropper"
        case .ruler: return "ruler"
        case .pin: return "pin"
        case .repeatArea: return "arrow.counterclockwise"
        case .record: return "record.circle"
        }
    }

    /// ⌘⇧1 and ⌘⇧2 match what most Mac screenshot tools use; ⌘⇧3–5 stay with macOS.
    var defaultHotKey: HotKeyCombo? {
        let cs = UInt32(cmdKey | shiftKey)
        switch self {
        case .fullscreen: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_1), modifiers: cs, display: "⇧⌘1")
        case .area: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_2), modifiers: cs, display: "⇧⌘2")
        case .window: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_6), modifiers: cs, display: "⇧⌘6")
        case .scrolling: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_7), modifiers: cs, display: "⇧⌘7")
        case .text: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_8), modifiers: cs, display: "⇧⌘8")
        case .colorPicker: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_9), modifiers: cs, display: "⇧⌘9")
        case .ruler: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_0), modifiers: cs, display: "⇧⌘0")
        case .record: return HotKeyCombo(keyCode: UInt32(kVK_ANSI_R), modifiers: UInt32(cmdKey | shiftKey | optionKey), display: "⌥⇧⌘R")
        case .pin, .repeatArea: return nil
        }
    }
}

struct HotKeyCombo: Codable, Equatable {
    var keyCode: UInt32
    var modifiers: UInt32  // Carbon modifier mask
    var display: String

    init(keyCode: UInt32, modifiers: UInt32, display: String) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.display = display
    }

    /// Builds a combo from a key press in the shortcut recorder. Needs at least one of ⌘ ⌃ ⌥.
    init?(event: NSEvent) {
        let f = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard f.contains(.command) || f.contains(.control) || f.contains(.option) else { return nil }
        var m: UInt32 = 0
        if f.contains(.control) { m |= UInt32(controlKey) }
        if f.contains(.option) { m |= UInt32(optionKey) }
        if f.contains(.shift) { m |= UInt32(shiftKey) }
        if f.contains(.command) { m |= UInt32(cmdKey) }
        self.init(keyCode: UInt32(event.keyCode), modifiers: m, display: "")
        display = label
    }

    static let hyperMask = UInt32(controlKey | optionKey | shiftKey | cmdKey)

    /// ⌃⌥⇧⌘ together is the "Hyper" key (often Caps Lock remapped): shown as ✦.
    var isHyper: Bool { modifiers & Self.hyperMask == Self.hyperMask }

    /// What the shortcut looks like, always built from key code + modifiers (so ⇧ never turns 4 into $).
    var label: String {
        var s = ""
        if isHyper { s = "✦" } else {
            if modifiers & UInt32(controlKey) != 0 { s += "⌃" }
            if modifiers & UInt32(optionKey) != 0 { s += "⌥" }
            if modifiers & UInt32(shiftKey) != 0 { s += "⇧" }
            if modifiers & UInt32(cmdKey) != 0 { s += "⌘" }
        }
        return s + Self.keyName(keyCode)
    }

    /// The key's own character on the current keyboard layout, without any modifier (4, not $ or €).
    static func keyName(_ keyCode: UInt32) -> String {
        let special: [UInt32: String] = [49: "Space", 36: "↩", 48: "⇥", 51: "⌫", 53: "⎋", 123: "←", 124: "→", 125: "↓", 126: "↑",
                                         122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7", 100: "F8",
                                         101: "F9", 109: "F10", 103: "F11", 111: "F12", 105: "F13", 107: "F14", 113: "F15",
                                         115: "↖", 119: "↘", 116: "⇞", 121: "⇟", 117: "⌦", 76: "⌤"]
        if let n = special[keyCode] { return n }
        if let src = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
           let ptr = TISGetInputSourceProperty(src, kTISPropertyUnicodeKeyLayoutData) {
            let data = Unmanaged<CFData>.fromOpaque(ptr).takeUnretainedValue() as Data
            var dead: UInt32 = 0
            var chars = [UniChar](repeating: 0, count: 4)
            var len = 0
            let st = data.withUnsafeBytes { raw -> OSStatus in
                guard let layout = raw.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return -1 }
                return UCKeyTranslate(layout, UInt16(keyCode), UInt16(kUCKeyActionDisplay), 0, UInt32(LMGetKbdType()),
                                      OptionBits(kUCKeyTranslateNoDeadKeysBit), &dead, chars.count, &len, &chars)
            }
            if st == noErr, len > 0 {
                let str = String(utf16CodeUnits: chars, count: len).trimmingCharacters(in: .whitespacesAndNewlines)
                if !str.isEmpty { return str.uppercased() }
            }
        }
        return "#\(keyCode)"
    }
}

/// Global shortcuts through Carbon's RegisterEventHotKey: needs no permission at all.
final class HotKeyCenter {
    static let shared = HotKeyCenter()
    var handler: ((CaptureAction) -> Void)?
    private var refs: [EventHotKeyRef] = []
    private var installed = false
    private(set) var failed: [CaptureAction] = []

    func reload() {
        if !installed { install() }
        refs.forEach { UnregisterEventHotKey($0) }
        refs.removeAll()
        failed.removeAll()
        for (i, a) in CaptureAction.allCases.enumerated() {
            guard let c = Prefs.shared.hotKey(for: a) else { continue }
            var ref: EventHotKeyRef?
            let id = EventHotKeyID(signature: OSType(0x4352_5057), id: UInt32(i))  // 'CRPW'
            let st = RegisterEventHotKey(c.keyCode, c.modifiers, id, GetApplicationEventTarget(), 0, &ref)
            if st == noErr, let ref { refs.append(ref) } else { failed.append(a) }
        }
    }

    /// Temporarily drops all shortcuts, e.g. while the recorder listens for a new one.
    func suspend() {
        refs.forEach { UnregisterEventHotKey($0) }
        refs.removeAll()
    }

    private func install() {
        installed = true
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
            var id = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            // Other signatures belong to add-ons with their own handler.
            guard id.signature == OSType(0x4352_5057) else { return OSStatus(eventNotHandledErr) }
            let all = CaptureAction.allCases
            if Int(id.id) < all.count {
                let a = all[Int(id.id)]
                DispatchQueue.main.async { HotKeyCenter.shared.handler?(a) }
            }
            return noErr
        }, 1, &spec, nil, nil)
    }
}

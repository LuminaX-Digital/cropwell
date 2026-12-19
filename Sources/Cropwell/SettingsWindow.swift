import AppKit
import CropwellCore
import ServiceManagement
import SwiftUI

final class SettingsWindow {
    static let shared = SettingsWindow()
    private var window: NSWindow?

    func show(_ pane: SettingsPane? = nil) {
        if let pane { SettingsState.shared.pane = pane }
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 780, height: 580),
                             styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView], backing: .buffered, defer: false)
            w.title = L("Cropwell Settings", "Cropwell-Einstellungen")
            w.titleVisibility = .hidden
            w.titlebarAppearsTransparent = true
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: SettingsView())
            w.center()
            window = w
        }
        AppActivation.show(window!)
    }
}

enum SettingsPane: String, CaseIterable, Identifiable {
    case general, capture, files, editor, recording, shortcuts, permissions, addOn, about

    /// The add-on pane only appears when an add-on brings one.
    static var visible: [SettingsPane] { allCases.filter { $0 != .addOn || AddOns.settingsPane != nil } }
    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: return L("General", "Allgemein")
        case .capture: return L("Capture", "Aufnahme")
        case .files: return L("Files & Clipboard", "Dateien & Zwischenablage")
        case .editor: return L("Text & Colors", "Text & Farben")
        case .recording: return L("Screen Recording", "Bildschirmvideo")
        case .shortcuts: return L("Shortcuts", "Kurzbefehle")
        case .permissions: return L("Permissions", "Berechtigungen")
        case .addOn: return AddOns.settingsPane?.title ?? ""
        case .about: return L("About", "Über Cropwell")
        }
    }

    var subtitle: String {
        switch self {
        case .general: return L("What happens after a capture, and how Cropwell starts.", "Was nach einer Aufnahme passiert und wie Cropwell startet.")
        case .capture: return L("The selection overlay and what ends up in the picture.", "Die Auswahl und was im Bild landet.")
        case .files: return L("Where captures go and in which format.", "Wohin Aufnahmen gehen und in welchem Format.")
        case .editor: return L("Text recognition and the color picker.", "Texterkennung und Farbpipette.")
        case .recording: return L("Video of an area or a whole screen, saved as MP4 or GIF.", "Video eines Bereichs oder Bildschirms, als MP4 oder GIF.")
        case .shortcuts: return L("Global shortcuts work in every app.", "Globale Kurzbefehle funktionieren in jeder App.")
        case .permissions: return L("What macOS needs to allow, and why.", "Was macOS erlauben muss, und warum.")
        case .addOn: return ""
        case .about: return L("Free and open source, made by LuminaX Digital.", "Frei und Open Source, von LuminaX Digital.")
        }
    }

    var symbol: String {
        switch self {
        case .general: return "gearshape.fill"
        case .capture: return "viewfinder"
        case .files: return "folder.fill"
        case .editor: return "text.viewfinder"
        case .recording: return "record.circle.fill"
        case .shortcuts: return "command"
        case .permissions: return "lock.shield.fill"
        case .addOn: return AddOns.settingsPane?.symbol ?? "puzzlepiece.fill"
        case .about: return "info.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .general: return .gray
        case .capture: return .blue
        case .files: return .cyan
        case .editor: return .purple
        case .recording: return .red
        case .shortcuts: return .orange
        case .permissions: return .green
        case .addOn: return AddOns.settingsPane?.tint ?? .pink
        case .about: return .indigo
        }
    }
}

final class SettingsState: ObservableObject {
    static let shared = SettingsState()
    @Published var pane: SettingsPane = .general
}

/// Coloured rounded-square icon like in System Settings.
struct IconTile: View {
    let symbol: String
    let tint: Color
    var size: CGFloat = 22

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
            .fill(LinearGradient(colors: [tint.opacity(0.85), tint], startPoint: .top, endPoint: .bottom))
            .frame(width: size, height: size)
            .overlay(Image(systemName: symbol).font(.system(size: size * 0.52, weight: .semibold)).foregroundStyle(.white))
            .shadow(color: tint.opacity(0.25), radius: size * 0.08, y: size * 0.04)
    }
}

struct SettingsView: View {
    @ObservedObject var state = SettingsState.shared

    var body: some View {
        NavigationSplitView {
            List(selection: Binding(get: { state.pane }, set: { if let p = $0 { state.pane = p } })) {
                ForEach(SettingsPane.visible) { p in
                    HStack(spacing: 10) {
                        IconTile(symbol: p.symbol, tint: p.tint)
                        Text(p.title)
                    }
                    .padding(.vertical, 2)
                    .tag(p)
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 210, ideal: 220, max: 240)
        } detail: {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PaneHeader(pane: state.pane)
                    pane(state.pane)
                }
                .padding(.horizontal, 28)
                .padding(.top, 18)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .id(state.pane)
        }
        .frame(width: 780, height: 580)
    }

    @ViewBuilder private func pane(_ p: SettingsPane) -> some View {
        switch p {
        case .general: GeneralPane()
        case .capture: CapturePane()
        case .files: FilesPane()
        case .editor: TextPane()
        case .recording: RecordingPane()
        case .shortcuts: ShortcutsPane()
        case .permissions: PermissionsView(embedded: true)
        case .addOn: AddOns.settingsPane?.view
        case .about: AboutPane()
        }
    }
}

struct PaneHeader: View {
    let pane: SettingsPane
    var body: some View {
        HStack(spacing: 14) {
            IconTile(symbol: pane.symbol, tint: pane.tint, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(pane.title).font(.title2.weight(.bold))
                Text(pane.subtitle).font(.callout).foregroundStyle(.secondary)
            }
        }
        .padding(.bottom, 4)
    }
}

/// A rounded group of rows, like a grouped Form section.
struct Card<Content: View>: View {
    var title: String?
    var footer: String?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let title {
                Text(title.uppercased()).font(.caption.weight(.semibold)).foregroundStyle(.secondary).padding(.leading, 4)
            }
            VStack(spacing: 0) { content }
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.primary.opacity(0.045)))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.primary.opacity(0.07)))
            if let footer {
                Text(footer).font(.caption).foregroundStyle(.secondary).padding(.horizontal, 4).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct Row<Trailing: View>: View {
    let symbol: String
    let title: String
    var detail: String?
    var last = false
    @ViewBuilder var trailing: Trailing

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: symbol).font(.system(size: 14)).foregroundStyle(.secondary).frame(width: 20)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                    if let detail { Text(detail).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
                }
                Spacer(minLength: 12)
                trailing
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            if !last { Divider().padding(.leading, 46) }
        }
    }
}

struct ToggleRow: View {
    let symbol: String
    let title: String
    var detail: String?
    @Binding var isOn: Bool
    var last = false
    var body: some View {
        Row(symbol: symbol, title: title, detail: detail, last: last) { Toggle("", isOn: $isOn).toggleStyle(.switch).labelsHidden() }
    }
}

// MARK: - Panes

struct GeneralPane: View {
    @ObservedObject var p = Prefs.shared
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Card(title: L("After a capture", "Nach einer Aufnahme")) {
                HStack(spacing: 10) {
                    ForEach(AfterCapture.allCases, id: \.self) { a in
                        ChoiceTile(symbol: a.symbol, title: a.shortTitle, selected: p.afterCapture == a) { p.afterCapture = a }
                    }
                }
                .padding(12)
                Divider()
                Row(symbol: "timer", title: L("Preview stays for", "Vorschau bleibt"), last: true) {
                    Slider(value: $p.previewSeconds, in: 0...20, step: 1).frame(width: 160)
                    Text(p.previewSeconds == 0 ? L("until closed", "bis geschlossen") : "\(Int(p.previewSeconds)) s")
                        .monospacedDigit().foregroundStyle(.secondary).frame(width: 96, alignment: .trailing)
                }
            }
            Card(title: L("Startup & feedback", "Start & Rückmeldung")) {
                ToggleRow(symbol: "power", title: L("Open at login", "Bei der Anmeldung öffnen"), isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, on in
                        do { if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch {
                            launchAtLogin = SMAppService.mainApp.status == .enabled
                        }
                    }
                ToggleRow(symbol: "speaker.wave.2", title: L("Play shutter sound", "Auslösegeräusch abspielen"), isOn: $p.playSound)
                ToggleRow(symbol: "clock.arrow.circlepath", title: L("Keep history of recent captures", "Verlauf der letzten Aufnahmen behalten"),
                          detail: L("The last 50 captures, only on this Mac.", "Die letzten 50 Aufnahmen, nur auf diesem Mac."), isOn: $p.keepHistory, last: true)
            }
        }
    }
}

struct ChoiceTile: View {
    let symbol: String
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol).font(.system(size: 22, weight: .medium))
                    .foregroundStyle(selected ? Color.accentColor : .secondary)
                Text(title).font(.callout.weight(selected ? .semibold : .regular)).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 78)
            .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(selected ? Color.accentColor.opacity(0.13) : Color.primary.opacity(0.035)))
            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(selected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: selected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

extension AfterCapture {
    var symbol: String {
        switch self {
        case .preview: return "rectangle.inset.bottomright.filled"
        case .editor: return "pencil.and.outline"
        case .copyOnly: return "doc.on.clipboard"
        }
    }

    var shortTitle: String {
        switch self {
        case .preview: return L("Floating preview", "Schwebende Vorschau")
        case .editor: return L("Open editor", "Editor öffnen")
        case .copyOnly: return L("Just copy / save", "Nur kopieren / sichern")
        }
    }
}

struct CapturePane: View {
    @ObservedObject var p = Prefs.shared
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Card(title: L("Selection", "Auswahl")) {
                ToggleRow(symbol: "plus.magnifyingglass", title: L("Magnifier while selecting", "Lupe beim Auswählen"),
                          detail: L("Pixel loupe with color and coordinates next to the cursor.", "Pixel-Lupe mit Farbe und Koordinaten neben dem Mauszeiger."),
                          isOn: $p.showMagnifier, last: true)
            }
            Card(title: L("In the picture", "Im Bild"), footer: L("Window captures always include the window's own shadow and rounded corners.",
                                                                 "Fensteraufnahmen enthalten immer den Fensterschatten und die runden Ecken.")) {
                ToggleRow(symbol: "menubar.dock.rectangle", title: L("Hide desktop icons", "Schreibtischsymbole ausblenden"),
                          detail: L("Your wallpaper stays, the icons on it don't.", "Das Hintergrundbild bleibt, die Symbole darauf nicht."),
                          isOn: $p.hideDesktopIcons)
                ToggleRow(symbol: "cursorarrow", title: L("Show the mouse pointer in full-screen captures", "Mauszeiger in Vollbild-Aufnahmen zeigen"),
                          isOn: $p.cursorInFullscreen, last: true)
            }
        }
    }
}

struct FilesPane: View {
    @ObservedObject var p = Prefs.shared
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Card(title: L("Automatically", "Automatisch")) {
                ToggleRow(symbol: "doc.on.clipboard", title: L("Copy each capture to the clipboard", "Jede Aufnahme in die Zwischenablage kopieren"), isOn: $p.autoCopy)
                ToggleRow(symbol: "square.and.arrow.down", title: L("Save each capture to the folder", "Jede Aufnahme im Ordner sichern"), isOn: $p.autoSave, last: true)
            }
            Card(title: L("Files", "Dateien")) {
                Row(symbol: "folder", title: L("Folder", "Ordner"), detail: (p.saveFolder as NSString).abbreviatingWithTildeInPath) {
                    Button(L("Show", "Zeigen")) { NSWorkspace.shared.open(p.saveFolderURL) }
                    Button(L("Choose…", "Wählen …")) { chooseFolder() }
                }
                Row(symbol: "photo", title: L("Format", "Format")) {
                    Picker("", selection: $p.format) {
                        ForEach(ImageFormat.allCases, id: \.self) { Text($0.title).tag($0) }
                    }.pickerStyle(.segmented).labelsHidden().frame(width: 140)
                }
                ToggleRow(symbol: "4k.tv", title: L("Retina images paste at on-screen size", "Retina-Bilder in Bildschirmgröße einfügen"),
                          detail: L("Writes 144 dpi into Retina captures, so Keynote, Pages and Docs show them at the size you saw.",
                                    "Schreibt 144 dpi in Retina-Aufnahmen, damit Keynote, Pages und Docs sie in der gesehenen Größe zeigen."),
                          isOn: $p.retinaDPI, last: true)
            }
        }
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.directoryURL = p.saveFolderURL
        if panel.runModal() == .OK, let u = panel.url { p.saveFolder = u.path }
    }
}

struct TextPane: View {
    @ObservedObject var p = Prefs.shared
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Card(title: L("Text recognition", "Texterkennung"), footer: L("Runs on this Mac with Apple's Vision. QR codes are read too.",
                                                                       "Läuft auf diesem Mac mit Apples Vision. QR-Codes werden mitgelesen.")) {
                ToggleRow(symbol: "text.alignleft", title: L("Keep line breaks", "Zeilenumbrüche behalten"),
                          detail: L("Off: everything becomes one line, handy for pasting into a search field.",
                                    "Aus: alles wird eine Zeile, praktisch zum Einfügen in ein Suchfeld."),
                          isOn: $p.ocrLineBreaks, last: true)
            }
            Card(title: L("Color picker", "Farbpipette")) {
                Row(symbol: "eyedropper", title: L("Copy colors as", "Farben kopieren als"), last: true) {
                    Picker("", selection: $p.colorFormat) {
                        Text("HEX").tag(ColorFormat.hex)
                        Text("RGB").tag(ColorFormat.rgb)
                        Text("HSL").tag(ColorFormat.hsl)
                    }.pickerStyle(.segmented).labelsHidden().frame(width: 180)
                }
            }
        }
    }
}

struct RecordingPane: View {
    @ObservedObject var p = Prefs.shared
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Card(title: L("Video", "Video"), footer: L("Start with the Record Screen shortcut, pick an area or press ↩ for the whole screen. Press the shortcut again or Stop to finish. A 3-second countdown runs first.",
                                                    "Mit dem Kurzbefehl „Bildschirm aufnehmen“ starten, Bereich wählen oder ↩ für den ganzen Bildschirm. Erneut drücken oder Stopp beendet. Vorher läuft ein 3-Sekunden-Countdown.")) {
                Row(symbol: "speedometer", title: L("Frame rate", "Bildrate")) {
                    Picker("", selection: $p.recordFPS) {
                        Text("24").tag(24)
                        Text("30").tag(30)
                        Text("60").tag(60)
                    }.pickerStyle(.segmented).labelsHidden().frame(width: 150)
                }
                ToggleRow(symbol: "speaker.wave.3", title: L("Record system audio", "Systemaudio aufnehmen"),
                          detail: L("Sound your Mac plays, not the microphone.", "Ton, den dein Mac abspielt, nicht das Mikrofon."), isOn: $p.recordAudio)
                ToggleRow(symbol: "cursorarrow.click.2", title: L("Highlight mouse clicks", "Mausklicks hervorheben"),
                          detail: L("A short ring appears where you click.", "Ein kurzer Ring erscheint, wo du klickst."), isOn: $p.recordClicks, last: true)
            }
        }
    }
}

struct ShortcutsPane: View {
    @ObservedObject var p = Prefs.shared
    var body: some View {
        Card(footer: L("Click a shortcut, then press the new keys. ⌫ clears it, Esc cancels. Shortcuts need ⌘, ⌃ or ⌥.",
                       "Kurzbefehl anklicken, dann die neuen Tasten drücken. ⌫ entfernt ihn, Esc bricht ab. Kurzbefehle brauchen ⌘, ⌃ oder ⌥.")) {
            ForEach(Array(CaptureAction.allCases.enumerated()), id: \.element) { i, a in
                Row(symbol: a.symbol, title: a.title, last: i == CaptureAction.allCases.count - 1) { ShortcutRecorder(action: a) }
            }
        }
    }
}

struct ShortcutRecorder: View {
    let action: CaptureAction
    @ObservedObject var p = Prefs.shared
    @State private var recording = false
    @State private var monitor: Any?

    var body: some View {
        let taken = HotKeyCenter.shared.failed.contains(action)
        Button {
            recording ? stop() : start()
        } label: {
            Text(recording ? L("Press keys…", "Tasten drücken …") : (p.hotKey(for: action)?.label ?? L("None", "Keiner")))
                .font(.system(.body, design: .rounded).weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(width: 124)
                .padding(.vertical, 3)
                .foregroundStyle(taken ? .red : (recording ? Color.accentColor : .primary))
        }
        .buttonStyle(.bordered)
        .help(taken ? L("Taken by another app", "Von einer anderen App belegt") : "")
    }

    private func start() {
        recording = true
        HotKeyCenter.shared.suspend()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { e in
            if e.keyCode == 53 { stop(); return nil }
            if e.keyCode == 51 { p.setHotKey(nil, for: action); stop(); return nil }
            if let c = HotKeyCombo(event: e) { p.setHotKey(c, for: action); stop() }
            return nil
        }
    }

    private func stop() {
        recording = false
        if let m = monitor { NSEvent.removeMonitor(m) }
        monitor = nil
        HotKeyCenter.shared.reload()
    }
}

struct AboutPane: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 18) {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 88, height: 88)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Cropwell").font(.largeTitle.weight(.bold))
                    Text(L("Version ", "Version ") + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"))
                        .foregroundStyle(.secondary)
                    Text(L("MIT License · © 2026 LuminaX Digital", "MIT-Lizenz · © 2026 LuminaX Digital")).font(.callout).foregroundStyle(.secondary)
                }
            }
            Card {
                Row(symbol: "chevron.left.forwardslash.chevron.right", title: L("Source code", "Quellcode"), detail: "github.com/LuminaX-Digital/cropwell") {
                    Button(L("Open", "Öffnen")) { NSWorkspace.shared.open(URL(string: "https://github.com/LuminaX-Digital/cropwell")!) }
                }
                Row(symbol: "arrow.down.circle", title: L("Releases", "Versionen"), detail: L("New versions are published on GitHub.", "Neue Versionen erscheinen auf GitHub.")) {
                    Button(L("Open", "Öffnen")) { NSWorkspace.shared.open(URL(string: "https://github.com/LuminaX-Digital/cropwell/releases")!) }
                }
                Row(symbol: "ladybug", title: L("Report a problem", "Problem melden"), last: true) {
                    Button(L("Open", "Öffnen")) { NSWorkspace.shared.open(URL(string: "https://github.com/LuminaX-Digital/cropwell/issues")!) }
                }
            }
            Label(L("Everything runs on this Mac: no account, no upload, no tracking.", "Alles läuft auf diesem Mac: kein Konto, kein Upload, kein Tracking."),
                  systemImage: "hand.raised.fill")
                .font(.callout).foregroundStyle(.secondary)
        }
    }
}

import AppKit
import CropwellCore
import ServiceManagement
import SwiftUI

final class SettingsWindow {
    static let shared = SettingsWindow()
    private var window: NSWindow?

    func show() {
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 520), styleMask: [.titled, .closable],
                             backing: .buffered, defer: false)
            w.title = L("Cropwell Settings", "Cropwell-Einstellungen")
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: SettingsView())
            w.center()
            window = w
        }
        AppActivation.show(window!)
    }
}

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralTab().tabItem { Label(L("General", "Allgemein"), systemImage: "gearshape") }
            ShortcutsTab().tabItem { Label(L("Shortcuts", "Kurzbefehle"), systemImage: "keyboard") }
            PermissionsView().tabItem { Label(L("Permissions", "Berechtigungen"), systemImage: "lock.shield") }
            AboutTab().tabItem { Label(L("About", "Über"), systemImage: "info.circle") }
        }
        .frame(width: 560, height: 520)
    }
}

struct GeneralTab: View {
    @ObservedObject var p = Prefs.shared
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        Form {
            Picker(L("After capture", "Nach der Aufnahme"), selection: $p.afterCapture) {
                ForEach(AfterCapture.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Toggle(L("Copy to clipboard automatically", "Automatisch in die Zwischenablage kopieren"), isOn: $p.autoCopy)
            Toggle(L("Save to folder automatically", "Automatisch im Ordner sichern"), isOn: $p.autoSave)
            HStack {
                Text(L("Folder", "Ordner"))
                Spacer()
                Text((p.saveFolder as NSString).abbreviatingWithTildeInPath).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                Button(L("Choose…", "Wählen …")) { chooseFolder() }
            }
            Picker(L("File format", "Dateiformat"), selection: $p.format) {
                ForEach(ImageFormat.allCases, id: \.self) { Text($0.title).tag($0) }
            }.pickerStyle(.segmented)
            Toggle(L("Retina images paste at on-screen size (144 dpi)", "Retina-Bilder in Bildschirmgröße einfügen (144 dpi)"), isOn: $p.retinaDPI)
            Picker(L("Color format", "Farbformat"), selection: $p.colorFormat) {
                Text("HEX").tag(ColorFormat.hex)
                Text("RGB").tag(ColorFormat.rgb)
                Text("HSL").tag(ColorFormat.hsl)
            }.pickerStyle(.segmented)
            HStack {
                Text(L("Preview stays for", "Vorschau bleibt"))
                Slider(value: $p.previewSeconds, in: 0...20, step: 1)
                Text(p.previewSeconds == 0 ? L("until closed", "bis geschlossen") : "\(Int(p.previewSeconds)) s").frame(width: 90, alignment: .trailing)
            }
            Toggle(L("Magnifier while selecting", "Lupe beim Auswählen"), isOn: $p.showMagnifier)
            Toggle(L("Play shutter sound", "Auslösegeräusch abspielen"), isOn: $p.playSound)
            Toggle(L("Keep history of recent captures", "Verlauf der letzten Aufnahmen behalten"), isOn: $p.keepHistory)
            Toggle(L("Open at login", "Bei der Anmeldung öffnen"), isOn: $launchAtLogin)
                .onChange(of: launchAtLogin) { _, on in
                    do { if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch {
                        launchAtLogin = SMAppService.mainApp.status == .enabled
                    }
                }
        }
        .formStyle(.grouped)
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

struct ShortcutsTab: View {
    @ObservedObject var p = Prefs.shared
    var body: some View {
        Form {
            Section {
                ForEach(CaptureAction.allCases, id: \.self) { a in
                    HStack {
                        Label(a.title, systemImage: a.symbol)
                        Spacer()
                        ShortcutRecorder(action: a)
                    }
                }
            } footer: {
                Text(L("Click a shortcut, then press the new keys. ⌫ clears it. Shortcuts need ⌘, ⌃ or ⌥.",
                       "Kurzbefehl anklicken, dann die neuen Tasten drücken. ⌫ entfernt ihn. Kurzbefehle brauchen ⌘, ⌃ oder ⌥."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

struct ShortcutRecorder: View {
    let action: CaptureAction
    @ObservedObject var p = Prefs.shared
    @State private var recording = false
    @State private var monitor: Any?

    var body: some View {
        Button {
            recording ? stop() : start()
        } label: {
            Text(recording ? L("Press keys…", "Tasten drücken …") : (p.hotKey(for: action)?.display ?? L("None", "Keiner")))
                .frame(minWidth: 110)
                .foregroundStyle(HotKeyCenter.shared.failed.contains(action) ? .red : .primary)
        }
        .help(HotKeyCenter.shared.failed.contains(action) ? L("Taken by another app", "Von einer anderen App belegt") : "")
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

struct AboutTab: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 96, height: 96)
            Text("Cropwell").font(.largeTitle.bold())
            Text(L("Version ", "Version ") + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"))
                .foregroundStyle(.secondary)
            Text(L("Free and open source screenshot tool for macOS.\nMade by LuminaX Digital. MIT License.",
                   "Freies Open-Source-Screenshot-Tool für macOS.\nVon LuminaX Digital. MIT-Lizenz."))
                .multilineTextAlignment(.center)
            Link("github.com/LuminaX-Digital/cropwell", destination: URL(string: "https://github.com/LuminaX-Digital/cropwell")!)
            Text(L("Everything runs on this Mac: no account, no upload, no tracking.",
                   "Alles läuft auf diesem Mac: kein Konto, kein Upload, kein Tracking."))
                .font(.footnote).foregroundStyle(.secondary)
        }
        .padding(30)
    }
}

import AppKit
import ApplicationServices
import CropwellCore
import SwiftUI

/// Screen recording is required for every capture. Control (Accessibility, called "System & App Protection
/// Override" since macOS 27.3) is optional: only auto-scroll in scrolling capture needs it.
final class Permissions: ObservableObject {
    static let shared = Permissions()

    @Published private(set) var screen = CGPreflightScreenCaptureAccess()
    @Published private(set) var control = AXIsProcessTrusted()
    /// Screen access granted while running only takes effect after a relaunch.
    @Published private(set) var screenNeedsRelaunch = false

    let naming: PermissionNaming = {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return PermissionNaming(major: v.majorVersion, minor: v.minorVersion, german: isGerman)
    }()

    private var timer: Timer?
    private let screenAtLaunch = CGPreflightScreenCaptureAccess()

    func startPolling() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.refresh() }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    func refresh() {
        let s = CGPreflightScreenCaptureAccess()
        let c = AXIsProcessTrusted()
        if s != screen { screen = s }
        if c != control { control = c }
        let relaunch = s && !screenAtLaunch
        if relaunch != screenNeedsRelaunch { screenNeedsRelaunch = relaunch }
    }

    func requestScreen() {
        // Adds Cropwell to the list (and shows the system prompt the first time).
        if !CGRequestScreenCaptureAccess() { open(PermissionNaming.screenSettingsURL) }
        refresh()
    }

    func requestControl() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        if !AXIsProcessTrustedWithOptions(opts) { open(PermissionNaming.controlSettingsURL) }
        refresh()
    }

    func open(_ url: String) {
        if let u = URL(string: url) { NSWorkspace.shared.open(u) }
    }

    func relaunch() {
        let path = Bundle.main.bundlePath
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "sleep 0.6; /usr/bin/open \"\(path)\""]
        try? p.run()
        NSApp.terminate(nil)
    }
}

// MARK: - Window

final class PermissionsWindow {
    static let shared = PermissionsWindow()
    private var window: NSWindow?

    func show() {
        Permissions.shared.refresh()
        Permissions.shared.startPolling()
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 520, height: 470),
                             styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
            w.titlebarAppearsTransparent = true
            w.title = L("Set up Cropwell", "Cropwell einrichten")
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: PermissionsView())
            w.center()
            window = w
        }
        AppActivation.show(window!)
    }

    func close() { window?.close() }
}

struct PermissionsView: View {
    @ObservedObject var p = Permissions.shared
    /// Inside the settings window: no welcome header, no Done button.
    var embedded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if !embedded { header }

            row(done: p.screen,
                title: p.naming.screenPane,
                required: true,
                text: L("Needed for every screenshot. Turn on Cropwell in Privacy & Security → \(p.naming.screenPane).",
                        "Für jeden Screenshot nötig. Schalte Cropwell ein unter Datenschutz & Sicherheit → \(p.naming.screenPane)."),
                button: L("Allow Screen Access", "Bildschirmzugriff erlauben"),
                action: p.requestScreen)

            if p.screenNeedsRelaunch {
                HStack {
                    Image(systemName: "arrow.clockwise.circle.fill").foregroundStyle(.orange)
                    Text(L("macOS applies screen access after a restart of Cropwell.",
                           "macOS übernimmt den Bildschirmzugriff erst nach einem Neustart von Cropwell."))
                        .font(.callout)
                    Spacer()
                    Button(L("Quit & Reopen", "Beenden & neu öffnen")) { p.relaunch() }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.orange.opacity(0.12)))
            }

            row(done: p.control,
                title: p.naming.controlPane,
                required: false,
                text: controlText,
                button: L("Allow Auto-Scroll", "Auto-Scroll erlauben"),
                action: p.requestControl)

            if !embedded { footer }
        }
        .padding(embedded ? 0 : 24)
        .frame(width: embedded ? nil : 520)
        .onAppear { p.refresh(); p.startPolling() }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(L("Welcome to Cropwell", "Willkommen bei Cropwell")).font(.title2.bold())
                Text(L("Two switches in System Settings and you're done.",
                       "Zwei Schalter in den Systemeinstellungen, dann bist du fertig."))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 0)
            HStack {
                Text(L("Cropwell never sends anything anywhere. Everything stays on this Mac.",
                       "Cropwell sendet nichts irgendwohin. Alles bleibt auf diesem Mac."))
                    .font(.footnote).foregroundStyle(.secondary)
                Spacer()
                Button(p.screen ? L("Done", "Fertig") : L("Later", "Später")) { PermissionsWindow.shared.close() }
                    .keyboardShortcut(.defaultAction)
            }
        }
    }

    private var controlText: String {
        var s = L("Optional. Lets scrolling capture scroll for you. Find it under Privacy & Security → \(p.naming.controlPane).",
                  "Optional. Damit scrollt die scrollende Aufnahme selbst. Zu finden unter Datenschutz & Sicherheit → \(p.naming.controlPane).")
        if let choice = p.naming.systemWideChoice, let sw = p.naming.systemWideSwitch {
            s += "\n" + L("When macOS asks, choose “\(choice)”: Cropwell scrolls whichever app is under the capture area. Already limited to chosen apps? Click ⓘ next to Cropwell and turn on “\(sw)”.",
                          "Wenn macOS fragt, wähle „\(choice)“: Cropwell scrollt die App unter dem Aufnahmebereich, egal welche. Schon auf ausgewählte Apps beschränkt? Klicke neben Cropwell auf ⓘ und aktiviere „\(sw)“.")
        }
        return s
    }

    private func row(done: Bool, title: String, required: Bool, text: String, button: String, action: @escaping () -> Void) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: done ? "checkmark.circle.fill" : (required ? "exclamationmark.circle.fill" : "circle.dashed"))
                .font(.title2)
                .foregroundStyle(done ? .green : (required ? .orange : .secondary))
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title).font(.headline)
                    Text(required ? L("Required", "Erforderlich") : L("Optional", "Optional"))
                        .font(.caption).padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Capsule().fill(Color.secondary.opacity(0.15)))
                }
                Text(text).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                if !done {
                    Button(button, action: action).controlSize(.regular)
                } else {
                    Text(L("Allowed", "Erlaubt")).font(.callout.weight(.medium)).foregroundStyle(.green)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.primary.opacity(0.04)))
    }
}

/// Accessory app: become a regular app while a real window is open so it shows in ⌘-Tab.
enum AppActivation {
    static func show(_ w: NSWindow) {
        NSApp.setActivationPolicy(.regular)
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: w, queue: .main) { _ in
            DispatchQueue.main.async { updatePolicy() }
        }
    }

    static func updatePolicy() {
        let visible = NSApp.windows.contains { $0.isVisible && $0.styleMask.contains(.titled) && !($0 is NSPanel) }
        if !visible { NSApp.setActivationPolicy(.accessory) }
    }
}

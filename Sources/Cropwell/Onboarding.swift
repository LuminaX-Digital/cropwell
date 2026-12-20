import AppKit
import QuartzCore
import SwiftUI

/// First-run tour: welcome → screen access → "take your first screenshot" → confetti and a few tips.
/// Shown once to new users. People who already have captures in their history (updates) never see it.
enum Onboarding {
    private static let doneKey = "onboardingDone"
    private static let stepKey = "onboardingStep"
    private static let ud = UserDefaults.standard

    static var isDone: Bool { ud.bool(forKey: doneKey) }

    /// Called at launch. Returns true when the tour is showing (then the plain permissions window is not needed).
    @discardableResult
    static func startIfNeeded() -> Bool {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("--tour") { replay(); return true }
        if args.contains("--tour-confetti") {
            OnboardingWindow.shared.show(step: .firstShot)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { ud.set(false, forKey: doneKey); didCapture() }
            return true
        }
        if isDone { return false }
        if !History.items(limit: 1).isEmpty { finish(); return false }
        OnboardingWindow.shared.show(step: OnboardingStep(rawValue: ud.integer(forKey: stepKey)) ?? .welcome)
        return true
    }

    /// Show the tour again (menu: "Welcome Tour…").
    static func replay() {
        ud.set(false, forKey: doneKey)
        OnboardingWindow.shared.show(step: .welcome)
    }

    static func remember(_ step: OnboardingStep) { ud.set(step.rawValue, forKey: stepKey) }

    static func finish() {
        ud.set(true, forKey: doneKey)
        ud.removeObject(forKey: stepKey)
    }

    /// Every finished capture passes here. The first one during the tour is celebrated.
    static func didCapture() {
        guard !isDone, OnboardingWindow.shared.model.step == .firstShot else { return }
        Confetti.burst()
        OnboardingWindow.shared.model.go(.celebrate)
        OnboardingWindow.shared.bringForward(after: 0.6)
    }
}

enum OnboardingStep: Int { case welcome, permission, firstShot, celebrate }

final class OnboardingModel: ObservableObject {
    @Published var step: OnboardingStep = .welcome
    var capture: () -> Void = {}

    func go(_ s: OnboardingStep) {
        withAnimation(.easeInOut(duration: 0.28)) { step = s }
        if s != .celebrate { Onboarding.remember(s) }
    }
}

final class OnboardingWindow {
    static let shared = OnboardingWindow()
    let model = OnboardingModel()
    private var window: NSWindow?

    func show(step: OnboardingStep) {
        // Granted screen access in a previous run: skip straight past that step.
        var s = step
        if s == .permission && CGPreflightScreenCaptureAccess() { s = .firstShot }
        model.step = s
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 520),
                             styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
            w.titlebarAppearsTransparent = true
            w.titleVisibility = .hidden
            w.isMovableByWindowBackground = true
            w.title = L("Welcome to Cropwell", "Willkommen bei Cropwell")
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: OnboardingView(model: model))
            w.center()
            window = w
        }
        AppActivation.show(window!)
    }

    func bringForward(after delay: Double) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let w = self?.window else { return }
            AppActivation.show(w)
        }
    }

    func close() { window?.close() }
}

// MARK: - Views

struct OnboardingView: View {
    @ObservedObject var model: OnboardingModel
    @ObservedObject var perms = Permissions.shared

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch model.step {
                case .welcome: welcome
                case .permission: permission
                case .firstShot: firstShot
                case .celebrate: celebrate
                }
            }
            .id(model.step)
            .transition(.opacity)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            dots.padding(.bottom, 18)
        }
        .frame(width: 560, height: 520)
        .background(TourBackground())
        .onAppear { perms.refresh(); perms.startPolling() }
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(0..<4) { i in
                Capsule()
                    .fill(i == model.step.rawValue ? Color.accentColor : Color.secondary.opacity(0.3))
                    .frame(width: i == model.step.rawValue ? 20 : 6, height: 6)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: model.step)
    }

    // 1 · Welcome
    private var welcome: some View {
        VStack(spacing: 18) {
            FloatingIcon().padding(.top, 40)
            Text(L("Welcome to Cropwell", "Willkommen bei Cropwell")).font(.system(size: 30, weight: .bold, design: .rounded))
            Text(L("Screenshots for Mac, with everything built in. Let's set it up and take your first one: it takes a minute.",
                   "Screenshots für den Mac, alles schon eingebaut. Wir richten es kurz ein und machen deinen ersten: dauert eine Minute."))
                .multilineTextAlignment(.center).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).frame(maxWidth: 400)
            VStack(alignment: .leading, spacing: 12) {
                feature("viewfinder", L("Area, window, scrolling and full screen", "Bereich, Fenster, scrollend und ganzer Bildschirm"))
                feature("pencil.tip.crop.circle", L("Arrows, steps, blur and backgrounds", "Pfeile, Schritte, Unschärfe und Hintergründe"))
                feature("lock.shield", L("No account. Nothing leaves your Mac.", "Kein Konto. Nichts verlässt deinen Mac."))
            }
            .padding(.vertical, 16).padding(.horizontal, 20)
            .frame(maxWidth: 400, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.background.opacity(0.55)))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.primary.opacity(0.07)))
            .padding(.top, 4)
            Spacer()
            Button { model.go(.permission) } label: { Text(L("Get Started", "Los geht's")).frame(width: 200) }
                .controlSize(.large).buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
            Button(L("Skip", "Überspringen")) { Onboarding.finish(); OnboardingWindow.shared.close() }
                .buttonStyle(.link).font(.callout).padding(.bottom, 8)
        }
        .padding(.horizontal, 40)
    }

    // 2 · Screen access
    private var permission: some View {
        VStack(alignment: .leading, spacing: 16) {
            stepHeader(symbol: "rectangle.dashed.badge.record",
                       title: L("Let Cropwell see the screen", "Cropwell den Bildschirm zeigen"),
                       text: L("macOS asks once. Without this, no app can take screenshots.",
                               "macOS fragt einmal. Ohne diese Freigabe kann keine App Screenshots machen."))
            PermissionsView(embedded: true)
            Spacer()
            HStack {
                Button(L("Back", "Zurück")) { model.go(.welcome) }
                Spacer()
                if perms.screenNeedsRelaunch {
                    Button(L("Quit & Reopen", "Beenden & neu öffnen")) {
                        Onboarding.remember(.firstShot)
                        perms.relaunch()
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                } else {
                    Button(L("Continue", "Weiter")) { model.go(.firstShot) }
                        .buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.defaultAction)
                        .disabled(!perms.screen)
                }
            }
        }
        .padding(.horizontal, 36).padding(.top, 40)
    }

    // 3 · First screenshot
    private var firstShot: some View {
        VStack(spacing: 20) {
            Spacer().frame(height: 40)
            ZStack {
                PulseRing()
                Image(systemName: "viewfinder")
                    .font(.system(size: 46, weight: .medium))
                    .foregroundStyle(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
            .frame(width: 140, height: 140)
            Text(L("Take your first screenshot", "Mach deinen ersten Screenshot")).font(.system(size: 26, weight: .bold, design: .rounded))
            Text(L("Press the shortcut, then drag over anything, even this window.",
                   "Drück das Kürzel und zieh einen Rahmen über irgendetwas, auch über dieses Fenster."))
                .multilineTextAlignment(.center).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).frame(maxWidth: 400)
            KeyCaps(text: Prefs.shared.hotKey(for: .area)?.label ?? "⇧⌘2")
            Spacer()
            Button { model.capture() } label: {
                Label(L("Capture Area Now", "Jetzt Bereich aufnehmen"), systemImage: "camera.viewfinder").frame(width: 230)
            }
            .controlSize(.large).buttonStyle(.borderedProminent)
            Text(L("Also in the menu bar: the crop icon at the top right.", "Auch in der Menüleiste: das Zuschnitt-Symbol oben rechts."))
                .font(.footnote).foregroundStyle(.secondary).padding(.bottom, 8)
        }
        .padding(.horizontal, 40)
    }

    // 4 · Celebrate
    private var celebrate: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 36)
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(.white, LinearGradient(colors: [.pink, .purple], startPoint: .top, endPoint: .bottom))
                .symbolEffect(.bounce, options: .nonRepeating, value: model.step)
            Text(L("Your first screenshot!", "Dein erster Screenshot!")).font(.system(size: 28, weight: .bold, design: .rounded))
            Text(L("Click the preview at the bottom of the screen to mark it up, copy it, or drag it straight into any app.",
                   "Klick auf die Vorschau unten am Bildschirm, um ihn zu bearbeiten oder zu kopieren, oder zieh ihn direkt in eine App."))
                .multilineTextAlignment(.center).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).frame(maxWidth: 420)
            VStack(alignment: .leading, spacing: 10) {
                tip(Prefs.shared.hotKey(for: .scrolling)?.label ?? "⇧⌘7", L("Scrolling capture for long pages", "Scrollende Aufnahme für lange Seiten"))
                tip(Prefs.shared.hotKey(for: .text)?.label ?? "⇧⌘8", L("Copy text from anything on screen", "Text von allem auf dem Bildschirm kopieren"))
                tip(Prefs.shared.hotKey(for: .record)?.label ?? "⌥⇧⌘R", L("Record the screen as MP4 or GIF", "Bildschirm als MP4 oder GIF aufnehmen"))
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.primary.opacity(0.05)))
            Spacer()
            HStack(spacing: 12) {
                Button(L("Open Settings", "Einstellungen öffnen")) {
                    Onboarding.finish(); OnboardingWindow.shared.close(); SettingsWindow.shared.show()
                }
                .controlSize(.large)
                Button { Onboarding.finish(); OnboardingWindow.shared.close() } label: { Text(L("Done", "Fertig")).frame(width: 120) }
                    .controlSize(.large).buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 40)
    }

    private func feature(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.accentColor)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.accentColor.opacity(0.12)))
            Text(text)
        }
    }

    private func tip(_ keys: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Text(keys).font(.system(.callout, design: .rounded).weight(.semibold)).frame(width: 64, alignment: .leading)
            Text(text).font(.callout)
        }
    }

    private func stepHeader(symbol: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol).font(.system(size: 30)).foregroundStyle(Color.accentColor).frame(width: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.title2.bold())
                Text(text).foregroundStyle(.secondary)
            }
        }
    }
}

/// The app icon with a very slow, small float. The animation only touches the icon (never the text around it).
private struct FloatingIcon: View {
    var body: some View {
        let icon = Image(nsImage: NSApp.applicationIconImage)
            .resizable().frame(width: 96, height: 96)
            .shadow(color: .purple.opacity(0.3), radius: 16, y: 8)
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            icon
        } else {
            icon.phaseAnimator([false, true]) { v, up in
                v.offset(y: up ? -3 : 3)
            } animation: { _ in .easeInOut(duration: 3) }
        }
    }
}

/// Soft rings that pulse outwards behind the capture icon. Drawn from a clock, so nothing else animates with them.
private struct PulseRing: View {
    var body: some View {
        ZStack {
            if !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
                TimelineView(.animation) { t in
                    let time = t.date.timeIntervalSinceReferenceDate
                    ZStack {
                        ForEach(0..<3) { i in
                            let p = (time / 3 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                            Circle()
                                .stroke(LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom), lineWidth: 1.5)
                                .scaleEffect(0.6 + 0.55 * p)
                                .opacity(0.55 * (1 - p))
                        }
                    }
                }
            }
            Circle().fill(Color.accentColor.opacity(0.12)).frame(width: 96, height: 96)
        }
    }
}

/// Calm background: two soft colour glows that stay where they are.
private struct TourBackground: View {
    var body: some View {
        ZStack {
            Color(nsColor: .windowBackgroundColor)
            RadialGradient(colors: [Color(red: 0.49, green: 0.36, blue: 1).opacity(0.22), .clear], center: .topLeading, startRadius: 0, endRadius: 420)
            RadialGradient(colors: [Color(red: 1, green: 0.31, blue: 0.55).opacity(0.14), .clear], center: .bottomTrailing, startRadius: 0, endRadius: 420)
        }
        .ignoresSafeArea()
    }
}

/// "⇧⌘2" drawn as separate key caps.
private struct KeyCaps: View {
    let text: String
    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(keys.enumerated()), id: \.offset) { _, k in
                Text(k)
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .frame(minWidth: 44, minHeight: 44)
                    .padding(.horizontal, k.count > 1 ? 8 : 0)
                    .background(
                        RoundedRectangle(cornerRadius: 9)
                            .fill(Color(nsColor: .controlBackgroundColor))
                            .shadow(color: .black.opacity(0.18), radius: 0, y: 2)
                    )
                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.secondary.opacity(0.3)))
            }
        }
    }
    private var keys: [String] {
        var out: [String] = []
        var rest = ""
        for ch in text {
            if "⌃⌥⇧⌘✦".contains(ch) { out.append(String(ch)) } else { rest.append(ch) }
        }
        if !rest.isEmpty { out.append(rest) }
        return out
    }
}

// MARK: - Confetti

/// A short, full-screen confetti burst that never takes a click. Skipped when "Reduce motion" is on.
enum Confetti {
    private static var panel: NSPanel?

    static func burst(on screen: NSScreen? = NSScreen.main) {
        guard let screen, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        panel?.orderOut(nil)
        let p = NSPanel(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false
        p.ignoresMouseEvents = true
        p.level = .statusBar
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        let v = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
        v.wantsLayer = true
        p.contentView = v

        let size = screen.frame.size
        let colors: [NSColor] = [
            NSColor(red: 0.49, green: 0.36, blue: 1, alpha: 1), NSColor(red: 0.25, green: 0.72, blue: 1, alpha: 1),
            NSColor(red: 1, green: 0.31, blue: 0.55, alpha: 1), NSColor(red: 1, green: 0.76, blue: 0.2, alpha: 1),
            NSColor(red: 0.2, green: 0.85, blue: 0.6, alpha: 1),
        ]
        let shapes: [CGImage] = [piece(rect: true), piece(rect: false), streamer()]

        // Two cannons from the bottom corners, plus a gentle rain from the top.
        func cannon(x: CGFloat, angle: CGFloat) -> CAEmitterLayer {
            let e = CAEmitterLayer()
            e.emitterPosition = CGPoint(x: x, y: -10)
            e.emitterShape = .point
            e.birthRate = 1
            e.emitterCells = cells(colors: colors, shapes: shapes, angle: angle, velocity: size.height * 0.95, birthRate: 170)
            return e
        }
        let left = cannon(x: size.width * 0.08, angle: .pi / 2 - 0.45)
        let right = cannon(x: size.width * 0.92, angle: .pi / 2 + 0.45)
        let rain = CAEmitterLayer()
        rain.emitterPosition = CGPoint(x: size.width / 2, y: size.height + 20)
        rain.emitterShape = .line
        rain.emitterSize = CGSize(width: size.width, height: 1)
        rain.birthRate = 1
        rain.emitterCells = cells(colors: colors, shapes: shapes, angle: -.pi / 2, velocity: 120, birthRate: 32, spread: 0.3)

        for l in [left, right, rain] { v.layer?.addSublayer(l); l.beginTime = CACurrentMediaTime() }
        p.orderFrontRegardless()
        panel = p

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { left.birthRate = 0; right.birthRate = 0 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { rain.birthRate = 0 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            if panel === p { p.orderOut(nil); panel = nil }
        }
    }

    private static func cells(colors: [NSColor], shapes: [CGImage], angle: CGFloat, velocity: CGFloat, birthRate: Float, spread: CGFloat = 0.32) -> [CAEmitterCell] {
        var out: [CAEmitterCell] = []
        for c in colors {
            for s in shapes {
                let cell = CAEmitterCell()
                cell.contents = s
                cell.color = c.cgColor
                cell.birthRate = birthRate / Float(colors.count * shapes.count)
                cell.lifetime = 5.5
                cell.velocity = velocity
                cell.velocityRange = velocity * 0.35
                cell.emissionLongitude = angle
                cell.emissionRange = spread
                cell.yAcceleration = -560
                cell.xAcceleration = 0
                cell.spin = 4
                cell.spinRange = 8
                cell.scale = 1.1
                cell.scaleRange = 0.45
                cell.alphaSpeed = -0.12
                out.append(cell)
            }
        }
        return out
    }

    private static func piece(rect: Bool) -> CGImage {
        let w = rect ? 14 : 12, h = rect ? 8 : 12
        let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(CGColor(gray: 1, alpha: 1))
        if rect { ctx.fill(CGRect(x: 0, y: 0, width: w, height: h)) } else { ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: w, height: h)) }
        return ctx.makeImage()!
    }

    private static func streamer() -> CGImage {
        let ctx = CGContext(data: nil, width: 6, height: 22, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(CGColor(gray: 1, alpha: 1))
        ctx.addPath(CGPath(roundedRect: CGRect(x: 0, y: 0, width: 6, height: 22), cornerWidth: 3, cornerHeight: 3, transform: nil))
        ctx.fillPath()
        return ctx.makeImage()!
    }
}

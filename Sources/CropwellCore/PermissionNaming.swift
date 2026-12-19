import Foundation

/// Names of the System Settings panes Cropwell sends people to, per macOS version.
///
/// macOS 27.0 renamed "Accessibility" (privacy) to "Device Control and Data Access"; macOS 27.3 renamed it
/// again to "System & App Protection Override" and added a choice between controlling only chosen apps and
/// overriding system protections. Cropwell's auto-scroll posts scroll events to whatever app is under the
/// capture area, so it needs the system-wide choice.
public struct PermissionNaming: Equatable {
    public let major: Int
    public let minor: Int
    public let german: Bool

    public init(major: Int, minor: Int, german: Bool) {
        self.major = major
        self.minor = minor
        self.german = german
    }

    public var offersPerAppAccess: Bool { (major, minor) >= (27, 3) }

    /// Pane that controls posting input events (the old Accessibility list).
    public var controlPane: String {
        if offersPerAppAccess {
            return german ? "Umgehen von Schutzfunktionen für System und Apps" : "System & App Protection Override"
        }
        if major >= 27 { return german ? "Gerätesteuerung und Datenzugriff" : "Device Control and Data Access" }
        return german ? "Bedienungshilfen" : "Accessibility"
    }

    /// Option to pick when macOS asks how much the app may control (27.3+).
    public var systemWideChoice: String? {
        guard offersPerAppAccess else { return nil }
        return german ? "Schutzfunktionen des Systems umgehen" : "Override System Protections"
    }

    /// Switch that widens an existing per-app grant (27.3+).
    public var systemWideSwitch: String? {
        guard offersPerAppAccess else { return nil }
        return german ? "Den gesamten Mac und alle Apps steuern" : "Control Your Entire Mac and All Apps"
    }

    public var screenPane: String {
        if major >= 15 { return german ? "Aufnahme von Bildschirm & Systemaudio" : "Screen & System Audio Recording" }
        return german ? "Bildschirmaufnahme" : "Screen Recording"
    }

    public static let screenSettingsURL = "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
    public static let controlSettingsURL = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
}

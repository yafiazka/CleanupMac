import AppKit
import ApplicationServices

enum AccessibilityMonitor {
    static func isTrusted() -> Bool {
        AXIsProcessTrusted()
    }

    static func openSystemSettings() {
        guard let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        ) else { return }
        NSWorkspace.shared.open(url)
    }
}

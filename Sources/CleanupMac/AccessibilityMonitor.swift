import AppKit
import ApplicationServices

enum AccessibilityMonitor {
    static func isTrusted() -> Bool {
        AXIsProcessTrusted()
    }

    /// Calls AXIsProcessTrustedWithOptions with prompt = true so macOS automatically
    /// registers CleanupMac in System Settings > Privacy & Security > Accessibility.
    @discardableResult
    static func requestTrustPrompt() -> Bool {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [key: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    static func openSystemSettings() {
        guard let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        ) else { return }
        NSWorkspace.shared.open(url)
    }
}

import AppKit
import SwiftUI

enum Palette {
    static let surfacePrimary = adaptive(light: 0xF8FAFC, dark: 0x111418)
    static let surfaceElevated = adaptive(light: 0xFFFFFF, dark: 0x1A1F26)
    static let borderSubtle = adaptive(light: 0xD8DEE6, dark: 0x2C3440)
    static let textPrimary = adaptive(light: 0x0F172A, dark: 0xF1F5F9)
    static let textSecondary = adaptive(light: 0x475569, dark: 0x94A3B8)

    static let dryRunAccent = adaptive(light: 0xB45309, dark: 0xF59E0B)
    static let dryRunTint = adaptive(light: 0xFEF3C7, dark: 0x2B2110)

    static let verifiedAccent = adaptive(light: 0x047857, dark: 0x10B981)
    static let verifiedTint = adaptive(light: 0xD1FAE5, dark: 0x0F2922)

    static let failsafeAccent = adaptive(light: 0xB91C1C, dark: 0xEF4444)
    static let failsafeTint = adaptive(light: 0xFEE2E2, dark: 0x2D1418)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(
            nsColor: NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                return nsColor(hex: isDark ? dark : light)
            }
        )
    }

    private static func nsColor(hex: UInt32) -> NSColor {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return NSColor(srgbRed: r, green: g, blue: b, alpha: 1.0)
    }
}

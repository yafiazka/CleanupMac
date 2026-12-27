import Foundation

public enum AppMode: String, Sendable, Equatable {
    case idle
    case dryRun
    case cleaning
    case error
}

public enum KeyboardConstants {
    public static let leftCommandKeyCode: Int64 = 0x37   // 55
    public static let rightCommandKeyCode: Int64 = 0x36  // 54
    public static let escapeKeyCode: Int64 = 0x35        // 53

    // IOKit / Carbon device-dependent modifier masks
    public static let leftCommandMask: UInt64 = 0x00000008   // NX_DEVICELCMDKEYMASK
    public static let rightCommandMask: UInt64 = 0x00000010  // NX_DEVICERCMDKEYMASK

    public static let sysDefinedEventTypeRawValue: UInt32 = 14 // NX_SYSDEFINED
    public static let auxControlButtonsSubtype: Int16 = 8

    public static let unlockHoldDuration: TimeInterval = 2.0
    public static let failsafeEscapeTaps: Int = 5
    public static let failsafeEscapeWindow: TimeInterval = 2.0
    public static let defaultCleaningDurationSeconds: Int = 60
    public static let extendCleaningStepSeconds: Int = 60
}

public struct TelemetryEvent: Sendable, Equatable {
    public let timestamp: Date
    public let kind: String
    public let detail: String

    public init(timestamp: Date = Date(), kind: String, detail: String) {
        self.timestamp = timestamp
        self.kind = kind
        self.detail = detail
    }

    public var summary: String {
        "\(kind) · \(detail)"
    }
}

public enum KeyEventFormatter {
    public static func keyName(for keyCode: Int64) -> String {
        switch keyCode {
        case KeyboardConstants.leftCommandKeyCode: return "Left ⌘"
        case KeyboardConstants.rightCommandKeyCode: return "Right ⌘"
        case KeyboardConstants.escapeKeyCode: return "Esc"
        case 49: return "Space"
        case 36: return "Return"
        case 48: return "Tab"
        case 51: return "Delete"
        case 56: return "Left Shift"
        case 60: return "Right Shift"
        case 58: return "Left Option"
        case 61: return "Right Option"
        case 59: return "Left Control"
        case 62: return "Right Control"
        case 57: return "Caps Lock"
        case 123: return "Left Arrow"
        case 124: return "Right Arrow"
        case 125: return "Down Arrow"
        case 126: return "Up Arrow"
        default: return "keyCode \(keyCode)"
        }
    }

    public static func mediaKeyName(for keyCode: Int) -> String {
        switch keyCode {
        case 0: return "Volume Up"
        case 1: return "Volume Down"
        case 2: return "Brightness Up"
        case 3: return "Brightness Down"
        case 7: return "Mute"
        case 16: return "Play / Pause"
        case 17: return "Next Track"
        case 18: return "Previous Track"
        case 19: return "Fast Forward"
        case 20: return "Rewind"
        case 21: return "Keyboard Brightness Up"
        case 22: return "Keyboard Brightness Down"
        default: return "mediaCode \(keyCode)"
        }
    }

    public static func formatCountdown(seconds: Int) -> String {
        let clamped = max(0, seconds)
        let mins = clamped / 60
        let secs = clamped % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

import AppKit
import CleanupMacCore
import CoreGraphics
import Foundation

struct ObservedKeyboardEvent: Sendable {
    let timestamp: Date
    let leftCommandDown: Bool
    let rightCommandDown: Bool
    let isEscapeKeyDown: Bool
    let telemetry: TelemetryEvent?
    let tapDisabledNotice: String?
}

final class EventTapService {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var shouldSwallowEvents: Bool = false
    private let onEvent: (ObservedKeyboardEvent) -> Void

    private(set) var isRunning: Bool = false

    init(onEvent: @escaping (ObservedKeyboardEvent) -> Void) {
        self.onEvent = onEvent
    }

    deinit {
        stop()
    }

    /// Starts the CGEventTap.
    /// - Parameter blockKeyboardEvents: `false` for Dry-Run (observe-only), `true` for Cleaning Session (swallows keyboard + media keys).
    func start(blockKeyboardEvents: Bool) -> Result<Void, EventTapError> {
        stop()

        guard AccessibilityMonitor.isTrusted() else {
            return .failure(.permissionDenied)
        }

        self.shouldSwallowEvents = blockKeyboardEvents

        // Trackpad and mouse events are intentionally excluded so pointer controls stay active.
        let mask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.keyUp.rawValue) |
            (1 << CGEventType.flagsChanged.rawValue) |
            (1 << KeyboardConstants.sysDefinedEventTypeRawValue)

        let tapOptions: CGEventTapOptions = blockKeyboardEvents ? .defaultTap : .listenOnly
        let userInfo = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: tapOptions,
            eventsOfInterest: mask,
            callback: { _, type, event, refcon -> Unmanaged<CGEvent>? in
                guard let refcon else {
                    return Unmanaged.passUnretained(event)
                }
                let service = Unmanaged<EventTapService>.fromOpaque(refcon).takeUnretainedValue()
                // Always inspect Unlock Chord & Esc 5x failsafe BEFORE swallowing.
                let swallow = service.handleEvent(type: type, event: event)
                return swallow ? nil : Unmanaged.passUnretained(event)
            },
            userInfo: userInfo
        ) else {
            self.shouldSwallowEvents = false
            return .failure(.tapCreationFailed)
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        self.eventTap = tap
        self.runLoopSource = source
        self.isRunning = true
        return .success(())
    }

    func stop() {
        shouldSwallowEvents = false
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
            eventTap = nil
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
            runLoopSource = nil
        }
        isRunning = false
    }

    /// Returns `true` when the event should be discarded (Cleaning Session active).
    private func handleEvent(type: CGEventType, event: CGEvent) -> Bool {
        let now = Date()

        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            let reason = (type == .tapDisabledByTimeout) ? "tapDisabledByTimeout" : "tapDisabledByUserInput"
            onEvent(
                ObservedKeyboardEvent(
                    timestamp: now,
                    leftCommandDown: false,
                    rightCommandDown: false,
                    isEscapeKeyDown: false,
                    telemetry: TelemetryEvent(timestamp: now, kind: "tap", detail: "Re-enabled (\(reason))"),
                    tapDisabledNotice: reason
                )
            )
            return false
        }

        let rawFlags = event.flags.rawValue
        let leftDown = (rawFlags & KeyboardConstants.leftCommandMask) != 0
        let rightDown = (rawFlags & KeyboardConstants.rightCommandMask) != 0

        if type.rawValue == KeyboardConstants.sysDefinedEventTypeRawValue {
            guard let nsEvent = NSEvent(cgEvent: event),
                  nsEvent.subtype.rawValue == KeyboardConstants.auxControlButtonsSubtype else {
                // Non-media system event (ignore for cleaner telemetry; do not swallow unknown system events).
                return false
            }

            let data1 = nsEvent.data1
            let mediaKeyCode = (data1 & 0xFFFF0000) >> 16
            let keyFlags = data1 & 0x0000FFFF
            let keyState = (keyFlags & 0xFF00) >> 8
            let stateLabel = (keyState == 0x0A) ? "down" : ((keyState == 0x0B) ? "up" : "evt")
            let detail = "\(KeyEventFormatter.mediaKeyName(for: mediaKeyCode)) (\(stateLabel))"

            onEvent(
                ObservedKeyboardEvent(
                    timestamp: now,
                    leftCommandDown: leftDown,
                    rightCommandDown: rightDown,
                    isEscapeKeyDown: false,
                    telemetry: TelemetryEvent(timestamp: now, kind: "media", detail: detail),
                    tapDisabledNotice: nil
                )
            )
            return shouldSwallowEvents
        }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let isAutoRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) == 1
        // Privacy hardening: only report modifier/navigation key names or opaque keyCode numbers.
        // Never call keyboardGetUnicodeString or store typed text.
        let keyLabel = KeyEventFormatter.keyName(for: keyCode)

        switch type {
        case .flagsChanged:
            let detail = "\(keyLabel)"
            onEvent(
                ObservedKeyboardEvent(
                    timestamp: now,
                    leftCommandDown: leftDown,
                    rightCommandDown: rightDown,
                    isEscapeKeyDown: false,
                    telemetry: TelemetryEvent(timestamp: now, kind: "modifier", detail: detail),
                    tapDisabledNotice: nil
                )
            )
            return shouldSwallowEvents
        case .keyDown:
            let isEsc = (keyCode == KeyboardConstants.escapeKeyCode) && !isAutoRepeat
            let suffix = isAutoRepeat ? " (repeat)" : ""
            onEvent(
                ObservedKeyboardEvent(
                    timestamp: now,
                    leftCommandDown: leftDown,
                    rightCommandDown: rightDown,
                    isEscapeKeyDown: isEsc,
                    telemetry: TelemetryEvent(timestamp: now, kind: "key", detail: "\(keyLabel)\(suffix)"),
                    tapDisabledNotice: nil
                )
            )
            return shouldSwallowEvents
        case .keyUp:
            onEvent(
                ObservedKeyboardEvent(
                    timestamp: now,
                    leftCommandDown: leftDown,
                    rightCommandDown: rightDown,
                    isEscapeKeyDown: false,
                    telemetry: nil,
                    tapDisabledNotice: nil
                )
            )
            return shouldSwallowEvents
        default:
            return false
        }
    }
}

enum EventTapError: LocalizedError {
    case permissionDenied
    case tapCreationFailed

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Accessibility permission is required."
        case .tapCreationFailed:
            return "macOS denied creating the CGEventTap."
        }
    }
}

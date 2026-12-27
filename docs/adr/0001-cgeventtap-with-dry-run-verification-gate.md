---
status: accepted
---

# Use CGEventTap with a Mandatory Dry-Run Verification Gate

CleanupMac will intercept keyboard and media key events via a CoreGraphics `CGEventTap` (listening to `keyDown`, `keyUp`, `flagsChanged`, and `NX_SYSDEFINED` / system-defined media events) and distinguish Left Command (`0x37` / `NX_DEVICELCMDKEYMASK`) from Right Command (`0x36` / `NX_DEVICERCMDKEYMASK`). Entering a Cleaning Session is gated behind a mandatory Dry-Run Mode pass where the event tap runs in observe-only mode (passing every event through unchanged) until the user grants Accessibility permission and completes one 2.0-second Unlock Chord on their actual hardware.

## Considered Options

- **NSEvent.addGlobalMonitorForEvents**: Rejected because global `NSEvent` monitors are observe-only and cannot swallow or suppress keyboard events from reaching other macOS apps.
- **IOHIDManager exclusive device grab**: Rejected because seizing the HID keyboard device risks locking out system-level recovery shortcuts, requires Input Monitoring / elevated entitlements, and makes per-key failsafe inspection (`Esc` 5x) and clean crash recovery harder than an event tap.
- **Immediate lock on app launch**: Rejected because external keyboards, remapped modifier keys (e.g., Karabiner, Caps Lock remaps), or missing Accessibility permissions could prevent the Left+Right Command chord from ever registering, leaving the user stuck.

## Consequences

- The user must grant macOS **Accessibility** permission (`AXIsProcessTrusted`) once for the signed/ad-hoc `.app` bundle; without it, `CGEvent.tapCreate` returns `nil` and the app stays in a clear Permission Required state.
- Hardware-level keys such as the Power / Touch ID button cannot be suppressed by `CGEventTap` and remain outside software control.
- If the macOS WindowServer temporarily disables the tap due to timeout (`tapDisabledByTimeout`), the tap callback must immediately re-enable it or fall back to unlocking so input is never stranded.

# Issue #1: [Scratch / Spike] Dry-Run Mode, CGEventTap Diagnostics, and Failsafe Exit (No Keyboard Locking)

- **Labels**: `milestone:0-scratch`, `type:spike`, `priority:high`, `safety-critical`
- **Milestone**: Milestone 0: Dry-Run & Hardware Verification
- **Related Docs**: [GLOSSARY.md](../../GLOSSARY.md), [DESIGN.md](../../DESIGN.md), [ADR-0001](../adr/0001-cgeventtap-with-dry-run-verification-gate.md), [00-testing-scratchpad.md](../scratch/00-testing-scratchpad.md)

## Goal

Build the initial runnable macOS Swift Package (`CleanupMac`) with **Dry-Run Mode only** (no keyboard blocking/swallowing yet) so the user can safely test Accessibility permissions, `CGEventTap` event capture, independent `Left Command` + `Right Command` 2.0-second Unlock Chord detection, and emergency Failsafe Exit on their real Mac hardware.

## Safety Constraint

**Hard Requirement**: In this issue, the `CGEventTap` callback **must always return `Unmanaged.passUnretained(event)`**. No keyboard or media key event may be discarded.

## Scope

1. **Swift Package Scaffold**:
   - `Package.swift` targeting macOS (executable target `CleanupMac`, SwiftUI + AppKit + CoreGraphics).
   - Minimal build script (`scripts/build-app.sh`) to wrap the binary into `build/CleanupMac.app` with `Info.plist` (`LSUIElement = true`) and ad-hoc signing so macOS Accessibility permissions can be granted cleanly.
2. **Accessibility Permission Monitor**:
   - Check `AXIsProcessTrusted()`.
   - Provide a direct button to open `x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility` and a "Re-check Permission" button.
3. **Observe-Only `CGEventTap` Engine**:
   - Listen to `keyDown`, `keyUp`, `flagsChanged`, and `NX_SYSDEFINED` (`rawValue: 14`).
   - Distinguish `Left Command` (`0x37` / `NX_DEVICELCMDKEYMASK`) and `Right Command` (`0x36` / `NX_DEVICERCMDKEYMASK`) independently.
   - Track simultaneous hold duration (target: `2.0` seconds) with smooth progress (`0.0 ... 1.0`), resetting immediately if either key is released early.
   - Track rapid `Escape` (`keyCode 53`, non-autorepeat) taps (5 presses within 2.0s) to trigger Failsafe Exit.
   - Handle `tapDisabledByTimeout` / `tapDisabledByUserInput` by re-enabling the tap and logging status.
4. **Menu Bar Popover & Floating HUD (Precision Tactile Utility)**:
   - Menu Bar `MenuBarExtra` with status badge, Accessibility check, Verification Gate checklist, "Start Dry-Run Test", disabled "Start Cleaning Session" (with clear label explaining Cleaning Session is locked until Dry-Run passes & Issue #2 is implemented), and "Quit CleanupMac".
   - Non-activating always-on-top Floating HUD (`NSPanel`) in Dry-Run Amber theme showing:
     - `⌘ L` and `⌘ R` tactile keycap indicators
     - 2.0s Unlock Chord progress bar
     - Live telemetry readout (last event type, keycode, media key label, `Esc` tap counter `0/5`)
     - Clickable "Stop Dry-Run" and "Quit App" buttons
   - Follow [DESIGN.md](../../DESIGN.md) tokens (Light & Dark mode, WCAG AA >= 4.5:1, `@Environment(\.accessibilityReduceMotion)`, `.accessibilityLabel`).

## Acceptance Criteria

- [ ] `swift build` succeeds with zero warnings/errors and `./scripts/build-app.sh` produces a runnable `build/CleanupMac.app`.
- [ ] All 10 test cases (`T-01` through `T-10`) in [00-testing-scratchpad.md](../scratch/00-testing-scratchpad.md) pass on the user's Mac.
- [ ] Normal typing in other apps continues uninterrupted while Dry-Run Mode is active.
- [ ] Holding `Left ⌘` alone or `Right ⌘` alone does NOT advance the Unlock Chord progress.
- [ ] Holding both `Left ⌘ + Right ⌘` for 2.0s marks the Verification Gate as Passed.
- [ ] Pressing `Esc` 5 times rapidly OR clicking "Stop Dry-Run" / "Quit CleanupMac" immediately stops Dry-Run and cleanly tears down the event tap.
- [ ] Passes `/anti-slop` Delivery Gate (Mode 1 During).

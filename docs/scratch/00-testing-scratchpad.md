# Scratch & Dry-Run Verification Runbook

This scratchpad tracks the initial **non-blocking testing phase** for **CleanupMac** before keyboard locking (`Cleaning Session`) is ever enabled.

## Safety Rule for Scratch Phase

During Milestone 0 (Issue #1), CleanupMac **must not swallow or block any keyboard or media key event**. The `CGEventTap` runs strictly in observe-only / pass-through mode (`Unmanaged.passUnretained(event)`), so your Mac keyboard stays 100% responsive even if a bug occurs.

---

## Pre-Flight Environment Checklist

- [ ] macOS Accessibility permission granted to the built `.app` bundle (`System Settings > Privacy & Security > Accessibility`)
- [ ] Verify no conflicting key-remapping tool (e.g., Karabiner-Elements, BetterTouchTool) remaps `Left Command`, `Right Command`, or `Escape`
- [ ] Identify hardware under test:
  - Keyboard: `[ ] Built-in MacBook Keyboard` / `[ ] External USB/Bluetooth Keyboard`
  - Layout: `[ ] US ANSI` / `[ ] ISO` / `[ ] Other: ___`

---

## Test Matrix (Dry-Run Mode)

Run each scenario in order. Mark **PASS** only when every expected behavior is observed.

| ID | Scenario | Action | Expected Behavior | Status | Notes |
|---|---|---|---|---|---|
| **T-01** | Permission Missing State | Launch CleanupMac without Accessibility permission | Menu Bar shows Permission Missing state; "Start Dry-Run Test" and "Start Cleaning Session" are disabled; "Open System Settings" opens Accessibility pane | `[ ]` | |
| **T-02** | Permission Re-check | Grant Accessibility permission, click "Re-check Permission" | Permission check turns green without restarting the app; "Start Dry-Run Test" becomes enabled | `[ ]` | |
| **T-03** | Observe-Only Passthrough | Start Dry-Run Mode, open TextEdit/Notes, type normal text (`hello 123`) | All characters type normally into Notes (zero blocking); Floating HUD live telemetry displays `keyDown` / `keyUp` events | `[ ]` | |
| **T-04** | Left Command Isolation | Press and hold only `Left ⌘` | HUD lights up `⌘ L` only; `⌘ R` stays dim; 2.0s Unlock Chord progress remains at `0%` | `[ ]` | |
| **T-05** | Right Command Isolation | Press and hold only `Right ⌘` | HUD lights up `⌘ R` only; `⌘ L` stays dim; 2.0s Unlock Chord progress remains at `0%` | `[ ]` | |
| **T-06** | Early Release Reset | Hold `Left ⌘ + Right ⌘` for ~1.0s, then release one key | Progress bar fills to ~50% while both are held, then resets cleanly to `0%` on release; Verification Gate stays Unverified | `[ ]` | |
| **T-07** | Full Unlock Chord (2.0s) | Hold `Left ⌘ + Right ⌘` simultaneously for 2.0s | Progress bar reaches `100%`; Verification Gate switches to **Passed**; clear visual confirmation shown | `[ ]` | |
| **T-08** | Media / Function Key Telemetry | Press Volume Up/Down or Brightness keys in Dry-Run Mode | Volume/Brightness still works normally in Dry-Run; HUD telemetry logs `NX_SYSDEFINED` media key event | `[ ]` | |
| **T-09** | Failsafe Layer 1 (`Esc` 5x) | Tap `Esc` 5 times rapidly (within 2.0s) | HUD `Esc` counter increments `1/5 .. 5/5` and triggers Failsafe Exit (stops Dry-Run immediately) | `[ ]` | |
| **T-10** | Failsafe Layer 2 (Mouse/UI) | Click "Stop Dry-Run" in Floating HUD, then test "Quit CleanupMac" in Menu Bar | Session ends immediately on click; app terminates cleanly and releases `CGEventTap` | `[ ]` | |

---

## Diagnostic & Fix Loop (If a Test Fails)

If any test fails during Dry-Run testing, **do not proceed to Issue #2 (Cleaning Session lock)**. Record the symptom below and fix it first:

1. **`CGEvent.tapCreate` returns `nil`**:
   - Cause: Accessibility permission is bound to an older binary signature or missing.
   - Fix: Rebuild via the ad-hoc signed `.app` bundle script, remove old entry in System Settings > Accessibility, re-add `.app`, and re-test T-01/T-02.
2. **Both `⌘ L` and `⌘ R` light up together when pressing only one Command key**:
   - Cause: Checking generic `.maskCommand` instead of device-dependent flags (`NX_DEVICELCMDKEYMASK` = `0x00000008`, `NX_DEVICERCMDKEYMASK` = `0x00000010`) or keycodes (`0x37` Left, `0x36` Right).
   - Fix: Inspect `event.flags.rawValue` bitmasks directly in the `flagsChanged` handler and re-test T-04/T-05.
3. **Media keys do not appear in telemetry**:
   - Cause: Event mask missing `CGEventType(rawValue: 14)` (`NX_SYSDEFINED`).
   - Fix: Include `1 << 14` in the tap event mask and decode `NSEvent(cgEvent:)?.subtype.rawValue == 8`.
4. **`Esc` 5x failsafe does not trigger**:
   - Cause: Tap window too short or key-repeat events counted/ignored incorrectly.
   - Fix: Ignore `keyboardAutorepeat == 1`, track timestamps of distinct `keyDown` for keycode `53` (`Esc`) within a rolling 2.0-second window.

---

## Exit Gate to Unlock Cleaning Session (Issue #2)

- [ ] T-01 through T-10 all **PASS** on target Mac hardware
- [ ] Zero stuck modifier states after stopping Dry-Run or quitting the app
- [ ] Ready to enable event swallowing in Issue #2

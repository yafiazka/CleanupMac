# CleanupMac

A macOS menu bar utility that temporarily disables keyboard input so a user can physically wipe and clean their Mac keyboard safely without triggering unintended input.

## Language

**Dry-Run Mode**:
The default diagnostic state where the app observes keyboard input, permission health, and unlock gestures in real time without blocking any input from reaching macOS.
_Avoid_: scratch mode, test mode, mock mode

**Cleaning Session**:
An active lock state where keyboard and media or function key input is intercepted and discarded so the physical keyboard can be wiped safely, while trackpad and mouse input remain active.
_Avoid_: lock mode, freeze state, clean mode

**Unlock Chord**:
Holding both Left Command and Right Command simultaneously for 2.0 seconds to end an active Cleaning Session or pass Dry-Run verification.
_Avoid_: release shortcut, hotkey, unlock combo

**Verification Gate**:
The prerequisite check that keeps Cleaning Session unavailable until the user has granted the required system permission and completed the Unlock Chord at least once in Dry-Run Mode.
_Avoid_: onboarding, setup wizard, preflight

**Floating HUD**:
The compact, always-on-top status panel shown while Dry-Run Mode or a Cleaning Session is active so the user can see live key telemetry, Unlock Chord progress, and emergency controls at a glance.
_Avoid_: popup, modal, overlay

**Failsafe Exit**:
The three-layer emergency escape mechanism (pressing Escape 5 times rapidly, clicking the unlock or quit control in the Floating HUD or Menu Bar, and an adjustable 60-second default auto-unlock timeout during Cleaning Sessions) that guarantees keyboard control can always be restored if the Unlock Chord fails.
_Avoid_: panic key, force kill, key paksa

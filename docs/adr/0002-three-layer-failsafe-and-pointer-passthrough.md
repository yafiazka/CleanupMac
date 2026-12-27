---
status: accepted
---

# Three-Layer Failsafe Exit and Explicit Pointer Passthrough

CleanupMac will never intercept trackpad or mouse events during a Cleaning Session, and every Cleaning Session runs with a three-layer Failsafe Exit: rapid Escape key presses (5 presses within a short window, evaluated before swallowing events), a clickable Unlock / Force Quit control in both the Floating HUD and Menu Bar, and a 60-second default auto-unlock countdown (extendable in +60s increments or toggled off in the HUD).

## Considered Options

- **Block both keyboard and trackpad**: Rejected because blocking pointer input eliminates the most reliable non-keyboard escape hatch if the Unlock Chord fails to register.
- **Keyboard-only panic shortcut without timeout**: Rejected because a stuck modifier state, broken event tap, or remapped Escape key could still leave the user unable to unlock without rebooting or force-killing from another device.

## Consequences

- Users must avoid resting their palm on the trackpad if they do not want accidental clicks while wiping; the trade-off is guaranteed one-click recovery at all times.
- Even if the Unlock Chord logic has a bug during early testing, the 60-second timer and clickable HUD button guarantee the keyboard returns to normal operation automatically.

# Issue #2: Verification Gate and Cleaning Session Keyboard Lock

- **Labels**: `milestone:1-core`, `type:feature`, `priority:high`, `safety-critical`
- **Milestone**: Milestone 1: Cleaning Session & Safety
- **Depends On**: Issue #1 (`T-01` through `T-10` all PASS)
- **Related Docs**: [GLOSSARY.md](../../GLOSSARY.md), [ADR-0001](../adr/0001-cgeventtap-with-dry-run-verification-gate.md), [ADR-0002](../adr/0002-three-layer-failsafe-and-pointer-passthrough.md)

## Goal

Enable the real **Cleaning Session** mode that intercepts and discards keyboard and media/function key events while keeping trackpad/mouse input active, strictly gated behind the **Verification Gate**.

## Scope

1. **Verification Gate Enforcement**:
   - "Start Cleaning Session" stays disabled until Accessibility permission is granted AND the user has completed at least one 2.0-second Unlock Chord in Dry-Run Mode.
   - Persist or keep session-scoped verification state clearly displayed in the Menu Bar popover (with an option to re-run Dry-Run anytime).
2. **Active Event Interception (`Cleaning Session`)**:
   - Swallow (`return nil`) all `keyDown`, `keyUp`, `flagsChanged`, and `NX_SYSDEFINED` (media/brightness/volume/play-pause) events while Cleaning Session is active.
   - **Evaluate Unlock Chord and `Esc` 5x Failsafe BEFORE discarding events** so releasing the lock always works reliably.
   - Explicitly **do not** register mouse/trackpad event masks in the tap (pointer passthrough per ADR-0002).
3. **Resilient Tap Recovery & Clean Teardown**:
   - If `CGEventTap` fails to start or is disabled mid-session and cannot be re-enabled, immediately end the Cleaning Session, release the lock, and show the Event Tap Interrupted error banner in the HUD/Popover.
   - Ensure `applicationWillTerminate` and `deinit` always disable and invalidate the `CFMachPort` and run-loop source.

## Acceptance Criteria

- [ ] Attempting to start Cleaning Session before passing Dry-Run is blocked with a clear inline explanation.
- [ ] While Cleaning Session is active, typing characters, pressing `Cmd+Q`, `Cmd+Tab`, `Space`, and pressing Volume/Brightness media keys have zero effect on macOS or background apps.
- [ ] Trackpad movement and clicks remain 100% responsive throughout the Cleaning Session.
- [ ] Holding `Left ⌘ + Right ⌘` for 2.0s ends the Cleaning Session and immediately restores full keyboard input.
- [ ] Hardware note documented in UI/README: Power / Touch ID button cannot be suppressed by software.
- [ ] Unit tests cover state machine transitions (`idle -> dryRun -> verified -> cleaning -> idle`) and early-release chord resets.

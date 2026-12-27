# Issue #3: Three-Layer Failsafe Exit, Auto-Unlock Countdown, and HUD Polish

- **Labels**: `milestone:1-core`, `type:feature`, `priority:high`, `ui-ux`
- **Milestone**: Milestone 1: Cleaning Session & Safety
- **Depends On**: Issue #2
- **Related Docs**: [DESIGN.md](../../DESIGN.md), [ADR-0002](../adr/0002-three-layer-failsafe-and-pointer-passthrough.md)

## Goal

Complete all three layers of **Failsafe Exit** during an active Cleaning Session and polish the Floating HUD and Menu Bar UI to meet every requirement in [DESIGN.md](../../DESIGN.md) and the `/anti-slop` Delivery Gate.

## Scope

1. **Auto-Unlock Countdown (Failsafe Layer 3)**:
   - Default `60`-second countdown starts automatically whenever a Cleaning Session begins.
   - HUD displays tabular monospaced countdown (`00:59`) with two clickable controls:
     - `Add 60s` (`+60s` per click)
     - `No Limit` toggle (disables countdown for the current session; resets back to 60s default on the next session for safety).
   - When the timer reaches `00:00`, CleanupMac automatically ends the Cleaning Session and restores keyboard input.
2. **Failsafe Layer 1 & Layer 2 Integration in Cleaning Session**:
   - `Esc` 5x rapid tap works identically in Cleaning Session (evaluated before swallowing) and displays brief feedback when triggered.
   - Crimson-accented **Force Unlock** button in the Floating HUD and **Force Unlock / Quit CleanupMac** in the Menu Bar terminate the Cleaning Session on a single click.
3. **Visual & Accessibility Polish**:
   - Verify Light Mode and Dark Mode contrast (>= 4.5:1 normal text, >= 3:1 large text and controls).
   - Verify `@Environment(\.accessibilityReduceMotion)` switches progress/state animations to non-motion updates.
   - Verify VoiceOver `.accessibilityLabel` and `.accessibilityHidden(true)` on decorative icons.
   - Run full `/anti-slop` Delivery Gate (Blocks 1 to 4) with zero FAIL items.

## Acceptance Criteria

- [ ] Cleaning Session automatically unlocks after 60 seconds if untouched.
- [ ] Clicking `Add 60s` extends the timer by 60 seconds; toggling `No Limit` pauses/removes the countdown for that session only.
- [ ] `Esc` 5x rapid tap, HUD "Force Unlock", and Menu Bar "Force Unlock" all restore keyboard input immediately during an active Cleaning Session.
- [ ] Both macOS Light Mode and Dark Mode pass visual and contrast verification.
- [ ] `/anti-slop` Delivery Gate report is 100% PASS.

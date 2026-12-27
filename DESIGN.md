# DESIGN.md: CleanupMac

> Design Read: Reading this as a native macOS Menu Bar utility and Floating HUD for Mac owners cleaning their physical keyboard, in a Precision Tactile Utility style, dial ENERGY 1 / RHYTHM 2 / MOTION 1.

## 1. Identity & Character

- **Product Name**: CleanupMac
- **Form Factor**: Standard macOS **Window** (`720×540pt`, visible in Dock & Cmd+Tab) as the primary guided experience, paired with a quick **Menu Bar** shortcut (`MenuBarExtra`) and a compact always-on-top **Floating HUD** (`NSPanel`) during active sessions.
- **Languages**: Bilingual out of the box (**Bahasa Indonesia** default + **English**), switchable instantly via the `ID | EN` segmented control in the Window header and Menu Bar popover (persisted in `UserDefaults`).
- **Visual Language**: **Precision Tactile Utility** (Minimalism & Swiss Style adapted for native macOS). Inspired by calibrated hardware status instruments: crisp typography, high-contrast semantic status colors, zero decorative fluff, and immediate physical legibility from arm's length while wiping a keyboard.
- **Anti-Slop Mode**: Mode 1 (During). Every visual token and layout decision below carries an explicit one-line purpose (R-31).

## 2. Liveliness Dials & Levers

- **Dial**: `ENERGY 1 / RHYTHM 2 / MOTION 1`
  - **ENERGY 1 (Calm)**: A safety utility must feel steady and trustworthy, never loud or flashy.
  - **RHYTHM 2 (Consistent with deliberate breaks)**: Compact structured rows inside the Menu Bar popover, contrasting with a focused, telemetry-forward focal layout in the Floating HUD.
  - **MOTION 1 (Functional feedback only)**: Motion is limited to the 2.0-second Unlock Chord progress fill and subtle state transitions (`withAnimation`), and respects `@Environment(\.accessibilityReduceMotion)` by switching to instant/opacity updates when Reduced Motion is enabled.
- **Focal Point per Surface**:
  - **Menu Bar Popover**: The primary mode action (Start Dry-Run / Start Cleaning Session) and Verification Gate checklist.
  - **Floating HUD**: The dual-key Command hold indicator (`Left ⌘` + `Right ⌘` + 2.0s radial/linear progress) so the user always knows both keys are detected and how close they are to unlocking.
- **Identity Motif**: Tactile keycap indicators (`⌘ L`, `⌘ R`, `ESC`) rendered in monospaced caps with a subtle pressed-state fill, visually echoing the physical Mac keyboard the user is touching.

## 3. Color Palette (Light & Dark Mode)

CleanupMac adapts automatically to macOS Light and Dark appearance (no forced dark mode, R-21). Active palette is limited to neutral system surfaces plus 3 functional status accents (never shown simultaneously as rainbow decoration; only the active state's accent is prominent, R-29). All foreground/background pairings target WCAG AA >= 4.5:1 for normal text and >= 3:1 for large text and UI controls (R-25).

| Token | Light Mode | Dark Mode | Purpose (R-31) |
|---|---|---|---|
| `surface.primary` | `#F8FAFC` | `#111418` | Base HUD and popover background with crisp contrast against macOS wallpaper |
| `surface.elevated` | `#FFFFFF` | `#1A1F26` | Keycap indicators and telemetry inset cards to separate live data from chrome |
| `border.subtle` | `#D8DEE6` | `#2C3440` | 1pt structural hairline separating sections without heavy drop shadows |
| `text.primary` | `#0F172A` | `#F1F5F9` | High-legibility labels and status titles (>= 13:1 contrast) |
| `text.secondary` | `#475569` | `#94A3B8` | Supporting hints and keycode metadata (>= 5.5:1 contrast) |
| `status.dryRun` (Amber) | `#B45309` (text) / `#FEF3C7` (tint) | `#F59E0B` (accent) / `#2B2110` (tint) | Signals observe-only diagnostic mode (safe, keyboard NOT locked) |
| `status.cleaning` (Teal/Emerald) | `#047857` (text) / `#D1FAE5` (tint) | `#10B981` (accent) / `#0F2922` (tint) | Signals active Cleaning Session (keyboard safely locked) |
| `status.failsafe` (Crimson) | `#B91C1C` (text) / `#FEE2E2` (tint) | `#EF4444` (accent) / `#2D1418` (tint) | Reserved strictly for Permission Missing errors and Force Unlock / Quit controls |

- **Glassmorphism Cap (R-10)**: Standard macOS native material (`NSVisualEffectView` / `.regularMaterial`) may be used on the Floating HUD backdrop only (1 element max), backed by a high-opacity tint so text contrast never drops below 4.5:1 over bright wallpapers.
- **Shadows (R-12)**: Only the Floating HUD window uses standard macOS window elevation; inner cards use 1pt borders instead of floating shadows.
- **No Glow / No Gradient Slop (R-01, R-13)**: Flat, instrument-grade solid fills and crisp borders only.

## 4. Typography

- **Primary UI Font**: System **SF Pro** (`Font.system(...)`). Reason: matches native macOS Menu Bar chrome and guarantees crisp subpixel rendering at small utility sizes.
- **Telemetry & Keycap Font**: System **SF Mono** (`Font.system(..., design: .monospaced)`), used strictly for keycap labels (`⌘ L`, `⌘ R`), raw keycode readouts in Dry-Run Mode, and the 2.0s / 60s countdown timers. Reason: tabular monospaced figures (`monospacedDigit()`) prevent horizontal jitter while timers and keycodes update in real time.
- **Type Scale**:
  - HUD Status Title: 15pt Semibold (SF Pro)
  - Body / Action Label: 13pt Medium (SF Pro)
  - Secondary Hint: 11pt Regular (SF Pro)
  - Telemetry / Timer / Keycap: 12pt Semibold (SF Mono, tabular digits)

## 5. Iconography & Assets

- **Icon Family**: Native **SF Symbols** exclusively (no emojis as UI icons, no third-party raster PNGs).
  - Menu Bar Idle: `keyboard`
  - Dry-Run Active: `waveform.path.ecg` or `stethoscope` (signals live diagnostic observation)
  - Cleaning Session Active: `lock.fill` or `hand.raised.fill` (signals input blocked)
  - Failsafe / Emergency: `exclamationmark.triangle.fill`
  - Permission Check Pass/Fail: `checkmark.circle.fill` / `xmark.circle.fill`
- **App Icon**: Placeholder `[APP ICON]` using clean SF Symbol vector composition until a custom icon is explicitly designed (R-23).
- **Accessibility**: Every icon-only control carries `.accessibilityLabel(...)`; decorative icons beside visible text are hidden from VoiceOver (`.accessibilityHidden(true)`).

## 6. Surface Architecture & Layout

Spacing follows an 8pt base rhythm (4pt tight keycap gaps, 8pt element gaps, 12pt inner card padding, 16pt outer panel margins).

### A. Menu Bar Popover (Width: 300pt)
1. **Header Strip**: App name (`CleanupMac`) + current state badge (Idle / Dry-Run / Cleaning).
2. **Verification Gate Panel** (shown when not yet verified or permission missing):
   - Row 1: Accessibility Permission status + direct button "Open System Settings" if missing.
   - Row 2: Unlock Chord Check (`Hold Left ⌘ + Right ⌘ for 2.0s in Dry-Run`).
3. **Primary Actions**:
   - "Start Dry-Run Test" (always available once permission is granted).
   - "Start Cleaning Session" (disabled with clear inline reason until Verification Gate passes).
4. **Footer Strip**: Failsafe reminder (`Esc 5x to force unlock`) + "Quit CleanupMac" button.

### B. Floating HUD (Width: 340pt, Compact Non-Activating Panel)
Positioned at top-center of the active display so it stays readable while looking down at the keyboard.
1. **Status Header**: Active mode label (`DRY-RUN DIAGNOSTIC` in Amber, or `KEYBOARD LOCKED` in Teal) + remaining Auto-Unlock Timer in Cleaning Session (`00:58`, with `+60s` and `No Limit` toggle buttons).
2. **Tactile Unlock Chord Visualizer (Focal Point)**:
   - Side-by-side keycaps `⌘ L` and `⌘ R` that light up independently the instant each key is pressed.
   - 2.0-second linear progress bar beneath them that fills smoothly only while BOTH keys are held together, resetting cleanly if either is released early.
3. **Live Telemetry Row (Dry-Run Mode only)**:
   - Shows the last observed event (e.g., `keyDown · keyCode 55 (Left ⌘)` or `mediaKey · Volume Up`) and `Esc` failsafe counter (`Esc taps: 0/5`), proving the event tap works without blocking input.
4. **Failsafe Action Bar**:
   - Single clear clickable button: "Stop Dry-Run" (in Dry-Run) or "Force Unlock" (in Cleaning Session, Crimson tint), plus a secondary "Quit App" trigger.

## 7. Required UI States (R-27)

Every view handles all operational states explicitly:
- **Permission Missing (Error State)**: Clear explanation of why Accessibility permission is required, a direct button to open `x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility`, and a "Re-check Permission" button.
- **Idle / Unverified (Empty State)**: Verification Gate checklist explains the 2-step path (Grant Permission, then Test Unlock Chord in Dry-Run) before Cleaning Session unlocks.
- **Dry-Run Active (Diagnostic State)**: Keyboard remains 100% usable; HUD shows live key events, independent `⌘ L` / `⌘ R` highlights, 2.0s hold progress, and `Esc` 5x counter. Completing one 2.0s hold marks the Verification Gate as Passed with visible confirmation.
- **Cleaning Session Active (Locked State)**: Keyboard and media keys are discarded; HUD shows Teal status, active countdown timer (default 60s), Unlock Chord progress, and clickable Force Unlock button.
- **Event Tap Interrupted (Runtime Error State)**: If macOS disables the tap or `CGEvent.tapCreate` fails mid-session, CleanupMac immediately releases the lock and displays an actionable error banner with a retry button.

## 8. Copywriting Rules (R-02, R-15, R-16)

- No em dashes (`—`) anywhere in UI strings.
- No generic CTAs ("Get Started", "Learn More") and no marketing buzzwords.
- Every button names the exact action it performs: "Start Dry-Run Test", "Start Cleaning Session", "Force Unlock", "Open System Settings", "Add 60s", "Quit CleanupMac".

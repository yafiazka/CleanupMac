# CleanupMac

A clean, minimalist native macOS utility that temporarily locks your keyboard and media keys so you can physically wipe and clean your Mac keyboard without triggering accidental input.

Supports **Apple Silicon (M1 / M2 / M3 / M4+)** and **Intel Macs** via a single **Universal Binary** (macOS 13.0+), with instant **Bahasa Indonesia** and **English** language switching.

## Download

Download the latest Universal macOS release from [GitHub Releases](https://github.com/yafiazka/CleanupMac/releases/latest):

- **`CleanupMac-vX.Y.Z-universal.dmg`** (recommended: drag `CleanupMac.app` into `Applications`)
- **`CleanupMac-vX.Y.Z-universal.zip`** (unzip and move `CleanupMac.app` to `Applications`)

### First-Launch Note (Unsigned / Ad-Hoc Open-Source Build)

Because CleanupMac is distributed as a free open-source build without a paid Apple Developer notarization certificate, macOS Gatekeeper may show **"CleanupMac" Not Opened** on first launch. To open it:

1. Move `CleanupMac.app` into `/Applications`.
2. Run this once in **Terminal** (clears only the browser download quarantine flag on `CleanupMac.app`):
   ```bash
   xattr -cr /Applications/CleanupMac.app
   ```
3. Launch **CleanupMac** from **Applications** or Spotlight.
4. Grant **Accessibility** permission when prompted (click the `?` **Permission Guide** button inside the app for step-by-step instructions, including macOS 27's *Override System Protections* dialog).

## Features

- **Full Keyboard & Media Key Lock**: Intercepts keyboard and media/function keys (volume, brightness, play/pause) while keeping trackpad and mouse input 100% active. *(Note: the hardware Power / Touch ID button cannot be disabled by software.)*
- **Unlock Chord**: Hold **Left Command (`⌘ L`) + Right Command (`⌘ R`)** together for **2.0 seconds** to unlock.
- **Three-Layer Failsafe Exit**:
  1. Press **`Esc` 5 times rapidly** to force unlock.
  2. Click **Unlock Now** in the Floating HUD, main window, or Menu Bar.
  3. **60-second auto-unlock countdown** by default (extendable in `+60s` steps or toggled to `No Limit` for the current session).
- **Safe Test Mode (Dry-Run)**: Observe and verify your Left/Right Command keys without locking input.
- **Lifecycle Safety**: Automatically unlocks and stops monitoring if your Mac goes to sleep, locks its screen, or switches user sessions.
- **Bilingual UI**: Switch instantly between **ID** (Bahasa Indonesia) and **EN** (English).
- **100% Offline & Private**: Zero network calls, zero log files, and never reads typed characters.

## Build from Source

Requires macOS 13+ with Xcode / Swift toolchain installed.

```bash
# Run unit tests
swift test

# Build local debug .app
./scripts/build-app.sh

# Build Universal Binary (Apple Silicon + Intel) + DMG + ZIP
./scripts/build-app.sh --universal --version 1.0.0
```

## Documentation

- [GLOSSARY.md](GLOSSARY.md): Canonical domain terminology.
- [DESIGN.md](DESIGN.md): Visual direction, Light/Dark color tokens, typography, and UI states.
- [ADR-0001](docs/adr/0001-cgeventtap-with-dry-run-verification-gate.md): Why `CGEventTap` and Dry-Run verification are used.
- [ADR-0002](docs/adr/0002-three-layer-failsafe-and-pointer-passthrough.md): Why trackpad input stays active alongside a three-layer Failsafe Exit.
- [Testing Scratchpad](docs/scratch/00-testing-scratchpad.md): Manual verification checklist (`T-01` to `T-10`).

## License

[MIT](LICENSE)

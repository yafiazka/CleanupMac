# Issue #4: Packaging (.app Bundle), GitHub Actions CI, and Release Setup

- **Labels**: `milestone:2-release`, `type:chore`, `priority:medium`
- **Milestone**: Milestone 2: Packaging & GitHub Release
- **Depends On**: Issue #3

## Goal

Prepare **CleanupMac** for clean distribution and continuous verification on GitHub.

## Scope

1. **Repeatable `.app` Bundle & Signing Script**:
   - Finalize `scripts/build-app.sh` with release configuration (`swift build -c release`), `Info.plist` metadata (`CFBundleIdentifier`, `CFBundleShortVersionString`, `LSUIElement = true`), and ad-hoc / local identity signing.
   - Document clearly in `README.md` how to grant macOS Accessibility permission once and how to re-authorize if rebuilt with a new ad-hoc signature.
2. **GitHub Actions CI (`.github/workflows/ci.yml`)**:
   - Run `swift build` and `swift test` on `macos-15` (or latest Apple Silicon macOS runner) on every push and pull request.
3. **Repository Hygiene**:
   - Add `LICENSE` (user's choice, e.g., MIT).
   - Update `README.md` with build, run, Dry-Run testing, and troubleshooting instructions (replacing the pre-implementation status banner).

## Acceptance Criteria

- [ ] `./scripts/build-app.sh --release` builds a self-contained `build/CleanupMac.app` that launches cleanly via `open build/CleanupMac.app`.
- [ ] GitHub Actions workflow runs green on `main` and pull requests.
- [ ] `README.md` accurately reflects the implemented app with zero fabricated claims or broken links.

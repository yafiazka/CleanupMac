import AppKit
import CleanupMacCore
import SwiftUI

struct MainWindowView: View {
    @ObservedObject var state: AppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showPermissionTutorial = false

    private var s: LocalizedStrings { state.strings }

    var body: some View {
        VStack(spacing: 0) {
            headerBar
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)

            Divider()
                .overlay(Palette.borderSubtle)

            Group {
                if !state.isAccessibilityTrusted {
                    permissionView
                } else {
                    mainControlView
                }
            }
            .padding(24)

            if let errorMessage = state.localizedErrorMessage {
                errorBanner(errorMessage)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
            }

            Divider()
                .overlay(Palette.borderSubtle)

            footerBar
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
        }
        .frame(width: 480)
        .fixedSize(horizontal: true, vertical: true)
        .background(Palette.surfacePrimary)
        .sheet(isPresented: $showPermissionTutorial) {
            PermissionTutorialSheet(state: state)
        }
    }

    // MARK: - Header
    private var headerBar: some View {
        HStack(spacing: 12) {
            appLogoView

            VStack(alignment: .leading, spacing: 1) {
                Text("CleanupMac")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Palette.textPrimary)
                Text(s.appTagline)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(Palette.textSecondary)
            }

            Spacer()

            Button {
                showPermissionTutorial = true
            } label: {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.textSecondary)
            }
            .buttonStyle(.plain)
            .help(s.btnPermissionGuide)
            .accessibilityLabel(s.btnPermissionGuide)

            Picker("", selection: $state.language) {
                ForEach(AppLanguage.allCases) { lang in
                    Text(lang.shortLabel).tag(lang)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 82)
            .accessibilityLabel("Language selector")
        }
    }

    @ViewBuilder
    private var appLogoView: some View {
        if let url = Bundle.main.url(forResource: "AppLogo", withExtension: "png"),
           let nsImage = NSImage(contentsOf: url) {
            Image(nsImage: nsImage)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(width: 36, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityHidden(true)
        } else {
            Image(systemName: state.menuBarSymbolName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(statusAccent)
                .frame(width: 36, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(statusTint)
                )
                .accessibilityHidden(true)
        }
    }

    // MARK: - Permission View (only shown when Accessibility is not granted)
    private var permissionView: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.raised.circle")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Palette.dryRunAccent)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text(s.permissionTitle)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.textPrimary)
                Text(s.permissionBody)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Palette.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)

            HStack(spacing: 10) {
                Button {
                    state.openAccessibilitySettings()
                } label: {
                    Text(s.btnOpenSettings)
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.dryRunAccent)

                Button {
                    state.refreshPermission()
                } label: {
                    Text(s.btnRecheck)
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
            }
            .padding(.top, 4)

            Button {
                showPermissionTutorial = true
            } label: {
                Label(s.btnPermissionGuide, systemImage: "info.circle")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Palette.dryRunAccent)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Main Minimalist Control View
    private var mainControlView: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text(mainTitle)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Palette.textPrimary)

                Text(mainBody)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Palette.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Keycap pair + unlock progress
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    keycapView(label: "⌘ L", caption: s.leftCmd, isActive: state.leftCommandDown)
                    keycapView(label: "⌘ R", caption: s.rightCmd, isActive: state.rightCommandDown)
                }

                VStack(spacing: 6) {
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(Palette.surfaceElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                                )

                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(statusAccent)
                                .frame(width: max(0, proxy.size.width * state.chordProgress))
                                .animation(reduceMotion ? nil : .linear(duration: 0.05), value: state.chordProgress)
                        }
                    }
                    .frame(height: 6)

                    HStack {
                        Text(state.leftCommandDown && state.rightCommandDown ? s.holdingNow : s.holdHint)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                        Spacer()
                        Text("\(Int((state.chordProgress * 100).rounded()))%")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(Palette.textSecondary)
                    }
                }
            }

            // Cleaning Timer Bar (only when locked)
            if state.mode == .cleaning {
                HStack(spacing: 8) {
                    Text("\(s.autoUnlockLabel):")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Palette.textSecondary)
                    Text(state.formattedRemainingTime)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(Palette.textPrimary)

                    Spacer()

                    Button(s.btnAdd60s) {
                        state.extendTimer()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button(state.isUnlimitedTimer ? s.btnAutoTimer : s.btnNoLimit) {
                        state.toggleUnlimitedTimer()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Palette.surfaceElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                )
            }

            // Primary Actions
            VStack(spacing: 10) {
                if state.mode == .cleaning {
                    Button {
                        state.stopSession(note: .unlocked)
                    } label: {
                        Text(s.btnUnlockNow)
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.failsafeAccent)
                } else if state.mode == .dryRun {
                    Button {
                        state.stopSession()
                    } label: {
                        Text(s.btnStopTest)
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.dryRunAccent)
                } else {
                    Button {
                        state.startCleaning()
                    } label: {
                        Label(s.btnLockKeyboard, systemImage: "lock.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.verifiedAccent)

                    Button {
                        state.startDryRun()
                    } label: {
                        Text(s.btnStartTest)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Quiet status / telemetry line
            if state.mode == .dryRun, let telemetry = state.lastTelemetry {
                Text("\(s.lastEventPrefix): \(telemetry.summary)  •  Esc \(state.escapeTapCount)/\(KeyboardConstants.failsafeEscapeTaps)")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(Palette.textSecondary)
                    .lineLimit(1)
            } else if let note = state.localizedStatusMessage {
                Text(note)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Palette.verifiedAccent)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func keycapView(label: String, caption: String, isActive: Bool) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                .foregroundStyle(isActive ? statusAccent : Palette.textPrimary)
            Text(caption)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isActive ? statusTint : Palette.surfaceElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isActive ? statusAccent : Palette.borderSubtle, lineWidth: isActive ? 1.5 : 1)
        )
        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: isActive)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption)
        .accessibilityValue(isActive ? "Pressed" : "Released")
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Palette.failsafeAccent)
                .accessibilityHidden(true)
            Text(message)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.failsafeAccent)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Palette.failsafeTint)
        )
    }

    private var footerBar: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.verifiedAccent)
                    .accessibilityHidden(true)
                Text(s.footerSafety)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(Palette.textSecondary)
            }

            Spacer()

            Button(s.btnQuit) {
                state.quitApp()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    private var mainTitle: String {
        switch state.mode {
        case .cleaning: return s.lockedTitle
        case .dryRun: return s.testingTitle
        default: return s.readyTitle
        }
    }

    private var mainBody: String {
        switch state.mode {
        case .cleaning: return s.lockedBody
        case .dryRun: return s.testingBody
        default: return s.readyBody
        }
    }

    private var statusAccent: Color {
        switch state.mode {
        case .cleaning: return Palette.verifiedAccent
        case .dryRun: return Palette.dryRunAccent
        case .error: return Palette.failsafeAccent
        case .idle: return isReady ? Palette.verifiedAccent : Palette.dryRunAccent
        }
    }

    private var statusTint: Color {
        switch state.mode {
        case .cleaning: return Palette.verifiedTint
        case .dryRun: return Palette.dryRunTint
        case .error: return Palette.failsafeTint
        case .idle: return isReady ? Palette.verifiedTint : Palette.dryRunTint
        }
    }

    private var isReady: Bool {
        state.isAccessibilityTrusted
    }
}

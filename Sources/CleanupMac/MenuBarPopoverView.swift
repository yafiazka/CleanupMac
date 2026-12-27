import CleanupMacCore
import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var state: AppState
    @Environment(\.openWindow) private var openWindow

    private var s: LocalizedStrings { state.strings }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("CleanupMac")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.textPrimary)
                Spacer()
                Text(state.modeLabel)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(statusTint)
                    )
            }

            if state.mode == .cleaning {
                Button {
                    state.stopSession(note: .unlocked)
                } label: {
                    Text(s.btnUnlockNow)
                        .font(.system(size: 13, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.failsafeAccent)
            } else if state.mode == .dryRun {
                Button {
                    state.stopSession()
                } label: {
                    Text(s.btnStopTest)
                        .font(.system(size: 13, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.dryRunAccent)
            } else if state.isAccessibilityTrusted {
                Button {
                    state.startCleaning()
                } label: {
                    Label(s.btnLockKeyboard, systemImage: "lock.fill")
                        .font(.system(size: 13, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.verifiedAccent)
            }

            Button {
                openWindow(id: CleanupMacApp.mainWindowID)
                NSApplication.shared.activate(ignoringOtherApps: true)
            } label: {
                Text(s.btnOpenWindow)
                    .font(.system(size: 12, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 3)
            }
            .buttonStyle(.bordered)

            Divider()

            HStack {
                Picker("", selection: $state.language) {
                    ForEach(AppLanguage.allCases) { lang in
                        Text(lang.shortLabel).tag(lang)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 72)

                Spacer()

                Button(s.btnQuit) {
                    state.quitApp()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(14)
        .frame(width: 240)
        .background(Palette.surfacePrimary)
    }

    private var statusColor: Color {
        switch state.mode {
        case .cleaning: return Palette.verifiedAccent
        case .dryRun: return Palette.dryRunAccent
        case .error: return Palette.failsafeAccent
        case .idle: return state.isAccessibilityTrusted ? Palette.verifiedAccent : Palette.dryRunAccent
        }
    }

    private var statusTint: Color {
        switch state.mode {
        case .cleaning: return Palette.verifiedTint
        case .dryRun: return Palette.dryRunTint
        case .error: return Palette.failsafeTint
        case .idle: return state.isAccessibilityTrusted ? Palette.verifiedTint : Palette.dryRunTint
        }
    }
}

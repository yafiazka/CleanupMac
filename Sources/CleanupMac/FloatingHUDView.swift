import CleanupMacCore
import SwiftUI

struct FloatingHUDView: View {
    @ObservedObject var state: AppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var s: LocalizedStrings { state.strings }
    private var isLocked: Bool { state.mode == .cleaning }
    private var accent: Color { isLocked ? Palette.verifiedAccent : Palette.dryRunAccent }
    private var tint: Color { isLocked ? Palette.verifiedTint : Palette.dryRunTint }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(accent)
                    .frame(width: 8, height: 8)
                    .accessibilityHidden(true)

                Text(isLocked ? s.statusLocked.uppercased() : s.statusTesting.uppercased())
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(accent)

                Spacer()

                if isLocked {
                    Text(state.formattedRemainingTime)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(Palette.textPrimary)
                } else {
                    Text("Esc \(state.escapeTapCount)/\(KeyboardConstants.failsafeEscapeTaps)")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(state.escapeTapCount > 0 ? Palette.failsafeAccent : Palette.textSecondary)
                }
            }

            HStack(spacing: 8) {
                keycapView(label: "⌘ L", caption: s.leftCmd, isActive: state.leftCommandDown)
                keycapView(label: "⌘ R", caption: s.rightCmd, isActive: state.rightCommandDown)
            }

            VStack(spacing: 5) {
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(Palette.surfaceElevated)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                            )

                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(accent)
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
                        .foregroundStyle(Palette.textPrimary)
                }
            }

            HStack(spacing: 8) {
                if isLocked {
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

                Spacer()

                Button {
                    state.stopSession(note: isLocked ? .unlocked : nil)
                } label: {
                    Text(isLocked ? s.btnUnlockNow : s.btnStopTest)
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                }
                .buttonStyle(.borderedProminent)
                .tint(isLocked ? Palette.failsafeAccent : Palette.dryRunAccent)
            }
        }
        .padding(16)
        .frame(width: 320)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Palette.surfacePrimary.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Palette.borderSubtle, lineWidth: 1)
        )
    }

    private func keycapView(label: String, caption: String, isActive: Bool) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundStyle(isActive ? accent : Palette.textPrimary)
            Text(caption)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isActive ? tint : Palette.surfaceElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isActive ? accent : Palette.borderSubtle, lineWidth: isActive ? 1.5 : 1)
        )
        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: isActive)
    }
}

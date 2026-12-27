import CleanupMacCore
import SwiftUI

struct PermissionTutorialSheet: View {
    @ObservedObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    private var s: LocalizedStrings { state.strings }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "hand.raised.shield.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Palette.dryRunAccent)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Palette.dryRunTint)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(s.tutorialTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Palette.textPrimary)
                    Text(s.tutorialSubtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                tutorialRow(number: "1", title: s.tutorialStep1Title, detail: s.tutorialStep1Body)
                tutorialRow(number: "2", title: s.tutorialStep2Title, detail: s.tutorialStep2Body)
                tutorialRow(number: "3", title: s.tutorialStep3Title, detail: s.tutorialStep3Body, highlight: true)
                tutorialRow(number: "4", title: s.tutorialStep4Title, detail: s.tutorialStep4Body)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Palette.surfaceElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Palette.borderSubtle, lineWidth: 1)
            )

            HStack(spacing: 8) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.verifiedAccent)
                    .accessibilityHidden(true)
                Text(s.tutorialPrivacyNote)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                Button(s.btnClose) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                .buttonStyle(.bordered)

                Spacer()

                Button {
                    state.openAccessibilitySettings()
                } label: {
                    Text(s.btnOpenSettings)
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.dryRunAccent)
            }
        }
        .padding(22)
        .frame(width: 440)
        .background(Palette.surfacePrimary)
    }

    private func tutorialRow(
        number: String,
        title: String,
        detail: String,
        highlight: Bool = false
    ) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(number)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(highlight ? Palette.dryRunAccent : Palette.textPrimary)
                .frame(width: 22, height: 22)
                .background(
                    Circle()
                        .fill(highlight ? Palette.dryRunTint : Palette.surfacePrimary)
                )
                .overlay(
                    Circle()
                        .strokeBorder(highlight ? Palette.dryRunAccent : Palette.borderSubtle, lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.textPrimary)
                Text(detail)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

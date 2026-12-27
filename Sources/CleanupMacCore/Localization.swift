import Foundation

public enum AppLanguage: String, CaseIterable, Sendable, Identifiable {
    case id
    case en

    public var id: String { rawValue }

    public var shortLabel: String {
        switch self {
        case .id: return "ID"
        case .en: return "EN"
        }
    }
}

public struct LocalizedStrings: Sendable {
    public let language: AppLanguage

    public init(language: AppLanguage) {
        self.language = language
    }

    private func t(_ id: String, _ en: String) -> String {
        language == .id ? id : en
    }

    // MARK: - General
    public var appTagline: String {
        t("Bersihkan keyboard Mac dengan aman.", "Clean your Mac keyboard safely.")
    }

    // MARK: - Status Labels
    public var statusPermissionNeeded: String {
        t("Butuh Izin", "Permission Needed")
    }

    public var statusReady: String {
        t("Siap", "Ready")
    }

    public var statusTesting: String {
        t("Mode Tes", "Test Mode")
    }

    public var statusLocked: String {
        t("Terkunci", "Locked")
    }

    public var statusError: String {
        t("Error", "Error")
    }

    // MARK: - Permission Screen (only shown when needed)
    public var permissionTitle: String {
        t("Izinkan Akses Keyboard", "Allow Keyboard Access")
    }

    public var permissionBody: String {
        t(
            "macOS memerlukan izin Aksesibilitas agar CleanupMac dapat mengunci tombol saat Anda membersihkan keyboard.",
            "macOS requires Accessibility permission so CleanupMac can lock keys while you clean your keyboard."
        )
    }

    public var btnOpenSettings: String {
        t("Buka Pengaturan", "Open Settings")
    }

    public var btnRecheck: String {
        t("Cek Ulang", "Check Again")
    }

    // MARK: - Main Ready / Active States
    public var readyTitle: String {
        t("Siap Membersihkan", "Ready to Clean")
    }

    public var readyBody: String {
        t(
            "Trackpad tetap aktif. Tahan kedua tombol Command selama 2 detik untuk membuka kunci.",
            "Trackpad stays active. Hold both Command keys for 2 seconds to unlock."
        )
    }

    public var lockedTitle: String {
        t("Keyboard Terkunci", "Keyboard Locked")
    }

    public var lockedBody: String {
        t(
            "Aman untuk dilap. Tombol Power / Touch ID tidak dapat dikunci oleh sistem.",
            "Safe to wipe. The Power / Touch ID button cannot be locked by software."
        )
    }

    public var testingTitle: String {
        t("Mode Tes (Tidak Dikunci)", "Test Mode (Unlocked)")
    }

    public var testingBody: String {
        t(
            "Keyboard tetap normal. Uji tahan Command Kiri + Kanan selama 2 detik.",
            "Keyboard stays normal. Test holding Left + Right Command for 2 seconds."
        )
    }

    // MARK: - Keycaps & Progress
    public var leftCmd: String { t("Kiri", "Left") }
    public var rightCmd: String { t("Kanan", "Right") }

    public var holdHint: String {
        t("Tahan ⌘ Kiri + ⌘ Kanan (2 dtk)", "Hold Left ⌘ + Right ⌘ (2s)")
    }

    public var holdingNow: String {
        t("Terus tahan...", "Keep holding...")
    }

    public var unlockSuccess: String {
        t("Keyboard dibuka kembali.", "Keyboard unlocked.")
    }

    public var testVerified: String {
        t("Deteksi Command terverifikasi.", "Command detection verified.")
    }

    // MARK: - Actions
    public var btnLockKeyboard: String {
        t("Kunci Keyboard", "Lock Keyboard")
    }

    public var btnUnlockNow: String {
        t("Buka Kunci", "Unlock Now")
    }

    public var btnStartTest: String {
        t("Mode Tes", "Test Mode")
    }

    public var btnStopTest: String {
        t("Hentikan Tes", "Stop Test")
    }

    public var btnAdd60s: String {
        t("+60 dtk", "+60s")
    }

    public var btnNoLimit: String {
        t("Tanpa Batas", "No Limit")
    }

    public var btnAutoTimer: String {
        t("Timer", "Timer")
    }

    public var btnOpenWindow: String {
        t("Buka CleanupMac", "Open CleanupMac")
    }

    public var btnQuit: String {
        t("Keluar", "Quit")
    }

    // MARK: - Timer & Footer
    public var autoUnlockLabel: String {
        t("Buka otomatis", "Auto-unlock")
    }

    public var unlimitedLabel: String {
        t("Tanpa batas", "No limit")
    }

    public var footerSafety: String {
        t(
            "100% offline • Esc 5x buka paksa",
            "100% offline • Esc 5x force unlock"
        )
    }

    public var lastEventPrefix: String {
        t("Terakhir", "Last")
    }

    // MARK: - Status & Errors
    public var statusTimeoutUnlocked: String {
        t("Waktu habis. Keyboard dibuka otomatis.", "Timer ended. Keyboard unlocked automatically.")
    }

    public var statusEscUnlocked: String {
        t("Darurat Esc 5x aktif. Keyboard normal kembali.", "Emergency Esc 5x triggered. Keyboard restored.")
    }

    public var statusStoppedForSleep: String {
        t("Dihentikan otomatis karena Mac sleep.", "Auto-stopped because your Mac went to sleep.")
    }

    public var statusStoppedForResign: String {
        t("Dihentikan otomatis karena sesi berpindah.", "Auto-stopped because the user session changed.")
    }

    public var errorPermissionDenied: String {
        t(
            "Izin Aksesibilitas belum aktif.",
            "Accessibility permission is not enabled yet."
        )
    }

    public var errorTapCreationFailed: String {
        t(
            "Gagal memantau keyboard. Hapus & tambahkan ulang CleanupMac di Pengaturan Aksesibilitas.",
            "Could not monitor keyboard. Remove and re-add CleanupMac in Accessibility Settings."
        )
    }

    // MARK: - Permission Tutorial Dialog
    public var btnPermissionGuide: String {
        t("Panduan Izin", "Permission Guide")
    }

    public var btnClose: String {
        t("Tutup", "Close")
    }

    public var tutorialTitle: String {
        t("Cara Memberi Izin Aksesibilitas", "How to Grant Accessibility Access")
    }

    public var tutorialSubtitle: String {
        t(
            "Ikuti 4 langkah singkat ini agar CleanupMac bisa mengunci keyboard di seluruh sistem.",
            "Follow these 4 short steps so CleanupMac can lock your keyboard system-wide."
        )
    }

    public var tutorialStep1Title: String {
        t("Buka Pengaturan Sistem", "Open System Settings")
    }

    public var tutorialStep1Body: String {
        t(
            "Klik tombol Buka Pengaturan untuk menuju Privacy & Security > Accessibility.",
            "Click Open Settings to jump straight to Privacy & Security > Accessibility."
        )
    }

    public var tutorialStep2Title: String {
        t("Aktifkan CleanupMac", "Turn on CleanupMac")
    }

    public var tutorialStep2Body: String {
        t(
            "Nyalakan toggle CleanupMac. Jika belum ada di daftar, klik tombol (+) lalu pilih build/CleanupMac.app.",
            "Enable the CleanupMac toggle. If it is not listed yet, click (+) and select build/CleanupMac.app."
        )
    }

    public var tutorialStep3Title: String {
        t("Saat muncul dialog macOS 27", "When macOS 27 asks for confirmation")
    }

    public var tutorialStep3Body: String {
        t(
            "Pilih \"Override System Protections\" agar semua tombol & media terkunci. Pilihan \"Choose Apps\" hanya mengunci aplikasi yang Anda centang saja.",
            "Choose \"Override System Protections\" so all keys and media controls stay locked. \"Choose Apps\" only locks the specific apps you select."
        )
    }

    public var tutorialStep4Title: String {
        t("Konfirmasi & Cek Ulang", "Confirm & Check Again")
    }

    public var tutorialStep4Body: String {
        t(
            "Klik OK pada tiap baris peringatan sistem, lalu kembali ke CleanupMac dan klik Cek Ulang.",
            "Click OK on each system warning row, then return to CleanupMac and click Check Again."
        )
    }

    public var tutorialPrivacyNote: String {
        t(
            "CleanupMac bekerja 100% offline, tidak membaca teks yang diketik, dan tidak menyimpan file log.",
            "CleanupMac runs 100% offline, never reads typed text, and saves zero log files."
        )
    }
}

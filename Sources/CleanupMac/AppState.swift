import AppKit
import CleanupMacCore
import Combine
import Foundation

@MainActor
final class AppState: ObservableObject {
    private static let languageDefaultsKey = "cleanupmac.language"

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Self.languageDefaultsKey)
        }
    }

    @Published private(set) var mode: AppMode = .idle
    @Published private(set) var isAccessibilityTrusted: Bool = false

    @Published private(set) var leftCommandDown: Bool = false
    @Published private(set) var rightCommandDown: Bool = false
    @Published private(set) var chordProgress: Double = 0.0

    @Published private(set) var escapeTapCount: Int = 0
    @Published private(set) var lastTelemetry: TelemetryEvent?
    @Published private(set) var errorKind: EventTapError?
    @Published private(set) var statusKind: StatusNote?

    // Auto-unlock countdown (Failsafe Layer 3)
    @Published private(set) var remainingSeconds: Int = KeyboardConstants.defaultCleaningDurationSeconds
    @Published private(set) var isUnlimitedTimer: Bool = false

    enum StatusNote: Equatable {
        case unlocked
        case testVerified
        case timeoutUnlocked
        case escUnlocked
        case systemSleep
        case sessionResigned
        case permissionRevoked
    }

    var strings: LocalizedStrings {
        LocalizedStrings(language: language)
    }

    var isSessionActive: Bool {
        mode == .cleaning || mode == .dryRun
    }

    var formattedRemainingTime: String {
        isUnlimitedTimer ? strings.unlimitedLabel : KeyEventFormatter.formatCountdown(seconds: remainingSeconds)
    }

    private var chordDetector = UnlockChordDetector()
    private var escapeDetector = EscapeFailsafeDetector()
    private var eventTapService: EventTapService?
    private var hudController: FloatingHUDController?
    private var holdTimer: Timer?
    private var countdownTimer: Timer?
    private var permissionTimer: Timer?
    private var lifecycleObservers: [NSObjectProtocol] = []

    init() {
        let savedRaw = UserDefaults.standard.string(forKey: Self.languageDefaultsKey)
        self.language = AppLanguage(rawValue: savedRaw ?? "") ?? .id

        eventTapService = EventTapService { [weak self] observed in
            Task { @MainActor [weak self] in
                self?.processObservedEvent(observed)
            }
        }
        refreshPermission()
        startPermissionWatcher()
        registerLifecycleSafetyObservers()
    }

    deinit {
        holdTimer?.invalidate()
        countdownTimer?.invalidate()
        permissionTimer?.invalidate()
        eventTapService?.stop()
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        for observer in lifecycleObservers {
            workspaceCenter.removeObserver(observer)
            NotificationCenter.default.removeObserver(observer)
        }
    }

    var modeLabel: String {
        switch mode {
        case .idle:
            return isAccessibilityTrusted ? strings.statusReady : strings.statusPermissionNeeded
        case .dryRun:
            return strings.statusTesting
        case .cleaning:
            return strings.statusLocked
        case .error:
            return strings.statusError
        }
    }

    var menuBarSymbolName: String {
        switch mode {
        case .idle:
            return isAccessibilityTrusted ? "keyboard" : "exclamationmark.triangle"
        case .dryRun:
            return "waveform.path.ecg"
        case .cleaning:
            return "lock.fill"
        case .error:
            return "exclamationmark.triangle.fill"
        }
    }

    var localizedErrorMessage: String? {
        guard let errorKind else { return nil }
        switch errorKind {
        case .permissionDenied: return strings.errorPermissionDenied
        case .tapCreationFailed: return strings.errorTapCreationFailed
        }
    }

    var localizedStatusMessage: String? {
        guard let statusKind else { return nil }
        switch statusKind {
        case .unlocked: return strings.unlockSuccess
        case .testVerified: return strings.testVerified
        case .timeoutUnlocked: return strings.statusTimeoutUnlocked
        case .escUnlocked: return strings.statusEscUnlocked
        case .systemSleep: return strings.statusStoppedForSleep
        case .sessionResigned: return strings.statusStoppedForResign
        case .permissionRevoked: return strings.errorPermissionDenied
        }
    }

    func attachHUDController(_ controller: FloatingHUDController) {
        self.hudController = controller
    }

    func refreshPermission() {
        let trusted = AccessibilityMonitor.isTrusted()
        isAccessibilityTrusted = trusted
        if trusted && mode == .error {
            mode = .idle
            errorKind = nil
        }
    }

    func openAccessibilitySettings() {
        let trusted = AccessibilityMonitor.requestTrustPrompt()
        isAccessibilityTrusted = trusted
        if !trusted {
            AccessibilityMonitor.openSystemSettings()
        }
    }

    /// Starts the real Cleaning Session (locks keyboard & media keys; trackpad remains active).
    func startCleaning() {
        startSession(targetMode: .cleaning, blockEvents: true)
    }

    /// Starts observe-only Dry-Run Mode (keyboard stays unlocked).
    func startDryRun() {
        startSession(targetMode: .dryRun, blockEvents: false)
    }

    private func startSession(targetMode: AppMode, blockEvents: Bool) {
        refreshPermission()
        guard isAccessibilityTrusted else {
            errorKind = .permissionDenied
            mode = .error
            return
        }

        chordDetector.reset()
        escapeDetector.reset()
        leftCommandDown = false
        rightCommandDown = false
        chordProgress = 0.0
        escapeTapCount = 0
        lastTelemetry = nil
        errorKind = nil
        statusKind = nil

        // Always reset countdown to safe 60s default at the start of every Cleaning Session.
        remainingSeconds = KeyboardConstants.defaultCleaningDurationSeconds
        isUnlimitedTimer = false

        guard let service = eventTapService else { return }
        switch service.start(blockKeyboardEvents: blockEvents) {
        case .success:
            mode = targetMode
            startHoldTimer()
            if targetMode == .cleaning {
                startCountdownTimer()
            }
            hudController?.show(state: self)
        case .failure(let error):
            mode = .error
            errorKind = error
            hudController?.hide()
        }
    }

    func stopSession(note: StatusNote? = nil) {
        eventTapService?.stop()
        stopHoldTimer()
        stopCountdownTimer()
        chordDetector.reset()
        escapeDetector.reset()
        leftCommandDown = false
        rightCommandDown = false
        chordProgress = 0.0
        escapeTapCount = 0
        isUnlimitedTimer = false

        if mode != .error {
            mode = .idle
        }
        if let note {
            statusKind = note
        }
        hudController?.hide()
    }

    func extendTimer() {
        guard mode == .cleaning else { return }
        isUnlimitedTimer = false
        remainingSeconds += KeyboardConstants.extendCleaningStepSeconds
    }

    func toggleUnlimitedTimer() {
        guard mode == .cleaning else { return }
        isUnlimitedTimer.toggle()
        if !isUnlimitedTimer && remainingSeconds <= 0 {
            remainingSeconds = KeyboardConstants.defaultCleaningDurationSeconds
        }
    }

    func quitApp() {
        stopSession()
        NSApplication.shared.terminate(nil)
    }

    private func processObservedEvent(_ observed: ObservedKeyboardEvent) {
        guard isSessionActive else { return }

        if let telemetry = observed.telemetry {
            lastTelemetry = telemetry
        }

        let snapshot = chordDetector.updateModifiers(
            leftDown: observed.leftCommandDown,
            rightDown: observed.rightCommandDown,
            at: observed.timestamp
        )
        applyChordSnapshot(snapshot)

        if observed.isEscapeKeyDown {
            let result = escapeDetector.registerTap(at: observed.timestamp)
            escapeTapCount = result.count
            if result.triggered {
                stopSession(note: .escUnlocked)
                return
            }
        } else {
            escapeTapCount = escapeDetector.activeCount(at: observed.timestamp)
        }
    }

    private func startHoldTimer() {
        stopHoldTimer()
        holdTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isSessionActive else { return }
                let now = Date()
                let snapshot = self.chordDetector.evaluate(at: now)
                self.applyChordSnapshot(snapshot)
                self.escapeTapCount = self.escapeDetector.activeCount(at: now)
            }
        }
    }

    private func stopHoldTimer() {
        holdTimer?.invalidate()
        holdTimer = nil
    }

    private func startCountdownTimer() {
        stopCountdownTimer()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.mode == .cleaning, !self.isUnlimitedTimer else { return }
                if self.remainingSeconds > 1 {
                    self.remainingSeconds -= 1
                } else {
                    self.remainingSeconds = 0
                    self.stopSession(note: .timeoutUnlocked)
                }
            }
        }
    }

    private func stopCountdownTimer() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    private func startPermissionWatcher() {
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let trusted = AccessibilityMonitor.isTrusted()
                if trusted != self.isAccessibilityTrusted {
                    self.isAccessibilityTrusted = trusted
                    if !trusted && self.isSessionActive {
                        self.stopSession(note: .permissionRevoked)
                    } else if trusted && self.mode == .error {
                        self.mode = .idle
                        self.errorKind = nil
                    }
                }
            }
        }
    }

    private func applyChordSnapshot(_ snapshot: ChordSnapshot) {
        leftCommandDown = snapshot.leftCommandDown
        rightCommandDown = snapshot.rightCommandDown
        chordProgress = snapshot.progress

        if snapshot.didJustComplete {
            if mode == .cleaning {
                stopSession(note: .unlocked)
            } else if mode == .dryRun {
                statusKind = .testVerified
            }
        }
    }

    private func registerLifecycleSafetyObservers() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter

        let sleepObserver = workspaceCenter.addObserver(
            forName: NSWorkspace.willSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isSessionActive else { return }
                self.stopSession(note: .systemSleep)
            }
        }

        let screenSleepObserver = workspaceCenter.addObserver(
            forName: NSWorkspace.screensDidSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isSessionActive else { return }
                self.stopSession(note: .systemSleep)
            }
        }

        let resignSessionObserver = workspaceCenter.addObserver(
            forName: NSWorkspace.sessionDidResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isSessionActive else { return }
                self.stopSession(note: .sessionResigned)
            }
        }

        let terminateObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.eventTapService?.stop()
                self?.stopHoldTimer()
                self?.stopCountdownTimer()
                self?.hudController?.hide()
            }
        }

        lifecycleObservers = [
            sleepObserver,
            screenSleepObserver,
            resignSessionObserver,
            terminateObserver
        ]
    }
}

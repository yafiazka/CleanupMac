import CleanupMacCore
import Foundation
import XCTest

final class ChordDetectorTests: XCTestCase {
    func testLeftCommandAloneDoesNotAdvanceProgress() {
        var detector = UnlockChordDetector(requiredHoldDuration: 2.0)
        let t0 = Date(timeIntervalSince1970: 1000)

        let first = detector.updateModifiers(leftDown: true, rightDown: false, at: t0)
        XCTAssertTrue(first.leftCommandDown)
        XCTAssertFalse(first.rightCommandDown)
        XCTAssertEqual(first.progress, 0.0)
        XCTAssertFalse(first.didJustComplete)

        let later = detector.evaluate(at: t0.addingTimeInterval(3.0))
        XCTAssertEqual(later.progress, 0.0)
        XCTAssertFalse(later.didJustComplete)
    }

    func testRightCommandAloneDoesNotAdvanceProgress() {
        var detector = UnlockChordDetector(requiredHoldDuration: 2.0)
        let t0 = Date(timeIntervalSince1970: 1000)

        let first = detector.updateModifiers(leftDown: false, rightDown: true, at: t0)
        XCTAssertFalse(first.leftCommandDown)
        XCTAssertTrue(first.rightCommandDown)
        XCTAssertEqual(first.progress, 0.0)
        XCTAssertFalse(first.didJustComplete)

        let later = detector.evaluate(at: t0.addingTimeInterval(3.0))
        XCTAssertEqual(later.progress, 0.0)
        XCTAssertFalse(later.didJustComplete)
    }

    func testEarlyReleaseResetsProgress() {
        var detector = UnlockChordDetector(requiredHoldDuration: 2.0)
        let t0 = Date(timeIntervalSince1970: 1000)

        _ = detector.updateModifiers(leftDown: true, rightDown: true, at: t0)
        let halfway = detector.evaluate(at: t0.addingTimeInterval(1.0))
        XCTAssertEqual(halfway.progress, 0.5, accuracy: 0.001)
        XCTAssertFalse(halfway.didJustComplete)

        let released = detector.updateModifiers(leftDown: true, rightDown: false, at: t0.addingTimeInterval(1.1))
        XCTAssertEqual(released.progress, 0.0)
        XCTAssertFalse(released.isHoldingBoth)
        XCTAssertFalse(released.didJustComplete)
    }

    func testFullTwoSecondHoldCompletesOncePerCycle() {
        var detector = UnlockChordDetector(requiredHoldDuration: 2.0)
        let t0 = Date(timeIntervalSince1970: 1000)

        _ = detector.updateModifiers(leftDown: true, rightDown: true, at: t0)

        let completed = detector.evaluate(at: t0.addingTimeInterval(2.0))
        XCTAssertEqual(completed.progress, 1.0, accuracy: 0.001)
        XCTAssertTrue(completed.didJustComplete)

        let stillHeld = detector.evaluate(at: t0.addingTimeInterval(2.5))
        XCTAssertEqual(stillHeld.progress, 1.0, accuracy: 0.001)
        XCTAssertFalse(stillHeld.didJustComplete)

        // Release and hold again for a second cycle.
        _ = detector.updateModifiers(leftDown: false, rightDown: false, at: t0.addingTimeInterval(3.0))
        _ = detector.updateModifiers(leftDown: true, rightDown: true, at: t0.addingTimeInterval(4.0))
        let completedAgain = detector.evaluate(at: t0.addingTimeInterval(6.0))
        XCTAssertTrue(completedAgain.didJustComplete)
    }

    func testEscapeFailsafeTriggersOnFifthTapWithinWindow() {
        var detector = EscapeFailsafeDetector(requiredTaps: 5, windowSeconds: 2.0)
        let t0 = Date(timeIntervalSince1970: 2000)

        for i in 0..<4 {
            let result = detector.registerTap(at: t0.addingTimeInterval(Double(i) * 0.3))
            XCTAssertFalse(result.triggered)
            XCTAssertEqual(result.count, i + 1)
        }

        let fifth = detector.registerTap(at: t0.addingTimeInterval(1.2))
        XCTAssertTrue(fifth.triggered)
        XCTAssertEqual(fifth.count, 5)
        XCTAssertEqual(detector.activeCount(at: t0.addingTimeInterval(1.3)), 0)
    }

    func testEscapeFailsafePrunesExpiredTaps() {
        var detector = EscapeFailsafeDetector(requiredTaps: 5, windowSeconds: 2.0)
        let t0 = Date(timeIntervalSince1970: 2000)

        _ = detector.registerTap(at: t0)
        _ = detector.registerTap(at: t0.addingTimeInterval(0.2))
        _ = detector.registerTap(at: t0.addingTimeInterval(0.4))

        // Wait past the 2.0s window.
        let later = detector.registerTap(at: t0.addingTimeInterval(3.0))
        XCTAssertFalse(later.triggered)
        XCTAssertEqual(later.count, 1)
    }

    func testKeyEventFormatterNames() {
        XCTAssertEqual(KeyEventFormatter.keyName(for: KeyboardConstants.leftCommandKeyCode), "Left ⌘")
        XCTAssertEqual(KeyEventFormatter.keyName(for: KeyboardConstants.rightCommandKeyCode), "Right ⌘")
        XCTAssertEqual(KeyEventFormatter.keyName(for: KeyboardConstants.escapeKeyCode), "Esc")
        XCTAssertEqual(KeyEventFormatter.mediaKeyName(for: 0), "Volume Up")
        XCTAssertEqual(KeyEventFormatter.mediaKeyName(for: 16), "Play / Pause")
    }

    func testPrintableKeysRemainOpaqueNumbersForPrivacy() {
        // Keycodes 0 ('a'), 1 ('s'), 2 ('d') must never expose literal typed characters.
        XCTAssertEqual(KeyEventFormatter.keyName(for: 0), "keyCode 0")
        XCTAssertEqual(KeyEventFormatter.keyName(for: 1), "keyCode 1")
        XCTAssertEqual(KeyEventFormatter.keyName(for: 2), "keyCode 2")
    }

    func testBilingualStringsSwitchProperly() {
        let idStrings = LocalizedStrings(language: .id)
        let enStrings = LocalizedStrings(language: .en)
        XCTAssertNotEqual(idStrings.btnLockKeyboard, enStrings.btnLockKeyboard)
        XCTAssertNotEqual(idStrings.footerSafety, enStrings.footerSafety)
    }

    func testCountdownFormatter() {
        XCTAssertEqual(KeyEventFormatter.formatCountdown(seconds: 60), "01:00")
        XCTAssertEqual(KeyEventFormatter.formatCountdown(seconds: 5), "00:05")
        XCTAssertEqual(KeyEventFormatter.formatCountdown(seconds: 125), "02:05")
        XCTAssertEqual(KeyEventFormatter.formatCountdown(seconds: -3), "00:00")
    }
}

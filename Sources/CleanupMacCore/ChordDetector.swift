import Foundation

public struct ChordSnapshot: Sendable, Equatable {
    public let leftCommandDown: Bool
    public let rightCommandDown: Bool
    public let progress: Double
    public let didJustComplete: Bool
    public let isHoldingBoth: Bool

    public init(
        leftCommandDown: Bool,
        rightCommandDown: Bool,
        progress: Double,
        didJustComplete: Bool,
        isHoldingBoth: Bool
    ) {
        self.leftCommandDown = leftCommandDown
        self.rightCommandDown = rightCommandDown
        self.progress = progress
        self.didJustComplete = didJustComplete
        self.isHoldingBoth = isHoldingBoth
    }
}

public struct UnlockChordDetector: Sendable {
    public let requiredHoldDuration: TimeInterval

    public private(set) var leftCommandDown: Bool = false
    public private(set) var rightCommandDown: Bool = false
    private var bothHeldStartTime: Date?
    private var firedForCurrentHold: Bool = false

    public init(requiredHoldDuration: TimeInterval = KeyboardConstants.unlockHoldDuration) {
        self.requiredHoldDuration = requiredHoldDuration
    }

    public mutating func updateModifiers(
        leftDown: Bool,
        rightDown: Bool,
        at now: Date
    ) -> ChordSnapshot {
        self.leftCommandDown = leftDown
        self.rightCommandDown = rightDown

        if leftDown && rightDown {
            if bothHeldStartTime == nil {
                bothHeldStartTime = now
                firedForCurrentHold = false
            }
        } else {
            bothHeldStartTime = nil
            firedForCurrentHold = false
        }

        return evaluate(at: now)
    }

    public mutating func evaluate(at now: Date) -> ChordSnapshot {
        guard leftCommandDown, rightCommandDown, let start = bothHeldStartTime else {
            return ChordSnapshot(
                leftCommandDown: leftCommandDown,
                rightCommandDown: rightCommandDown,
                progress: 0.0,
                didJustComplete: false,
                isHoldingBoth: false
            )
        }

        let elapsed = max(0, now.timeIntervalSince(start))
        let ratio = min(1.0, elapsed / requiredHoldDuration)
        let shouldFire = elapsed >= requiredHoldDuration && !firedForCurrentHold
        if shouldFire {
            firedForCurrentHold = true
        }

        return ChordSnapshot(
            leftCommandDown: true,
            rightCommandDown: true,
            progress: ratio,
            didJustComplete: shouldFire,
            isHoldingBoth: true
        )
    }

    public mutating func reset() {
        leftCommandDown = false
        rightCommandDown = false
        bothHeldStartTime = nil
        firedForCurrentHold = false
    }
}

public struct EscapeFailsafeDetector: Sendable {
    public let requiredTaps: Int
    public let windowSeconds: TimeInterval
    private var tapTimestamps: [Date] = []

    public init(
        requiredTaps: Int = KeyboardConstants.failsafeEscapeTaps,
        windowSeconds: TimeInterval = KeyboardConstants.failsafeEscapeWindow
    ) {
        self.requiredTaps = requiredTaps
        self.windowSeconds = windowSeconds
    }

    public mutating func registerTap(at now: Date) -> (triggered: Bool, count: Int) {
        prune(at: now)
        tapTimestamps.append(now)

        if tapTimestamps.count >= requiredTaps {
            tapTimestamps.removeAll()
            return (true, requiredTaps)
        }

        return (false, tapTimestamps.count)
    }

    public mutating func activeCount(at now: Date) -> Int {
        prune(at: now)
        return tapTimestamps.count
    }

    public mutating func reset() {
        tapTimestamps.removeAll()
    }

    private mutating func prune(at now: Date) {
        let cutoff = now.addingTimeInterval(-windowSeconds)
        tapTimestamps.removeAll { $0 < cutoff }
    }
}

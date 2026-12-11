import XCTest
@testable import HopCore

final class TimerDrumTests: XCTestCase {

    func testDragMapsLinearlyAcrossTheStrip() {
        XCTAssertEqual(TimerDrum.minutes(atX: 100, width: 200), 90, accuracy: 0.001)
    }

    /// The thumb is drawn at minutes / maximum * width; the drag must invert
    /// that exactly, or the thumb drifts away from the finger.
    func testDragInvertsTheThumbPosition() {
        for width in [120.0, 200.0, 480.0] {
            for minutes in [0.0, 5, 60, 180] {
                let thumbX = minutes / Double(TimerDrum.maximumMinutes) * width
                XCTAssertEqual(TimerDrum.minutes(atX: thumbX, width: width), minutes, accuracy: 0.001)
            }
        }
    }

    func testDragClampsAtZero() {
        XCTAssertEqual(TimerDrum.minutes(atX: -50, width: 200), 0)
    }

    func testDragClampsAtMaximum() {
        XCTAssertEqual(TimerDrum.minutes(atX: 99999, width: 200), Double(TimerDrum.maximumMinutes))
    }

    func testZeroWidthMapsToZero() {
        XCTAssertEqual(TimerDrum.minutes(atX: 50, width: 0), 0)
    }

    func testCoastStepUsesTheStripWidth() {
        XCTAssertEqual(TimerDrum.coasted(10, velocity: 120, dt: 0.5, width: 180), 70, accuracy: 0.001)
        XCTAssertEqual(TimerDrum.coasted(170, velocity: 1000, dt: 1, width: 180), Double(TimerDrum.maximumMinutes))
    }

    func testRestBeforeReleaseCancelsTheFling() {
        XCTAssertEqual(TimerDrum.releaseVelocity(400, idle: 0.01), 400)
        XCTAssertEqual(TimerDrum.releaseVelocity(400, idle: 0.3), 0)
    }

    func testSnapRoundsToWholeMinutes() {
        XCTAssertEqual(TimerDrum.snapped(4.4), 4)
        XCTAssertEqual(TimerDrum.snapped(4.5), 5)
    }

    func testTickFiresPerCrossedMinute() {
        XCTAssertTrue(TimerDrum.ticked(from: 2.9, to: 3.1))
        XCTAssertFalse(TimerDrum.ticked(from: 3.1, to: 3.4))
        XCTAssertTrue(TimerDrum.ticked(from: 3.4, to: 2.9))  // backwards too
    }

    func testCoastDecaysByHalflife() {
        let v = TimerDrum.coastVelocity(atElapsed: TimerDrum.coastHalflife, release: 100)
        XCTAssertEqual(v, 50, accuracy: 0.001)
    }

    func testCoastStopsBelowThreshold() {
        XCTAssertFalse(TimerDrum.shouldCoast(velocity: 10, minutes: 5))
        XCTAssertTrue(TimerDrum.shouldCoast(velocity: 100, minutes: 5))
    }

    func testCoastStopsAtEnds() {
        XCTAssertFalse(TimerDrum.shouldCoast(velocity: -100, minutes: 0))
        XCTAssertFalse(TimerDrum.shouldCoast(velocity: 100, minutes: Double(TimerDrum.maximumMinutes)))
    }

    func testQuickStartsSane() {
        XCTAssertEqual(TimerDrum.quickStarts, TimerDrum.quickStarts.sorted())
        XCTAssertTrue(TimerDrum.quickStarts.allSatisfy { $0 <= TimerDrum.maximumMinutes })
    }
}

final class StreakMathTests: XCTestCase {

    private func day(_ y: Int, _ m: Int, _ d: Int) -> DateComponents {
        DateComponents(year: y, month: m, day: d)
    }

    func testCurrentStreakCountsBackFromToday() {
        let active: Set = [day(2026, 12, 2), day(2026, 12, 3), day(2026, 12, 4)]
        XCTAssertEqual(StreakMath.currentStreak(activeDays: active, asOf: day(2026, 12, 4)), 3)
    }

    func testTodayNotYetActiveKeepsStreakAlive() {
        let active: Set = [day(2026, 12, 2), day(2026, 12, 3)]
        XCTAssertEqual(StreakMath.currentStreak(activeDays: active, asOf: day(2026, 12, 3)), 2)
    }

    func testGapBreaksTheStreak() {
        let active: Set = [day(2026, 12, 1), day(2026, 12, 3), day(2026, 12, 4)]
        XCTAssertEqual(StreakMath.currentStreak(activeDays: active, asOf: day(2026, 12, 4)), 2)
    }

    func testStaleStreakIsZero() {
        let active: Set = [day(2026, 11, 1)]
        XCTAssertEqual(StreakMath.currentStreak(activeDays: active, asOf: day(2026, 12, 4)), 0)
    }

    func testLongestStreakFindsTheRecord() {
        let active: Set = [day(2026, 12, 1), day(2026, 12, 2),
                           day(2026, 12, 5), day(2026, 12, 6), day(2026, 12, 7)]
        XCTAssertEqual(StreakMath.longestStreak(activeDays: active), 3)
    }

    func testIntensityBuckets() {
        XCTAssertEqual(StreakMath.intensity(minutes: 0), 0)
        XCTAssertEqual(StreakMath.intensity(minutes: 30), 1)
        XCTAssertEqual(StreakMath.intensity(minutes: 120), 2)
        XCTAssertEqual(StreakMath.intensity(minutes: 300), 3)
        XCTAssertEqual(StreakMath.intensity(minutes: 500), 4)
    }
}

import XCTest
@testable import HopCore

final class TimerDrumTests: XCTestCase {

    func testDragMapsLinearly() {
        XCTAssertEqual(TimerDrum.minutes(atDragPoints: 48), 2, accuracy: 0.001)
    }

    func testDragClampsAtZero() {
        XCTAssertEqual(TimerDrum.minutes(atDragPoints: -50), 0)
    }

    func testDragClampsAtMaximum() {
        XCTAssertEqual(TimerDrum.minutes(atDragPoints: 99999), Double(TimerDrum.maximumMinutes))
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

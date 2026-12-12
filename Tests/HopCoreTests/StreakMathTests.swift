import XCTest
@testable import HopCore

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

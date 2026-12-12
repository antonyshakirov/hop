import Foundation

/// SPEC: docs/spec.md — "Streak math".
public enum StreakMath {

    public static func currentStreak(activeDays: Set<DateComponents>, asOf day: DateComponents) -> Int {
        guard let today = date(from: day) else { return 0 }
        var streak = 0
        var cursor = today
        if !activeDays.contains(components(from: cursor)) {
            guard let yesterday = shift(cursor, days: -1) else { return 0 }
            cursor = yesterday
        }
        while activeDays.contains(components(from: cursor)) {
            streak += 1
            guard let previous = shift(cursor, days: -1) else { break }
            cursor = previous
        }
        return streak
    }

    public static func longestStreak(activeDays: Set<DateComponents>) -> Int {
        let sorted = activeDays.compactMap(date(from:)).sorted()
        var longest = 0, run = 0, previous: Date?
        for day in sorted {
            if let prev = previous, let next = shift(prev, days: 1),
               Calendar.current.isDate(next, inSameDayAs: day) {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
            previous = day
        }
        return longest
    }

    public static func intensity(minutes: Int) -> Int {
        switch minutes {
        case ..<1: return 0
        case ..<60: return 1
        case ..<180: return 2
        case ..<360: return 3
        default: return 4
        }
    }

    private static func date(from c: DateComponents) -> Date? {
        Calendar.current.date(from: c)
    }

    /// WORKAROUND: `isLeapMonth` nil vs false compares equal but hashes differently, so day keys are rebuilt from raw fields.
    private static func components(from d: Date) -> DateComponents {
        let raw = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return DateComponents(year: raw.year, month: raw.month, day: raw.day)
    }

    private static func shift(_ d: Date, days: Int) -> Date? {
        Calendar.current.date(byAdding: .day, value: days, to: d)
    }
}

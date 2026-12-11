import Foundation

/// The physics of the timer drum: a linear minute control that coasts,
/// ticks and snaps. Pure logic — the view feeds it drag positions and
/// time deltas, and reads back the minute value and whether a haptic
/// tick fired. Keeping it pure is what makes the feel testable: snapping,
/// coasting and end behavior are all decidable without a screen.
///
/// The drum is linear, not circular: it starts at 0 and ends at a hard
/// maximum, so there is no wraparound ambiguity about whether "one more
/// flick" means an hour or a minute. SPEC: docs/spec.md — "Timer".
public struct TimerDrum {

    /// The hard end of the drum in minutes.
    public static let maximumMinutes: Int = 180
    /// Below this speed (points per second) a released drag does not
    /// coast at all — it is a placement, not a flick.
    public static let coastThresholdVelocity: Double = 30
    /// Coasting decays exponentially; this is the halflife in seconds.
    /// Short enough that a flick feels crisp, long enough to feel physical.
    public static let coastHalflife: Double = 0.25

    /// A finger resting longer than this before lifting placed the value.
    public static let releaseIdleCutoff: Double = 0.08

    public static func minutes(atX x: Double, width: Double) -> Double {
        guard width > 0 else { return 0 }
        return min(max(x / width, 0), 1) * Double(maximumMinutes)
    }

    public static func coasted(_ minutes: Double, velocity: Double, dt: Double, width: Double) -> Double {
        guard width > 0 else { return minutes }
        let delta = velocity * dt / width * Double(maximumMinutes)
        return min(max(minutes + delta, 0), Double(maximumMinutes))
    }

    public static func releaseVelocity(_ velocity: Double, idle: Double) -> Double {
        idle > releaseIdleCutoff ? 0 : velocity
    }

    /// The minute a value snaps to when the finger lifts: whole minutes.
    /// Snapping is what makes the drum settable at all — a free-spinning
    /// linear control can never be aimed.
    public static func snapped(_ minutes: Double) -> Int {
        Int((minutes).rounded())
    }

    /// Whether a tick haptic should fire when the value moves from `old`
    /// to `new`: once per crossed whole minute, in either direction.
    public static func ticked(from old: Double, to new: Double) -> Bool {
        Int(old.rounded(.down)) != Int(new.rounded(.down))
    }

    /// The residual velocity after `elapsed` seconds of coasting, given
    /// the release velocity. Exponential decay by the halflife.
    public static func coastVelocity(atElapsed elapsed: Double, release: Double) -> Double {
        release * pow(0.5, elapsed / coastHalflife)
    }

    /// Whether coasting should continue: it stops when the drum hits an
    /// end or decays below the threshold — a drum that creeps forever
    /// feels broken, and one that overshoots the end lies about its range.
    public static func shouldCoast(velocity: Double, minutes: Double) -> Bool {
        guard abs(velocity) >= coastThresholdVelocity else { return false }
        if minutes <= 0 && velocity < 0 { return false }
        if minutes >= Double(maximumMinutes) && velocity > 0 { return false }
        return true
    }

    /// The quick-start presets the drum offers before any dragging:
    /// the values a timer is actually set for, in minutes.
    public static let quickStarts: [Int] = [5, 10, 15, 25, 45, 60]
}

/// Streak date math for the tracker heatmap: pure calendar logic over
/// day granularity, no persistence. A "day with activity" is any day
/// the tracker logged time; the streaks derived here are what the
/// heatmap colors and counts. SPEC: docs/spec.md — "Tracker".
public enum StreakMath {

    /// The length of the unbroken run of active days ending at `day`.
    /// Today counts the streak as alive even before any activity: a day
    /// is not missed until it is over. Returns 0 when the last activity
    /// is older than yesterday.
    public static func currentStreak(activeDays: Set<DateComponents>, asOf day: DateComponents) -> Int {
        guard let today = date(from: day) else { return 0 }
        var streak = 0
        var cursor = today
        // Today counts if active; if not, start from yesterday without
        // breaking the run — the day is not over yet.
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

    /// The longest run anywhere in the set — the record the heatmap
    /// measures new streaks against.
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

    /// The intensity bucket for a day's minutes — the heatmap's color
    /// scale: 0 none, then quartiles of a notional full day (handy for
    /// coloring without knowing the user's maximum).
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

    /// Rebuilt from the raw fields rather than returned as the calendar
    /// hands them over: the calendar sets `isLeapMonth` to false, which a
    /// hand-built `DateComponents(year:month:day:)` leaves nil — and while
    /// `==` treats those as equal, `hashValue` does NOT, so a Set lookup
    /// mixing the two silently never matches. Canonical form keeps the
    /// lookup honest.
    private static func components(from d: Date) -> DateComponents {
        let raw = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return DateComponents(year: raw.year, month: raw.month, day: raw.day)
    }

    private static func shift(_ d: Date, days: Int) -> Date? {
        Calendar.current.date(byAdding: .day, value: days, to: d)
    }
}

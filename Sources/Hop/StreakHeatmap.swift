import HopCore
import SwiftUI

/// The tracker's streak heatmap: twelve weeks of days, colored by how much
/// time the tracker logged. Pure presentation — the math (streak lengths,
/// intensity buckets, canonical day keys) is `StreakMath` in HopCore, so
/// what this view renders is decidable in tests and the view itself is
/// only color and squares. SPEC: docs/spec.md — "Tracker".
struct StreakHeatmap: View {
    /// Every logged interval across all tasks: the heatmap does not care
    /// which task earned the time, only that the day had any.
    let intervals: [TrackerInterval]
    let lang: AppLanguage

    private static let weeks = 12
    private static let cell: CGFloat = 9
    private static let gap: CGFloat = 2

    /// Minutes per canonical day key across all tasks. Open intervals count
    /// to now — a day in progress is an active day.
    private var minutesPerDay: [DateComponents: Int] {
        var totals: [DateComponents: Int] = [:]
        let calendar = Calendar.current
        let now = Date()
        for interval in intervals {
            let end = interval.end ?? now
            // A session crossing midnight contributes to each day it touched.
            var cursor = interval.start
            while cursor < end {
                let raw = calendar.dateComponents([.year, .month, .day], from: cursor)
                let key = DateComponents(year: raw.year, month: raw.month, day: raw.day)
                guard let dayStart = calendar.date(from: key) else { break }
                let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? end
                let slice = min(end, dayEnd).timeIntervalSince(cursor)
                totals[key, default: 0] += Int(slice / 60)
                cursor = dayEnd
            }
        }
        return totals
    }

    private var activeDays: Set<DateComponents> { Set(minutesPerDay.keys) }

    /// The grid: rows are weekdays (Monday first, matching the tracker's own
    /// week), columns are the last twelve weeks ending today.
    private var grid: [[DateComponents?]] {
        let calendar = Calendar.current
        let today = Date()
        var columns: [[DateComponents?]] = []
        guard let todayDayStart = calendar.date(from: calendar.dateComponents([.year, .month, .day], from: today)) else { return [] }
        // End of the grid is this week's Saturday-slot; walk back week by week.
        let weekday = (calendar.component(.weekday, from: today) + 5) % 7 // Mon = 0
        for week in stride(from: Self.weeks - 1, through: 0, by: -1) {
            var column: [DateComponents?] = []
            for day in 0..<7 {
                let offset = -(week * 7) + (day - weekday)
                if let date = calendar.date(byAdding: .day, value: offset, to: todayDayStart), date <= today {
                    let raw = calendar.dateComponents([.year, .month, .day], from: date)
                    column.append(DateComponents(year: raw.year, month: raw.month, day: raw.day))
                } else {
                    // Future day this week: an empty cell keeps the column aligned.
                    column.append(nil)
                }
            }
            columns.append(column)
        }
        return columns
    }

    private func color(intensity: Int) -> Color {
        switch intensity {
        case 1: return Theme.textSecondary.opacity(0.25)
        case 2: return Theme.textSecondary.opacity(0.45)
        case 3: return Theme.textSecondary.opacity(0.7)
        case 4: return Theme.textPrimary
        default: return Theme.divider
        }
    }

    var body: some View {
        let days = activeDays
        let todayRaw = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        let today = DateComponents(year: todayRaw.year, month: todayRaw.month, day: todayRaw.day)
        let current = StreakMath.currentStreak(activeDays: days, asOf: today)
        let longest = StreakMath.longestStreak(activeDays: days)
        let totals = minutesPerDay

        HStack(alignment: .center, spacing: 10) {
            HStack(spacing: Self.gap) {
                ForEach(Array(grid.enumerated()), id: \.offset) { _, column in
                    VStack(spacing: Self.gap) {
                        ForEach(Array(column.enumerated()), id: \.offset) { _, day in
                            if let day {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(color(intensity: StreakMath.intensity(minutes: totals[day] ?? 0)))
                                    .frame(width: Self.cell, height: Self.cell)
                            } else {
                                Color.clear.frame(width: Self.cell, height: Self.cell)
                            }
                        }
                    }
                }
            }
            if current > 0 || longest > 0 {
                VStack(alignment: .leading, spacing: 4) {
                    streakLine(.streakNow, current)
                    streakLine(.streakBest, longest)
                }
                .help(L10n.t(.streakHint, lang))
            }
        }
    }

    private func streakLine(_ key: L10nKey, _ days: Int) -> some View {
        HStack(spacing: 6) {
            Text(L10n.t(key, lang))
                .foregroundStyle(Theme.textTertiary)
            Text("\(days)")
                .foregroundStyle(Theme.textPrimary)
                .monospacedDigit()
        }
        .font(Theme.font(.callout))
        .lineLimit(1)
    }
}

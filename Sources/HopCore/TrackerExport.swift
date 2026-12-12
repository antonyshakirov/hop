import Foundation

/// The tracker as a spreadsheet: one row per tracked stretch of a day, one row
/// per correction. Sessions crossing midnight are split there, so the rows of
/// one task on one day add up to what the tracker shows for that day.
public enum TrackerExport {
    public static let header = ["date", "project", "task", "start", "end", "duration_min", "type"]

    public static func csv(_ data: TrackerData, now: Date, calendar: Calendar) -> String {
        let rows = [header] + self.rows(data, now: now, calendar: calendar)
        // The BOM lets Excel read non-Latin task names as UTF-8.
        return "\u{FEFF}" + rows.map { $0.map(field).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }

    /// The `csv` rows for scripts: empty times are null, names stay as typed.
    public static func json(_ data: TrackerData, now: Date, calendar: Calendar) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        func value(_ text: String, nullIfEmpty: Bool = false) throws -> String {
            nullIfEmpty && text.isEmpty ? "null" : String(decoding: try encoder.encode(text), as: UTF8.self)
        }
        // Encoded by hand: keyed containers do not keep the column order.
        let records = try rows(data, now: now, calendar: calendar).map { row in
            let fields = try [
                ("date", value(row[0])), ("project", value(row[1])), ("task", value(row[2])),
                ("start", value(row[3], nullIfEmpty: true)), ("end", value(row[4], nullIfEmpty: true)),
                ("duration_min", row[5]), ("type", value(row[6])),
            ]
            return "  {" + fields.map { "\"\($0.0)\": \($0.1)" }.joined(separator: ", ") + "}"
        }
        return Data(("[\n" + records.joined(separator: ",\n") + (records.isEmpty ? "]\n" : "\n]\n")).utf8)
    }

    static func rows(_ data: TrackerData, now: Date, calendar: Calendar) -> [[String]] {
        let tasks = Dictionary(data.tasks.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let projects = Dictionary(data.projects.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
        func names(_ taskID: UUID) -> (String, String) {
            guard let task = tasks[taskID] else { return ("", "") }
            return (task.projectID.flatMap { projects[$0] } ?? "", task.name)
        }

        var dated: [(day: Date, kind: Int, start: Date, row: [String])] = []
        for interval in data.intervals {
            // A clock set back can leave a closed stretch ending after now; the tracker cuts it there too.
            let end = min(interval.end ?? now, now)
            guard end > interval.start else { continue }
            let (project, task) = names(interval.taskID)
            var pieceStart = interval.start
            while pieceStart < end {
                let nextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: pieceStart)) ?? end
                let pieceEnd = min(end, nextDay)
                let open = interval.end == nil && pieceEnd == end
                dated.append((calendar.startOfDay(for: pieceStart), 0, pieceStart, [
                    day(pieceStart, calendar), project, task, time(pieceStart, calendar),
                    open ? "" : time(pieceEnd, calendar),
                    minutes(pieceEnd.timeIntervalSince(pieceStart)), "session",
                ]))
                pieceStart = pieceEnd
            }
        }
        for correction in data.corrections {
            let (project, task) = names(correction.taskID)
            let dayStart = calendar.startOfDay(for: correction.day)
            dated.append((dayStart, 1, dayStart, [
                day(dayStart, calendar), project, task, "", "", minutes(correction.seconds), "correction",
            ]))
        }
        return dated.enumerated()
            .sorted {
                ($0.element.day, $0.element.kind, $0.element.start, $0.offset)
                    < ($1.element.day, $1.element.kind, $1.element.start, $1.offset)
            }
            .map(\.element.row)
    }

    static func field(_ value: String) -> String {
        var text = value
        // A leading formula character would make a spreadsheet run the task name.
        // Scalars, not Characters: "\r\n" is one Character and would hide a lone "\n".
        if let first = text.unicodeScalars.first, "=+-@\t\r".unicodeScalars.contains(first), Double(text) == nil {
            text = "'" + text
        }
        guard text.unicodeScalars.contains(where: { ",\"\r\n".unicodeScalars.contains($0) }) else { return text }
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    private static func day(_ date: Date, _ calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    private static func time(_ date: Date, _ calendar: Calendar) -> String {
        let c = calendar.dateComponents([.hour, .minute, .second], from: date)
        return String(format: "%02d:%02d:%02d", c.hour ?? 0, c.minute ?? 0, c.second ?? 0)
    }

    private static func minutes(_ seconds: TimeInterval) -> String {
        String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), seconds / 60)
    }
}

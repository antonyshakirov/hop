import XCTest
@testable import HopCore

final class TrackerExportTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Makassar")!
        return calendar
    }

    private func at(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private let project = TrackerProject(name: "Study")
    private lazy var task = TrackerTask(projectID: project.id, name: "Thesis")

    private func data(intervals: [TrackerInterval] = [], corrections: [TrackerCorrection] = []) -> TrackerData {
        TrackerData(projects: [project], tasks: [task], intervals: intervals, corrections: corrections)
    }

    func testSessionRowUsesLocalTimeAndMinutes() {
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: at(10, 9), end: at(10, 10, 30))]),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows, [["2026-12-10", "Study", "Thesis", "09:00:00", "10:30:00", "90.00", "session"]])
    }

    func testSessionAcrossMidnightSplitsSoEachDayAddsUp() {
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: at(10, 23), end: at(11, 1))]),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows, [
            ["2026-12-10", "Study", "Thesis", "23:00:00", "00:00:00", "60.00", "session"],
            ["2026-12-11", "Study", "Thesis", "00:00:00", "01:00:00", "60.00", "session"],
        ])
    }

    func testRunningSessionCountsUpToNowWithEmptyEnd() {
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: at(12, 8), end: nil)]),
            now: at(12, 8, 15), calendar: calendar)
        XCTAssertEqual(rows, [["2026-12-12", "Study", "Thesis", "08:00:00", "", "15.00", "session"]])
    }

    func testCorrectionIsItsOwnSignedRowSortedByDay() {
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: at(11, 9), end: at(11, 9, 30))],
                 corrections: [TrackerCorrection(taskID: task.id, day: calendar.startOfDay(for: at(10, 0)), seconds: -600)]),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows, [
            ["2026-12-10", "Study", "Thesis", "", "", "-10.00", "correction"],
            ["2026-12-11", "Study", "Thesis", "09:00:00", "09:30:00", "30.00", "session"],
        ])
    }

    func testTaskOutsideProjectHasEmptyProject() {
        let loose = TrackerTask(name: "Reading")
        let rows = TrackerExport.rows(
            TrackerData(projects: [], tasks: [loose], intervals: [TrackerInterval(taskID: loose.id, start: at(10, 9), end: at(10, 9, 1))], corrections: []),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows.first?[1], "")
        XCTAssertEqual(rows.first?[2], "Reading")
    }

    func testFieldsAreQuotedAndFormulasDefused() {
        XCTAssertEqual(TrackerExport.field("plain"), "plain")
        XCTAssertEqual(TrackerExport.field("a, b"), "\"a, b\"")
        XCTAssertEqual(TrackerExport.field("say \"hi\""), "\"say \"\"hi\"\"\"")
        XCTAssertEqual(TrackerExport.field("=SUM(A1)"), "'=SUM(A1)")
        XCTAssertEqual(TrackerExport.field("-10.00"), "-10.00")
    }

    func testCSVStartsWithBOMAndHeader() {
        let csv = TrackerExport.csv(.empty, now: at(12, 0), calendar: calendar)
        XCTAssertEqual(csv, "\u{FEFF}date,project,task,start,end,duration_min,type\r\n")
    }

    func testLoneLineBreaksAreQuoted() {
        XCTAssertEqual(TrackerExport.field("a\nb"), "\"a\nb\"")
        XCTAssertEqual(TrackerExport.field("a\rb"), "\"a\rb\"")
        XCTAssertEqual(TrackerExport.field("\r\n=x"), "\"'\r\n=x\"")
    }

    func testDaySessionsComeBeforeItsCorrectionEvenAtMidnight() {
        let rows = TrackerExport.rows(
            data(intervals: [
                TrackerInterval(taskID: task.id, start: at(10, 9), end: at(10, 9, 10)),
                TrackerInterval(taskID: task.id, start: at(10, 0), end: at(10, 0, 5)),
            ], corrections: [TrackerCorrection(taskID: task.id, day: calendar.startOfDay(for: at(10, 0)), seconds: 60)]),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows.map { $0[3] }, ["00:00:00", "09:00:00", ""])
        XCTAssertEqual(rows.last?[6], "correction")
    }

    func testClosedSessionEndingAfterNowIsCutAtNow() {
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: at(12, 8), end: at(12, 10))]),
            now: at(12, 9), calendar: calendar)
        XCTAssertEqual(rows, [["2026-12-12", "Study", "Thesis", "08:00:00", "09:00:00", "60.00", "session"]])
    }

    func testSessionEndingExactlyAtMidnightStaysOneRow() {
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: at(10, 23), end: at(11, 0))]),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows, [["2026-12-10", "Study", "Thesis", "23:00:00", "00:00:00", "60.00", "session"]])
    }

    func testEmptyAndBackwardsIntervalsAreSkipped() {
        let rows = TrackerExport.rows(
            data(intervals: [
                TrackerInterval(taskID: task.id, start: at(10, 9), end: at(10, 9)),
                TrackerInterval(taskID: task.id, start: at(10, 9), end: at(10, 8)),
            ]),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows, [])
    }

    func testMultiDaySessionGetsOneRowPerDay() {
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: at(9, 22), end: at(11, 2))]),
            now: at(12, 0), calendar: calendar)
        XCTAssertEqual(rows.map { $0[0] }, ["2026-12-09", "2026-12-10", "2026-12-11"])
        XCTAssertEqual(rows.map { $0[5] }, ["120.00", "1440.00", "120.00"])
    }

    func testSpringForwardDayCountsRealMinutes() {
        var newYork = Calendar(identifier: .gregorian)
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        let start = newYork.date(from: DateComponents(year: 2026, month: 3, day: 8, hour: 1))!
        let end = newYork.date(from: DateComponents(year: 2026, month: 3, day: 8, hour: 4))!
        let rows = TrackerExport.rows(
            data(intervals: [TrackerInterval(taskID: task.id, start: start, end: end)]),
            now: end.addingTimeInterval(3600), calendar: newYork)
        XCTAssertEqual(rows, [["2026-03-08", "Study", "Thesis", "01:00:00", "04:00:00", "120.00", "session"]])
    }

    func testJSONKeepsRawNamesNullEndsAndNumericMinutes() throws {
        let formulaTask = TrackerTask(projectID: nil, name: "=SUM(A1)")
        let source = TrackerData(
            projects: [project], tasks: [task, formulaTask],
            intervals: [TrackerInterval(taskID: formulaTask.id, start: at(12, 8), end: nil)],
            corrections: [TrackerCorrection(taskID: task.id, day: calendar.startOfDay(for: at(12, 0)), seconds: -600)])
        let json = try TrackerExport.json(source, now: at(12, 8, 15), calendar: calendar)
        let records = try XCTUnwrap(JSONSerialization.jsonObject(with: json) as? [[String: Any]])
        XCTAssertEqual(records.count, 2)
        XCTAssertEqual(records[0]["task"] as? String, "=SUM(A1)")
        XCTAssertEqual(records[0]["project"] as? String, "")
        XCTAssertTrue(records[0]["end"] is NSNull)
        XCTAssertEqual(records[0]["duration_min"] as? Double, 15)
        XCTAssertEqual(records[1]["type"] as? String, "correction")
        XCTAssertEqual(records[1]["duration_min"] as? Double, -10)
        XCTAssertTrue(records[1]["start"] is NSNull)
        let text = try XCTUnwrap(String(data: json, encoding: .utf8))
        XCTAssertLessThan(try XCTUnwrap(text.range(of: "\"date\"")).lowerBound, try XCTUnwrap(text.range(of: "\"type\"")).lowerBound)
    }
}

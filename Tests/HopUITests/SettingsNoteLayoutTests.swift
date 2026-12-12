import XCTest
@testable import Hop

/// SPEC: docs/spec.md — "Settings window", the note under a setting.
/// A note under a setting's title is a sentence about the setting, not about
/// the control on the trailing edge. Its column therefore stops short of that
/// control, and the gap between the title and the note is wide enough that the
/// note reads as its own block rather than as a third line of the title.
final class SettingsNoteLayoutTests: XCTestCase {
    func testNoteColumnStopsShortOfTheTrailingControl() {
        // A row as wide as the settings page's content column.
        let row = 680.0
        let width = SettingsNoteLayout.noteWidth(rowWidth: row)
        XCTAssertLessThan(width, row)
        XCTAssertEqual(width, row - SettingsNoteLayout.controlReserve)
    }

    func testNoteColumnNeverGoesNegative() {
        XCTAssertEqual(SettingsNoteLayout.noteWidth(rowWidth: 0), 0)
        XCTAssertEqual(SettingsNoteLayout.noteWidth(rowWidth: 10), 0)
        XCTAssertEqual(SettingsNoteLayout.noteWidth(rowWidth: SettingsNoteLayout.controlReserve), 0)
        XCTAssertGreaterThan(SettingsNoteLayout.noteWidth(rowWidth: SettingsNoteLayout.controlReserve + 1), 0)
    }

    func testNoteGapIsWiderThanTheGapBetweenTwoLinesOfOneParagraph() {
        // 5pt is the panel's own spacing between the wrapped lines of a single
        // block; a note under a title is a separate block and needs more.
        XCTAssertGreaterThan(SettingsNoteLayout.noteGap, 5)
    }

    func testTheReserveCoversTheSwitchAndTheGapBeforeIt() {
        // The house switch is 30pt wide, and the row keeps 12pt between the
        // title and the control. A reserve narrower than that would let the
        // note run under the switch's own edge.
        XCTAssertGreaterThanOrEqual(SettingsNoteLayout.controlReserve, 42)
    }
}

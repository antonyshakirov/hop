import Foundation

// SPEC: docs/spec.md — "Settings window", the note under a setting.
// Test in SettingsNoteLayoutTests.
/// The geometry of a settings row that carries an explanation under its title.
/// The note is a sentence about the setting, not about the control on the
/// trailing edge, so its column stops short of that control: text that runs
/// underneath a switch reads as one cramped block and, at the panel's own
/// width, collides with the control's tap area.
enum SettingsNoteLayout {
    /// The width of the trailing control plus the gap that separates it from
    /// the text column: the switch is 30pt wide and the row keeps 12pt between
    /// the title and it.
    static let controlReserve: CGFloat = 42

    /// The gap between the title line and the note under it. One step more
    /// than the 5pt the panel uses between the wrapped lines of a single
    /// paragraph, so the note reads as its own block rather than as a third
    /// line of the title.
    static let noteGap: CGFloat = 6

    /// The width the note may occupy inside a row of the given width. Never
    /// negative: a row narrower than the reserve gives the note the whole row
    /// rather than a column of no width at all.
    static func noteWidth(rowWidth: CGFloat) -> CGFloat {
        max(0, rowWidth - controlReserve)
    }
}

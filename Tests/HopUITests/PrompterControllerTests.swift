import AppKit
import SwiftUI
import XCTest
import HopCore
@testable import Hop

@MainActor
final class PrompterControllerTests: XCTestCase {
    private var directory: URL!
    private var defaults: UserDefaults!
    private var moduleOn = true
    private var heldKeys: [Bool] = []

    override func setUp() {
        super.setUp()
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-\(UUID().uuidString)")
        defaults = UserDefaults(suiteName: "prompter-tests-\(UUID().uuidString)")
        // the first-open sample is tested on its own; elsewhere it would fill the empty states
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        moduleOn = true
        heldKeys = []
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
        super.tearDown()
    }

    private func make() -> PrompterController {
        PrompterController(library: PrompterLibrary(directory: directory), defaults: defaults,
                           isModuleOn: { [unowned self] in moduleOn },
                           holdKeys: { [unowned self] in heldKeys.append($0) })
    }

    func testPanelShowButtonIsLowercaseInEveryLanguage() {
        for language in AppLanguage.allCases {
            let label = PrompterCopy.text(.show, language)
            XCTAssertEqual(label, label.lowercased(), "\(language)")
        }
    }

    func testTextSizeStepsByTwoWithinItsRange() {
        let prompter = make()
        prompter.updateAppearance { $0.size = 46 }
        prompter.largerText()
        XCTAssertEqual(prompter.appearance.size, 48)
        prompter.largerText()
        XCTAssertEqual(prompter.appearance.size, 48)
        prompter.updateAppearance { $0.size = 9 }
        prompter.smallerText()
        XCTAssertEqual(prompter.appearance.size, 8)
    }

    func testOpenKeyExpandsThenCollapses() {
        let prompter = make()
        prompter.openKey()
        XCTAssertEqual(prompter.state, .expanded)
        prompter.openKey()
        XCTAssertEqual(prompter.state, .collapsed)
        prompter.openKey()
        XCTAssertEqual(prompter.state, .expanded)
    }

    func testKeysAreHeldOnlyWhileExpanded() {
        let prompter = make()
        prompter.expand()
        prompter.collapse()
        prompter.expand()
        prompter.close()
        XCTAssertEqual(heldKeys, [true, false, true, false])
    }

    func testClickThroughOnlyWhileOpenAndOffAfterCollapseOrClose() {
        let prompter = make()
        prompter.toggleClickThrough()
        XCTAssertFalse(prompter.clickThrough)
        prompter.expand()
        prompter.toggleClickThrough()
        XCTAssertTrue(prompter.clickThrough)
        prompter.collapse()
        XCTAssertFalse(prompter.clickThrough)
        prompter.expand()
        prompter.toggleClickThrough()
        prompter.close()
        XCTAssertFalse(prompter.clickThrough)
        prompter.expand()
        XCTAssertFalse(prompter.clickThrough)
    }

    func testMenuBarItemsShowOnlyWhileOpenAndFollowPlay() {
        let prompter = make()
        var placed: NSView?
        let items = PrompterMenuBarItems(controller: prompter) { placed = $0 }
        XCTAssertFalse(items.isShown)
        XCTAssertNil(placed)
        prompter.expand()
        XCTAssertTrue(items.isShown)
        XCTAssertTrue(placed === items.view)
        let script = prompter.createScript(title: "a", text: "one two three")
        prompter.show(id: script!.id)
        prompter.togglePlay()
        XCTAssertEqual(items.playSymbol, "pause.fill")
        prompter.togglePlay()
        XCTAssertEqual(items.playSymbol, "play.fill")
        prompter.collapse()
        XCTAssertFalse(items.isShown)
        prompter.expand()
        prompter.close()
        XCTAssertFalse(items.isShown)
        XCTAssertNil(placed)
    }

    func testMenuBarGlyphsAreSeparateClickTargets() {
        let prompter = make()
        let items = PrompterMenuBarItems(controller: prompter) { _ in }
        prompter.expand()
        let row = items.view
        let host = NSView(frame: NSRect(x: 0, y: 0, width: 80, height: 22))
        host.addSubview(row)
        row.frame.origin = NSPoint(x: 20, y: 0)
        for slot in PrompterMenuBarRow.Slot.allCases {
            let center = NSPoint(x: row.frame.minX + PrompterMenuBarRow.frame(of: slot).midX, y: 11)
            XCTAssertTrue(host.hitTest(center) === row)
            XCTAssertEqual(PrompterMenuBarRow.slot(atX: PrompterMenuBarRow.frame(of: slot).midX, width: row.bounds.width), slot)
        }
        XCTAssertFalse(host.hitTest(NSPoint(x: 10, y: 11)) === row)
        XCTAssertNil(PrompterMenuBarRow.slot(atX: row.bounds.width, width: row.bounds.width))
        let through = PrompterMenuBarRow.frame(of: .clickThrough).midX
        XCTAssertFalse(prompter.clickThrough)
        // A release over a glyph with no press recorded in it (press began on the Hop icon) only consumes the click.
        items.notePress(at: NSPoint(x: -1, y: 11))
        XCTAssertTrue(items.handleButtonClick(at: NSPoint(x: through, y: 11), timestamp: 1))
        XCTAssertFalse(prompter.clickThrough)
        // Press in the other glyph, release in this one: nothing.
        items.notePress(at: NSPoint(x: PrompterMenuBarRow.frame(of: .play).midX, y: 11))
        XCTAssertTrue(items.handleButtonClick(at: NSPoint(x: through, y: 11), timestamp: 2))
        XCTAssertFalse(prompter.clickThrough)
        items.notePress(at: NSPoint(x: through, y: 11))
        XCTAssertTrue(items.handleButtonClick(at: NSPoint(x: through, y: 11), timestamp: 3))
        XCTAssertTrue(prompter.clickThrough)
        XCTAssertFalse(prompter.isPlaying)
        // The same event reaching both paths toggles once.
        items.notePress(at: NSPoint(x: through, y: 11))
        _ = items.handleButtonClick(at: NSPoint(x: through, y: 11), timestamp: 3)
        XCTAssertTrue(prompter.clickThrough)
    }

    func testMenuBarGlyphsAreAccessibilityButtons() {
        let prompter = make()
        let items = PrompterMenuBarItems(controller: prompter) { _ in }
        prompter.expand()
        let children = items.view.accessibilityChildren() as? [NSAccessibilityElement]
        XCTAssertEqual(children?.count, 2)
        XCTAssertEqual(children?.map { $0.accessibilityRole() }, [.button, .button])
        XCTAssertEqual(children?[1].accessibilityLabel(), PrompterCopy.text(.clickThrough, L10n.current))
        XCTAssertEqual(children?[1].accessibilityValue() as? Int, 0)
        XCTAssertTrue(children?[1].accessibilityPerformPress() ?? false)
        XCTAssertTrue(prompter.clickThrough)
        XCTAssertEqual(children?[1].accessibilityValue() as? Int, 1)
    }

    func testCollapseAndCloseTakeTheCurrentPlaceFirst() {
        let prompter = make()
        let window = CountingWindow()
        window.onReportPlace = { [unowned prompter] in prompter.report(offset: 50, progress: 0.5) }
        prompter.windowing = window
        prompter.expand()
        prompter.report(offset: 10, progress: 0.1)
        prompter.collapse()
        XCTAssertEqual(prompter.progress, 0.5, accuracy: 0.0001)
        prompter.expand()
        prompter.report(offset: 10, progress: 0.2)
        prompter.rememberPlaceOnQuit()
        XCTAssertEqual(prompter.progress, 0.5, accuracy: 0.0001)
    }

    func testSideBarGivesWayToARightHandGrip() {
        XCTAssertEqual(PrompterPanelView.sideProgressReserve(gripped: false, clearance: 0), 0)
        XCTAssertEqual(PrompterPanelView.sideProgressReserve(gripped: true, clearance: 0),
                       PrompterPanelView.gripReach - PrompterPanelView.sideProgressInset)
        XCTAssertEqual(PrompterPanelView.sideProgressReserve(gripped: true, clearance: 37), 0)
    }

    func testClickThroughMenuBarImageDiffersWhenOn() {
        let off = PrompterMenuBarItems.clickThroughImage(on: false, label: "x")
        let on = PrompterMenuBarItems.clickThroughImage(on: true, label: "x")
        XCTAssertNotNil(off)
        XCTAssertNotNil(on)
        XCTAssertNotEqual(off?.tiffRepresentation, on?.tiffRepresentation)
    }

    func testIslandFlaresIntoTheTopEdgeAndRoundsOnlyAtTheBottom() {
        let rect = CGRect(x: 0, y: 0, width: 700, height: 300)
        let path = PrompterGeometry.notchPath(in: rect, bottomRadius: 26)
        let s = PrompterGeometry.shoulder
        XCTAssertEqual(path.boundingBoxOfPath.width, rect.width, accuracy: 0.5)
        // The shoulders fill the top corners but leave the window's sides empty below them.
        XCTAssertTrue(path.contains(CGPoint(x: s / 2, y: rect.maxY - 0.5)))
        XCTAssertFalse(path.contains(CGPoint(x: 1, y: rect.maxY - s - 2)))
        XCTAssertFalse(path.contains(CGPoint(x: rect.maxX - 1, y: rect.midY)))
        XCTAssertTrue(path.contains(CGPoint(x: s + 1, y: rect.midY)))
        // The bottom corners are rounded.
        XCTAssertFalse(path.contains(CGPoint(x: s + 1, y: 1)))
        XCTAssertTrue(path.contains(CGPoint(x: rect.midX, y: 1)))
    }

    func testSideProgressThumbIsTheShareInViewAndFollowsProgress() {
        XCTAssertNil(PrompterPanelView.sideProgressThumb(track: 100, progress: 0, viewport: 200, range: 0))
        // A short script still scrolls a little, so the bar shows.
        XCTAssertNotNil(PrompterPanelView.sideProgressThumb(track: 100, progress: 0, viewport: 200, range: 39))
        let start = PrompterPanelView.sideProgressThumb(track: 100, progress: 0, viewport: 200, range: 600)
        XCTAssertEqual(start?.height ?? 0, 25, accuracy: 0.0001)
        XCTAssertEqual(start?.top ?? -1, 0, accuracy: 0.0001)
        let end = PrompterPanelView.sideProgressThumb(track: 100, progress: 1, viewport: 200, range: 600)
        XCTAssertEqual(end?.top ?? 0, 75, accuracy: 0.0001)
        let long = PrompterPanelView.sideProgressThumb(track: 100, progress: 0.5, viewport: 100, range: 100_000)
        XCTAssertEqual(long?.height ?? 0, 12, accuracy: 0.0001)
    }

    func testAnInstalledFamilyIsUsedAndAMissingOneFallsBackToThePreset() {
        var look = PrompterAppearance()
        look.font = .sfMono
        look.fontFamily = "Georgia"
        XCTAssertEqual(PrompterFontFactory.make(look, languageCode: "en", traditional: false).familyName, "Georgia")
        look.fontFamily = "No Such Family 42"
        let fallback = PrompterFontFactory.make(look, languageCode: "en", traditional: false)
        XCTAssertTrue(fallback.isFixedPitch, "a family that is gone falls back to the chosen preset")
        XCTAssertEqual(PrompterFontFactory.effective(look).fontFamily, "", "settings show what is drawn")
    }

    func testLookMenuChipsFitTheMenuInEveryLanguage() {
        let room = PrompterLookMenu.width - 32
        for language in AppLanguage.allCases {
            let rows: [(String, AnyView)] = [
                ("style", AnyView(PrompterChoices(title: "", options: PrompterStyle.allCases, selected: .island,
                                                  name: { PrompterCopy.styleName($0, language) }, id: { _ in "" }) { _ in })),
                ("tone", AnyView(PrompterChoices(title: "", options: PrompterTone.allCases, selected: .dark,
                                                 name: { PrompterCopy.toneName($0, language) }, id: { _ in "" }) { _ in })),
            ]
            for (name, row) in rows {
                let width = NSHostingView(rootView: row.fixedSize()).fittingSize.width
                XCTAssertLessThanOrEqual(width, room, "\(language.rawValue) \(name)")
            }
        }
    }

    func testAThinnerBackgroundHasAFainterEdge() {
        var look = PrompterAppearance()
        look.style = .glass
        look.dim = 100
        let dense = PrompterPanelView.glassEdge(look)
        look.dim = 20
        let thin = PrompterPanelView.glassEdge(look)
        XCTAssertLessThan(thin.hairline, dense.hairline)
        XCTAssertLessThan(thin.sheen, dense.sheen)
    }

    func testALightTintTakesDarkText() {
        var look = PrompterAppearance()
        look.style = .glass
        look.tone = .light
        var white: CGFloat = 1
        PrompterPanelView.ink(look).usingColorSpace(.deviceGray)?.getWhite(&white, alpha: nil)
        XCTAssertLessThan(white, 0.2)
        look.dim = PrompterAppearance.dimRange.lowerBound
        XCTAssertEqual(PrompterPanelView.glassTint(look).alphaComponent, 0, accuracy: 0.001, "no fill leaves only the text")
        look.style = .island
        XCTAssertEqual(PrompterPanelView.ink(look), PrompterPanelView.ink({ var glass = look; glass.style = .glass; return glass }()),
                       "the Island takes the tone too")
        look.tone = .dark
        XCTAssertEqual(PrompterPanelView.ink(look), .white)
        look.style = .glass
        look.dim = PrompterAppearance.dimRange.upperBound
        XCTAssertEqual(PrompterPanelView.glassTint(look).alphaComponent, 1, accuracy: 0.001)
    }

    func testTextFadesTheSameAtBothEdgesFromTheVeryEdge() {
        let stops = PrompterPanelView.textMaskLocations(height: 200).map(\.doubleValue)
        let count = PrompterPanelView.edgeFade.count
        XCTAssertEqual(stops.count, count * 2)
        XCTAssertEqual(stops.first, 0)
        XCTAssertEqual(stops.last ?? 0, 1, accuracy: 0.0001)
        let band = PrompterPanelView.edgeFadeHeight / 200
        XCTAssertEqual(stops[count - 1], band, accuracy: 0.0001)
        XCTAssertEqual(stops[count], 1 - band, accuracy: 0.0001)
        for i in 0..<count {
            XCTAssertEqual(stops[i], 1 - stops[stops.count - 1 - i], accuracy: 0.0001)
        }
        XCTAssertEqual(stops, stops.sorted())
        let short = PrompterPanelView.textMaskLocations(height: 40).map(\.doubleValue)
        XCTAssertEqual(short, short.sorted())
        // Island at 120 pt under a 37 pt notch: the first line (34 pt) ends above the bottom fade.
        let viewport = 120.0 - 37
        let edge = PrompterPanelView.edgeFade(viewport: viewport)
        XCTAssertLessThanOrEqual(edge + 34, viewport - edge)
    }

    func testModuleOffClosesAndReleasesKeys() {
        let prompter = make()
        prompter.expand()
        moduleOn = false
        prompter.moduleActivationChanged()
        XCTAssertEqual(prompter.state, .closed)
        XCTAssertEqual(heldKeys.last, false)
        prompter.openKey()
        XCTAssertEqual(prompter.state, .closed)
    }

    func testSpeedStaysInRangeAndIsRemembered() {
        let prompter = make()
        prompter.expand()
        for _ in 0..<40 { prompter.faster() }
        XCTAssertEqual(prompter.speed, PrompterSpeed.maximum)
        for _ in 0..<40 { prompter.slower() }
        XCTAssertEqual(prompter.speed, PrompterSpeed.minimum)
        XCTAssertEqual(make().speed, PrompterSpeed.minimum)
    }

    func testSpeedKeysDoNothingWhenCollapsed() {
        let prompter = make()
        prompter.expand()
        prompter.collapse()
        prompter.fasterKey()
        XCTAssertEqual(prompter.speed, PrompterSpeed.standard)
    }

    func testPlayNeedsAScriptAndCollapsePauses() {
        let prompter = make()
        prompter.expand()
        prompter.togglePlay()
        XCTAssertFalse(prompter.isPlaying)
        let script = prompter.createScript(title: "a", text: "one two three")
        prompter.show(id: script!.id)
        prompter.togglePlay()
        XCTAssertTrue(prompter.isPlaying)
        prompter.collapse()
        XCTAssertFalse(prompter.isPlaying)
        prompter.expand()
        XCTAssertFalse(prompter.isPlaying)
    }

    func testReachingTheEndStopsAndPlayRestarts() {
        let prompter = make()
        let script = prompter.createScript(title: "a", text: "text")
        prompter.show(id: script!.id)
        prompter.report(offset: 100, progress: 1)
        prompter.togglePlay()
        XCTAssertTrue(prompter.isPlaying)
        XCTAssertEqual(prompter.progress, 0)
        prompter.report(offset: 100, progress: 1)
        prompter.reachedEnd()
        XCTAssertFalse(prompter.isPlaying)
        prompter.togglePlay()
        XCTAssertEqual(prompter.offset, 0)
    }

    func testScriptsCreateRenameDelete() throws {
        let prompter = make()
        let script = prompter.createScript(title: "Intro", text: "hello")!
        XCTAssertEqual(prompter.scripts.map(\.id), [script.id])
        prompter.show(id: script.id)
        let newID = try prompter.rename(id: script.id, to: "Outro")
        XCTAssertEqual(prompter.current?.id, newID)
        XCTAssertEqual(prompter.currentTitle, "Outro")
        try prompter.delete(id: newID)
        XCTAssertNil(prompter.current)
        XCTAssertTrue(prompter.scripts.isEmpty)
    }

    func testRestartAsksTheWindowToRewindOnce() {
        let prompter = make()
        let script = prompter.createScript(title: "a", text: "text")
        prompter.show(id: script!.id)
        XCTAssertTrue(prompter.takeRewindRequest())
        XCTAssertFalse(prompter.takeRewindRequest())
        prompter.report(offset: 80, progress: 0.5)
        prompter.restart()
        XCTAssertTrue(prompter.takeRewindRequest())
        XCTAssertEqual(prompter.offset, 0)
    }

    func testShowingTheCurrentScriptAgainRewindsIt() {
        let prompter = make()
        let script = prompter.createScript(title: "a", text: "text")
        prompter.show(id: script!.id)
        _ = prompter.takeRewindRequest()
        prompter.report(offset: 80, progress: 0.5)
        prompter.show(id: script!.id)
        XCTAssertTrue(prompter.takeRewindRequest())
    }

    func testPlayAtTheEndRewindsAndStarts() {
        let prompter = make()
        let script = prompter.createScript(title: "a", text: "text")
        prompter.show(id: script!.id)
        _ = prompter.takeRewindRequest()
        prompter.report(offset: 300, progress: 1)
        prompter.togglePlay()
        XCTAssertTrue(prompter.isPlaying)
        XCTAssertTrue(prompter.takeRewindRequest())
    }

    func testAnUnchangedTextIsNotWrittenBack() throws {
        let prompter = make()
        let script = prompter.createScript(title: "a", text: "hello")!
        let url = directory.appendingPathComponent(script.id + "." + PrompterLibrary.fileExtension)
        let old = Date(timeIntervalSince1970: 1_000_000)
        try FileManager.default.setAttributes([.modificationDate: old], ofItemAtPath: url.path)
        let model = PrompterScriptsModel(prompter: prompter)
        model.select(script.id)
        model.textChanged()
        model.flush()
        XCTAssertEqual(try FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date, old)
        model.text = "hello there"
        model.textChanged()
        model.flush()
        XCTAssertEqual(prompter.library.load(id: script.id)?.text, "hello there")
    }

    func testScriptsModelDeleteRemovesTheScriptAndItsSelection() throws {
        let prompter = make()
        let first = prompter.createScript(title: "a", text: "x")!
        let model = PrompterScriptsModel(prompter: prompter)
        model.select(first.id)
        model.delete(first.id)
        XCTAssertFalse(model.actionFailed)
        XCTAssertFalse(prompter.scripts.contains { $0.id == first.id })
        XCTAssertNil(prompter.library.load(id: first.id))
    }

    func testFailedDeleteAndRenameAreReported() throws {
        let prompter = make()
        let script = prompter.createScript(title: "a", text: "x")!
        let model = PrompterScriptsModel(prompter: prompter)
        model.select(script.id)
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: directory.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: directory.path) }
        model.delete(script.id)
        XCTAssertTrue(model.actionFailed)
        XCTAssertEqual(prompter.scripts.map(\.id), [script.id])
        model.renaming = script.id
        model.renameDraft = "b"
        model.commitRename()
        XCTAssertTrue(model.actionFailed)
        XCTAssertEqual(model.renaming, script.id)
    }

    func testCurrentScriptDeletedOutsideShowsNothing() throws {
        let prompter = make()
        let script = prompter.createScript(title: "x", text: "y")!
        prompter.show(id: script.id)
        prompter.collapse()
        try FileManager.default.removeItem(at: directory.appendingPathComponent(script.id + "." + PrompterLibrary.fileExtension))
        prompter.expand()
        XCTAssertNil(prompter.current)
    }

    func testRestoredPlaceIsTakenOnce() {
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let prompter = make()
        XCTAssertEqual(prompter.takeRestoredProgress(), 0.4)
        XCTAssertNil(prompter.takeRestoredProgress())
    }

    func testTheFirstOpenBringsASampleThatIsNotBroughtBackOnceDeleted() throws {
        defaults.removeObject(forKey: SettingsKey.prompterSampleSeeded)
        let prompter = make()
        prompter.expand()
        XCTAssertEqual(prompter.current?.id, PrompterCopy.text(.sampleTitle))
        XCTAssertEqual(prompter.current?.text, PrompterCopy.text(.sampleText))
        try prompter.delete(id: PrompterCopy.text(.sampleTitle))
        prompter.close()
        prompter.expand()
        XCTAssertNil(prompter.current)
        XCTAssertEqual(prompter.scripts, [])
    }

    func testOwnScriptsMeanNoSample() throws {
        defaults.removeObject(forKey: SettingsKey.prompterSampleSeeded)
        _ = try PrompterLibrary(directory: directory).create(title: "Mine", text: "x")
        let prompter = make()
        prompter.expand()
        XCTAssertNil(prompter.current)
        XCTAssertEqual(prompter.scripts.map(\.id), ["Mine"])
    }

    // MARK: Appearance

    func testAppearanceIsKeptAndComesBackOnTheNextLaunch() {
        let prompter = make()
        prompter.updateAppearance { $0.style = .glass; $0.size = 30; $0.dim = 80 }
        let again = make()
        XCTAssertEqual(again.appearance.style, .glass)
        XCTAssertEqual(again.appearance.size, 30)
        XCTAssertEqual(again.appearance.dim, 80)
    }

    func testStyleSwitchKeepsPlaceSpeedAndState() {
        let prompter = make()
        _ = prompter.createScript(title: "A", text: "one two three")
        prompter.show(id: "A")
        prompter.faster()
        prompter.report(offset: 120, progress: 0.4)
        let speed = prompter.speed
        for style in PrompterStyle.allCases {
            prompter.updateAppearance { $0.style = style }
            XCTAssertEqual(prompter.state, .expanded)
            XCTAssertEqual(prompter.speed, speed)
            XCTAssertEqual(prompter.offset, 120)
            XCTAssertEqual(prompter.progress, 0.4)
            XCTAssertEqual(prompter.current?.id, "A")
        }
    }

    func testAnOpenPanelIsRedrawnAtOnceOnAChange() {
        let prompter = make()
        let window = CountingWindow()
        prompter.windowing = window
        prompter.updateAppearance { $0.size = 40 }
        XCTAssertEqual(window.renders, 1)
        prompter.updateAppearance { $0.size = 40 }
        XCTAssertEqual(window.renders, 1, "a change that changes nothing draws nothing")
    }

    func testResetLookLeavesSpeedAndScriptsAlone() {
        let prompter = make()
        _ = prompter.createScript(title: "Keep", text: "text")
        prompter.faster()
        let speed = prompter.speed
        prompter.updateAppearance { $0.style = .glass; $0.readingLine = true; $0.weight = 700; $0.panelWidth = 800 }
        prompter.resetLook()
        XCTAssertEqual(prompter.appearance, PrompterAppearance())
        XCTAssertEqual(prompter.speed, speed)
        XCTAssertEqual(prompter.scripts.map(\.id), ["Keep"])
        XCTAssertEqual(make().appearance, PrompterAppearance())
    }
}

@MainActor
private final class CountingWindow: PrompterWindowing {
    var renders = 0
    var place: (offset: Double, progress: Double)?
    var onReportPlace: (() -> Void)?
    func render() { renders += 1 }
    func reportPlace() { onReportPlace?() }
}

@MainActor
final class PrompterScrollStripTests: XCTestCase {
    private func canvas() -> PrompterTextCanvas {
        let canvas = PrompterTextCanvas(frame: NSRect(x: 0, y: 0, width: 300, height: 200))
        let text = (1...200).map { "Line number \($0)" }.joined(separator: "\n")
        canvas.configure(text: text, font: .systemFont(ofSize: 20), lineHeight: 30, paragraphSpacing: 0,
                         rightToLeft: false, width: 300)
        return canvas
    }

    func testScrollMovesTheStripWithoutPaintingAgain() {
        let canvas = canvas()
        let origin = canvas.stripOrigin
        var offset = 0.0
        for _ in 0..<120 {
            offset += 0.13
            canvas.offset = offset
        }
        XCTAssertEqual(canvas.stripOrigin, origin, "a slow scroll inside the strip repaints nothing")
        XCTAssertEqual(canvas.strip.frame.origin.y, canvas.stripOrigin - offset, accuracy: 1e-9)
        XCTAssertNotEqual(canvas.strip.frame.origin.y.rounded(), canvas.strip.frame.origin.y, "the move keeps its fraction")
    }

    func testStripIsPaintedAgainAfterAQuarterViewport() {
        let canvas = canvas()
        let origin = canvas.stripOrigin
        canvas.offset = 120
        XCTAssertNotEqual(canvas.stripOrigin, origin)
        XCTAssertLessThanOrEqual(canvas.stripOrigin, canvas.offset)
        XCTAssertGreaterThanOrEqual(canvas.stripOrigin + canvas.strip.frame.height, canvas.offset + canvas.bounds.height)
    }
}

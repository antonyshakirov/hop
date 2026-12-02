import AppKit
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
        XCTAssertEqual(items.view.subviews.count, 2)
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

    func testClickThroughMenuBarImageDiffersWhenOn() {
        let off = PrompterMenuBarItems.clickThroughImage(on: false, label: "x")
        let on = PrompterMenuBarItems.clickThroughImage(on: true, label: "x")
        XCTAssertNotNil(off)
        XCTAssertNotNil(on)
        XCTAssertNotEqual(off?.tiffRepresentation, on?.tiffRepresentation)
    }

    func testIslandHoldsTheDimBehindTheTextAndFadesOnlyAtTheBottomEdge() {
        let island = PrompterPanelView.islandBackdropStops(dim: 0.8, topBlack: 37, height: 400)
        let stops = island.locations.map(\.doubleValue)
        XCTAssertEqual(stops.count, island.alphas.count)
        XCTAssertEqual(stops, stops.sorted())
        XCTAssertEqual(island.alphas.first ?? 0, 1)
        XCTAssertEqual(stops[1], 37.0 / 400, accuracy: 0.0001)
        XCTAssertEqual(island.alphas.last ?? 1, 0)
        XCTAssertEqual(stops.last ?? 0, 1, accuracy: 0.0001)
        // Between the eased top and the bottom band the dim holds, so the text sits on it.
        let fade = PrompterPanelView.backdropFadeHeight / 400
        let middle = zip(stops, island.alphas).filter { $0.0 > 37.0 / 400 + fade && $0.0 < 1 - fade }
        XCTAssertTrue(middle.isEmpty)
        let held = zip(stops, island.alphas).filter { abs($0.0 - (1 - fade)) < 0.0001 }.map(\.1)
        XCTAssertEqual(held.first ?? 0, 0.8, accuracy: 0.0001)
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

    func testLookMenuRowsShareOneWidthAndReportChanges() {
        var picked = -1, toggled: Bool?
        let picker = PrompterMenuStylePicker(labels: ["a", "b", "c", "d"], selected: 0) { picked = $0 }
        let toggle = PrompterMenuToggle(title: "side", isOn: true) { toggled = $0 }
        let action = PrompterMenuAction(title: "all") {}
        let slider = PrompterMenuSlider(title: "dim", range: 0...100, current: 50, format: { "\($0)" }) { _ in }
        XCTAssertEqual(Set([picker, toggle, action, slider].map(\.frame.width)), [PrompterMenuRow.width])
        picker.control.selectedSegment = 2
        picker.control.sendAction(picker.control.action, to: picker.control.target)
        XCTAssertEqual(picked, 2)
        toggle.toggle.state = .off
        toggle.toggle.sendAction(toggle.toggle.action, to: toggle.toggle.target)
        XCTAssertEqual(toggled, false)

        let mirrored = PrompterMenuToggle(title: "side", isOn: true) { _ in }
        mirrored.userInterfaceLayoutDirection = .rightToLeft
        mirrored.layoutSubtreeIfNeeded()
        XCTAssertLessThan(mirrored.toggle.frame.minX, PrompterMenuRow.width / 2, "right to left puts the switch on the left")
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
        prompter.report(offset: 120, progress: 0.4, remaining: 33)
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
        prompter.updateAppearance { $0.style = .haze; $0.weight = 700; $0.panelWidth = 800 }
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
    func render() { renders += 1 }
}

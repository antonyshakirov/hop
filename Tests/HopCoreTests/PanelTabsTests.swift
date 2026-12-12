import XCTest
@testable import HopCore

final class PanelTabsTests: XCTestCase {

    // MARK: - migrate

    func testMigrateBuildsFourTabLayout() {
        let model = PanelTabsModel.migrate(moduleOrder: ["timer", "awake", "clipboard"])

        XCTAssertEqual(model.tabs.count, 4)
        XCTAssertEqual(model.tabs[0].icon, "house")
        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "awake", "clipboard"])
        XCTAssertEqual(model.tabs[1].icon, "display")
        XCTAssertEqual(model.tabs[1].moduleKeys, ["system", "speedtest", "torrent", "network"],
                       "everything that reports shares the second space")
        XCTAssertEqual(model.tabs[2].icon, "clock")
        XCTAssertEqual(model.tabs[2].moduleKeys, ["tracker", "todos"])
        XCTAssertEqual(model.tabs[3].icon, "tray")
        XCTAssertEqual(model.tabs[3].moduleKeys, ["archive", "uninstall", "color"],
                       "what works on files shares the fourth space")
        XCTAssertEqual(model.inactive, [], "a fresh migrate has an empty inactive bucket")
    }

    // MARK: - inactive bucket

    // Models saved before the `inactive` field existed must keep decoding, with
    // an empty bucket — otherwise an update wipes everyone's spaces to migrate.
    func testDecodeOldJSONWithoutInactiveFieldYieldsEmptyBucket() {
        let json = """
        {"tabs":[
            {"id":"11111111-1111-1111-1111-111111111111","icon":"house","moduleKeys":["timer"]},
            {"id":"22222222-2222-2222-2222-222222222222","icon":"gauge","moduleKeys":["system"]}
        ]}
        """

        let model = PanelTabsModel.decode(json)

        XCTAssertNotNil(model)
        XCTAssertEqual(model?.inactive, [])
        XCTAssertEqual(model?.tabs.count, 2)
    }

    func testEncodedDecodeRoundTripsWithHiddenModules() {
        var model = PanelTabsModel.migrate(moduleOrder: ["timer", "awake"])
        model.setHidden("awake", hidden: true)

        let decoded = PanelTabsModel.decode(model.encoded())

        XCTAssertEqual(decoded, model)
        XCTAssertEqual(decoded?.hidden, ["awake"])
    }

    // The uniqueness invariant now spans tabs AND the inactive bucket.
    func testDecodeRejectsModuleInBothATabAndInactive() {
        let json = """
        {"tabs":[
            {"id":"11111111-1111-1111-1111-111111111111","icon":"house","moduleKeys":["timer"]}
        ],"inactive":["timer"]}
        """

        XCTAssertNil(PanelTabsModel.decode(json))
    }

    func testHidingLeavesTheModuleWhereItSits() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer", "awake"])
        var model = PanelTabsModel(tabs: [first])

        model.setHidden("awake", hidden: true)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "awake"])
        XCTAssertTrue(model.isHidden("awake"))
        XCTAssertFalse(model.isHidden("timer"))
    }

    func testShowingAgainIsTheExactOpposite() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        var model = PanelTabsModel(tabs: [first])
        let before = model

        model.setHidden("timer", hidden: true)
        model.setHidden("timer", hidden: false)

        XCTAssertEqual(model, before)
    }

    // Reactivation: moving an inactive module onto a tab lifts it out of the bucket.
    func testMoveModuleLiftsItOutOfInactive() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        var model = PanelTabsModel(tabs: [first], inactive: ["awake"])

        model.move(module: "awake", toTab: first.id)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "awake"])
        XCTAssertEqual(model.inactive, [])
    }

    func testMovingAHiddenModuleKeepsItHidden() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer", "awake"])
        let second = PanelTab(icon: "star", moduleKeys: [])
        var model = PanelTabsModel(tabs: [first, second])
        model.setHidden("awake", hidden: true)

        model.move(module: "awake", toTab: second.id)

        XCTAssertEqual(model.tabs[1].moduleKeys, ["awake"])
        XCTAssertTrue(model.isHidden("awake"), "the eye is the only thing that shows a module")
    }

    // A deactivated module must NOT be re-added to a tab by ensure — it is known.
    func testEnsureDoesNotReactivateInactiveModule() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        var model = PanelTabsModel(tabs: [first], inactive: ["awake"])

        model.ensure(modules: ["timer", "awake", "clipboard"])

        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "clipboard"])
        XCTAssertEqual(model.inactive, ["awake"], "awake stays inactive; only the unknown key lands on a tab")
    }

    // MARK: - addTab

    func testAddTabAppendsEmptyTabAndReturnsItsID() {
        var model = PanelTabsModel(tabs: [PanelTab(icon: "house", moduleKeys: ["timer"])])

        let newID = model.addTab(icon: "star")

        XCTAssertNotNil(newID)
        XCTAssertEqual(model.tabs.count, 2)
        XCTAssertEqual(model.tabs.last?.id, newID)
        XCTAssertEqual(model.tabs.last?.icon, "star")
        XCTAssertEqual(model.tabs.last?.moduleKeys, [])
    }

    func testAddTabReturnsNilAtCapAndLeavesModelUnchanged() {
        var model = PanelTabsModel(tabs: (0..<PanelTabsModel.maxTabs).map { PanelTab(icon: "tab\($0)", moduleKeys: []) })
        let before = model

        let result = model.addTab(icon: "extra")

        XCTAssertNil(result)
        XCTAssertEqual(model, before)
    }

    // MARK: - deleteTab

    func testDeleteTabAppendsItsModulesToTheSpaceOnItsLeft() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system"])
        let third = PanelTab(icon: "star", moduleKeys: ["clipboard"])
        var model = PanelTabsModel(tabs: [first, second, third])

        model.deleteTab(third.id)

        XCTAssertEqual(model.tabs.map(\.id), [first.id, second.id])
        XCTAssertEqual(model.tabs[1].moduleKeys, ["system", "clipboard"], "the neighbour, not the first space")
        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer"])
    }

    /// The modules keep the visibility they had: a space that goes away is not
    /// a reason to hide what was on it.
    func testDeleteTabHidesNothing() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system", "clipboard"])
        var model = PanelTabsModel(tabs: [first, second], hidden: ["clipboard"])

        model.deleteTab(second.id)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "system", "clipboard"])
        XCTAssertEqual(model.hidden, ["clipboard"])
    }

    func testDeleteFirstTabParksItsModulesOnWhatIsNowTheFirst() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system"])
        var model = PanelTabsModel(tabs: [first, second])

        model.deleteTab(first.id)

        XCTAssertEqual(model.tabs.map(\.id), [second.id])
        XCTAssertEqual(model.tabs[0].moduleKeys, ["system", "timer"])
        XCTAssertEqual(model.hidden, [])
    }

    func testDeleteTabIsNoOpOnLastRemainingTab() {
        let only = PanelTab(icon: "house", moduleKeys: ["timer"])
        var model = PanelTabsModel(tabs: [only])

        model.deleteTab(only.id)

        XCTAssertEqual(model.tabs, [only])
    }

    func testDeleteTabIsNoOpForUnknownID() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system"])
        var model = PanelTabsModel(tabs: [first, second])
        let before = model

        model.deleteTab(UUID())

        XCTAssertEqual(model, before)
    }

    // MARK: - moveTab

    func testMoveTabReordersTabs() {
        let a = PanelTab(icon: "a", moduleKeys: [])
        let b = PanelTab(icon: "b", moduleKeys: [])
        let c = PanelTab(icon: "c", moduleKeys: [])
        var model = PanelTabsModel(tabs: [a, b, c])

        model.moveTab(from: 0, to: 2)

        XCTAssertEqual(model.tabs.map(\.id), [b.id, c.id, a.id])
    }

    func testMoveTabIsNoOpForOutOfRangeIndices() {
        let a = PanelTab(icon: "a", moduleKeys: [])
        let b = PanelTab(icon: "b", moduleKeys: [])
        var model = PanelTabsModel(tabs: [a, b])
        let before = model

        model.moveTab(from: -1, to: 1)
        model.moveTab(from: 0, to: 5)

        XCTAssertEqual(model, before)
    }

    // MARK: - setIcon

    func testSetIconUpdatesMatchingTab() {
        let tab = PanelTab(icon: "house", moduleKeys: [])
        var model = PanelTabsModel(tabs: [tab])

        model.setIcon("star", tabID: tab.id)

        XCTAssertEqual(model.tabs[0].icon, "star")
    }

    func testSetIconIsNoOpForUnknownTabID() {
        let tab = PanelTab(icon: "house", moduleKeys: [])
        var model = PanelTabsModel(tabs: [tab])

        model.setIcon("star", tabID: UUID())

        XCTAssertEqual(model.tabs[0].icon, "house")
    }

    // MARK: - move(module:)

    func testMoveModuleRemovesFromSourceAndAppendsToTarget() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer", "awake"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system"])
        var model = PanelTabsModel(tabs: [first, second])

        model.move(module: "awake", toTab: second.id)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer"])
        XCTAssertEqual(model.tabs[1].moduleKeys, ["system", "awake"])
    }

    func testMoveModuleIsNoOpForUnknownModule() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system"])
        var model = PanelTabsModel(tabs: [first, second])
        let before = model

        model.move(module: "nonexistent", toTab: second.id)

        XCTAssertEqual(model, before)
    }

    func testMoveModuleIsNoOpForUnknownTab() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        var model = PanelTabsModel(tabs: [first])
        let before = model

        model.move(module: "timer", toTab: UUID())

        XCTAssertEqual(model, before)
    }

    func testMoveModuleAlreadyInDestinationTabLeavesSingleOccurrence() {
        let first = PanelTab(icon: "house", moduleKeys: ["awake"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["timer", "system"])
        var model = PanelTabsModel(tabs: [first, second])

        model.move(module: "timer", toTab: second.id)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["awake"])
        XCTAssertEqual(model.tabs[1].moduleKeys, ["system", "timer"])
    }

    // MARK: - reorder

    func testReorderMovesModuleWithinTab() {
        let tab = PanelTab(icon: "house", moduleKeys: ["timer", "awake", "clipboard"])
        var model = PanelTabsModel(tabs: [tab])

        model.reorder(module: "timer", inTab: tab.id, to: 2)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["awake", "clipboard", "timer"])
    }

    func testReorderClampsTargetIndexToValidBounds() {
        let tab = PanelTab(icon: "house", moduleKeys: ["timer", "awake", "clipboard"])
        var model = PanelTabsModel(tabs: [tab])

        model.reorder(module: "clipboard", inTab: tab.id, to: -5)
        XCTAssertEqual(model.tabs[0].moduleKeys, ["clipboard", "timer", "awake"])

        model.reorder(module: "clipboard", inTab: tab.id, to: 999)
        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "awake", "clipboard"])
    }

    func testReorderIsNoOpForUnknownModuleOrTab() {
        let tab = PanelTab(icon: "house", moduleKeys: ["timer"])
        var model = PanelTabsModel(tabs: [tab])
        let before = model

        model.reorder(module: "nonexistent", inTab: tab.id, to: 0)
        model.reorder(module: "timer", inTab: UUID(), to: 0)

        XCTAssertEqual(model, before)
    }

    // MARK: - ensure

    func testEnsureAppendsOnlyMissingKeysToFirstTab() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system"])
        var model = PanelTabsModel(tabs: [first, second])

        model.ensure(modules: ["timer", "system", "clipboard"])

        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "clipboard"])
        XCTAssertEqual(model.tabs[1].moduleKeys, ["system"])
    }

    // The public init permits an empty model; ensure must not crash on tabs[0].
    func testEnsureIsNoOpOnEmptyModel() {
        var model = PanelTabsModel(tabs: [])

        model.ensure(modules: ["timer", "system"])

        XCTAssertTrue(model.tabs.isEmpty)
        XCTAssertEqual(model.inactive, [])
    }

    // MARK: - applyDrop (settings-table drop resolver)

    func testApplyDropMovesModuleToTabAtIndex() {
        let a = PanelTab(icon: "a", moduleKeys: ["timer", "awake"])
        let b = PanelTab(icon: "b", moduleKeys: ["system", "clipboard"])
        var model = PanelTabsModel(tabs: [a, b])

        model.applyDrop(module: "timer", toTab: b.id, at: 1)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["awake"])
        XCTAssertEqual(model.tabs[1].moduleKeys, ["system", "timer", "clipboard"])
    }

    func testApplyDropKeepsAHiddenModuleHidden() {
        let a = PanelTab(icon: "a", moduleKeys: ["timer", "awake"])
        let b = PanelTab(icon: "b", moduleKeys: ["clipboard", "convert"])
        var model = PanelTabsModel(tabs: [a, b])
        model.setHidden("timer", hidden: true)

        model.applyDrop(module: "timer", toTab: b.id, at: 1)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["awake"])
        XCTAssertEqual(model.tabs[1].moduleKeys, ["clipboard", "timer", "convert"])
        XCTAssertTrue(model.isHidden("timer"))
    }

    func testApplyDropAtFirstIndex() {
        let a = PanelTab(icon: "a", moduleKeys: ["timer"])
        let b = PanelTab(icon: "b", moduleKeys: ["system", "clipboard"])
        var model = PanelTabsModel(tabs: [a, b])

        model.applyDrop(module: "timer", toTab: b.id, at: 0)

        XCTAssertEqual(model.tabs[1].moduleKeys, ["timer", "system", "clipboard"])
    }

    func testApplyDropAtLastIndexClamps() {
        let a = PanelTab(icon: "a", moduleKeys: ["timer"])
        let b = PanelTab(icon: "b", moduleKeys: ["system", "clipboard"])
        var model = PanelTabsModel(tabs: [a, b])

        model.applyDrop(module: "timer", toTab: b.id, at: 999)

        XCTAssertEqual(model.tabs[1].moduleKeys, ["system", "clipboard", "timer"])
    }

    // "awake" sits at index 1; dropping it back at index 1 (its own slot,
    // computed excluding itself) is a remove-then-insert that changes nothing.
    func testApplyDropOntoOwnSlotIsNoOp() {
        let a = PanelTab(icon: "a", moduleKeys: ["timer", "awake", "clipboard"])
        var model = PanelTabsModel(tabs: [a])
        let before = model

        model.applyDrop(module: "awake", toTab: a.id, at: 1)

        XCTAssertEqual(model, before)
    }

    // MARK: - tabID(containing:)

    func testTabIDContainingFindsOwningTab() {
        let first = PanelTab(icon: "house", moduleKeys: ["timer"])
        let second = PanelTab(icon: "gauge", moduleKeys: ["system"])
        let model = PanelTabsModel(tabs: [first, second])

        XCTAssertEqual(model.tabID(containing: "system"), second.id)
        XCTAssertNil(model.tabID(containing: "nonexistent"))
    }

    // MARK: - encode/decode

    func testEncodedDecodeRoundTrips() {
        let model = PanelTabsModel.migrate(moduleOrder: ["timer", "awake", "clipboard"])

        let raw = model.encoded()
        let decoded = PanelTabsModel.decode(raw)

        XCTAssertEqual(decoded, model)
    }

    func testDecodeGarbageReturnsNil() {
        XCTAssertNil(PanelTabsModel.decode("not json at all"))
        XCTAssertNil(PanelTabsModel.decode(""))
    }

    // A model exactly at the cap (maxTabs) must decode; one tab over must not.
    func testDecodeAcceptsMaxTabs() {
        let json = """
        {"tabs":[
            {"id":"11111111-1111-1111-1111-111111111111","icon":"a","moduleKeys":["m1"]},
            {"id":"22222222-2222-2222-2222-222222222222","icon":"b","moduleKeys":["m2"]},
            {"id":"33333333-3333-3333-3333-333333333333","icon":"c","moduleKeys":["m3"]},
            {"id":"44444444-4444-4444-4444-444444444444","icon":"d","moduleKeys":["m4"]}
        ]}
        """

        XCTAssertNotNil(PanelTabsModel.decode(json))
    }

    // Storage is UserDefaults, which a user can hand-edit, so well-formed
    // JSON that breaks the model's own invariants must not decode either.
    // Five tabs is now over the cap (maxTabs = 4) and must be rejected.
    func testDecodeRejectsTooManyTabs() {
        let json = """
        {"tabs":[
            {"id":"11111111-1111-1111-1111-111111111111","icon":"a","moduleKeys":["m1"]},
            {"id":"22222222-2222-2222-2222-222222222222","icon":"b","moduleKeys":["m2"]},
            {"id":"33333333-3333-3333-3333-333333333333","icon":"c","moduleKeys":["m3"]},
            {"id":"44444444-4444-4444-4444-444444444444","icon":"d","moduleKeys":["m4"]},
            {"id":"55555555-5555-5555-5555-555555555555","icon":"e","moduleKeys":["m5"]}
        ]}
        """

        XCTAssertNil(PanelTabsModel.decode(json))
    }

    func testDecodeRejectsDuplicateModuleKeyAcrossTabs() {
        let json = """
        {"tabs":[
            {"id":"11111111-1111-1111-1111-111111111111","icon":"house","moduleKeys":["timer"]},
            {"id":"22222222-2222-2222-2222-222222222222","icon":"gauge","moduleKeys":["timer"]}
        ]}
        """

        XCTAssertNil(PanelTabsModel.decode(json))
    }

    // MARK: - canonicalized (1.3.x → 1.4.0 layout, no opt-in)

    // The default upgrade: a 1.3.x board (post-`ensure`, so the new modules sit
    // active on the first tab) converges on the three canonical spaces, with the
    // tracker + to-dos VISIBLE together on the third — no banner, no opt-in.
    func testCanonicalizedDefaultStateGivesFourSpacesWithToolsLast() {
        let model = PanelTabsModel(tabs: [
            PanelTab(icon: "house", moduleKeys: ["timer", "awake", "clipboard", "system", "tracker", "todos"])
        ])

        let c = model.canonicalized()

        XCTAssertEqual(c.tabs.count, 4)
        XCTAssertEqual(c.tabs[0].icon, "house")
        XCTAssertEqual(c.tabs[0].moduleKeys, ["timer", "awake", "clipboard"])
        XCTAssertEqual(c.tabs[1].icon, "display")
        XCTAssertEqual(c.tabs[1].moduleKeys, ["system", "speedtest", "torrent", "network"])
        XCTAssertEqual(c.tabs[2].icon, "clock")
        XCTAssertEqual(c.tabs[2].moduleKeys, ["tracker", "todos"])
        XCTAssertEqual(c.tabs[3].icon, "tray")
        XCTAssertEqual(c.tabs[3].moduleKeys, ["archive", "uninstall", "color"])
        XCTAssertEqual(c.inactive, [])
    }

    // The monitor a 1.3.x user had turned OFF stays inactive after the update; no
    // "display" space is created for it. The new tracker + to-dos still appear
    // together, visible, on the clock space (now the last one).
    func testCanonicalizedKeepsInactiveMonitorHiddenAndStillShowsTrackerTodos() {
        let model = PanelTabsModel(
            tabs: [PanelTab(icon: "house", moduleKeys: ["timer", "clipboard", "tracker", "todos"])],
            inactive: ["system"]
        )

        let c = model.canonicalized()

        XCTAssertEqual(c.inactive, ["system"], "the monitor the user had off stays off")
        XCTAssertFalse(c.tabs.contains { $0.moduleKeys.contains("system") }, "no monitor row is created")
        // The reporting space still exists for the speed test and the torrents.
        XCTAssertEqual(c.tabs.count, 4)
        XCTAssertEqual(c.tabs[1].moduleKeys, ["speedtest", "torrent", "network"])
        XCTAssertEqual(c.tabs[2].icon, "clock")
        XCTAssertEqual(c.tabs[2].moduleKeys, ["tracker", "todos"], "the new modules are visible together")
        XCTAssertEqual(c.tabs.last?.icon, "tray")
    }

    // Canonicalization only rearranges what is ON a space — the inactive bucket
    // (its members AND their order) is returned untouched.
    func testCanonicalizedLeavesInactiveBucketUntouched() {
        let model = PanelTabsModel(
            tabs: [PanelTab(icon: "house", moduleKeys: ["timer", "tracker", "todos"])],
            inactive: ["torrent", "convert"]
        )

        let c = model.canonicalized()

        XCTAssertEqual(c.inactive, ["torrent", "convert"])
    }

    // A user's own extra space dissolves: its active modules fold into space 1 in
    // first-seen order, scanning the existing spaces front to back.
    func testCanonicalizedFoldsExtraSpacesIntoFirstInFirstSeenOrder() {
        let model = PanelTabsModel(tabs: [
            PanelTab(icon: "house", moduleKeys: ["timer"]),
            PanelTab(icon: "display", moduleKeys: ["system"]),
            PanelTab(icon: "clock", moduleKeys: ["tracker", "todos"]),
            PanelTab(icon: "star", moduleKeys: ["awake", "clipboard"])
        ])

        let c = model.canonicalized()

        XCTAssertEqual(c.tabs.count, 4)
        XCTAssertEqual(c.tabs[0].icon, "house")
        XCTAssertEqual(c.tabs[0].moduleKeys, ["timer", "awake", "clipboard"])
        XCTAssertEqual(c.tabs[1].moduleKeys, ["system", "speedtest", "torrent", "network"])
        XCTAssertEqual(c.tabs[2].moduleKeys, ["tracker", "todos"])
        XCTAssertEqual(c.tabs[3].moduleKeys, ["archive", "uninstall", "color"])
    }

    // Both time-management modules inactive → no clock space at all (their off
    // state is preserved), only the primary and, if active, the monitor space.
    func testCanonicalizedDropsClockSpaceWhenTrackerAndTodosBothInactive() {
        let model = PanelTabsModel(
            tabs: [PanelTab(icon: "house", moduleKeys: ["timer", "system"])],
            inactive: ["tracker", "todos"]
        )

        let c = model.canonicalized()

        XCTAssertEqual(c.tabs.count, 3)
        XCTAssertEqual(c.tabs[0].moduleKeys, ["timer"])
        XCTAssertEqual(c.tabs[1].moduleKeys, ["system", "speedtest", "torrent", "network"])
        XCTAssertEqual(c.tabs[2].moduleKeys, ["archive", "uninstall", "color"])
        XCTAssertFalse(c.tabs.contains { $0.moduleKeys.contains("tracker") || $0.moduleKeys.contains("todos") })
        XCTAssertEqual(c.inactive, ["tracker", "todos"])
    }

    // Fresh install unchanged: a freshly migrated model already has the canonical
    // shape, so canonicalizing it changes nothing structural, and a second pass is
    // stable (idempotent).
    func testCanonicalizedIsIdempotentOnFreshMigrate() {
        let fresh = PanelTabsModel.migrate(moduleOrder: ["timer", "awake", "clipboard"])

        let once = fresh.canonicalized()
        XCTAssertEqual(once.tabs.map(\.icon), fresh.tabs.map(\.icon))
        XCTAssertEqual(once.tabs.map(\.moduleKeys), fresh.tabs.map(\.moduleKeys))
        XCTAssertEqual(once.inactive, fresh.inactive)

        let twice = once.canonicalized()
        XCTAssertEqual(twice.tabs.map(\.moduleKeys), once.tabs.map(\.moduleKeys))
    }

    // Defensive: a caller-built empty model has no first-tab icon to keep, so
    // canonicalization is a no-op rather than a crash.
    func testCanonicalizedIsNoOpOnEmptyModel() {
        let model = PanelTabsModel(tabs: [])

        XCTAssertEqual(model.canonicalized(), model)
    }

    // MARK: - Forgetting a module that no longer exists

    func testRemovingAModuleTakesItOffItsTab() {
        var model = PanelTabsModel(tabs: [PanelTab(icon: "a", moduleKeys: ["timer", "apps:x"])])
        model.remove(module: "apps:x")
        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer"])
        XCTAssertTrue(model.inactive.isEmpty, "a deleted module is gone, not hidden")
    }

    func testRemovingAHiddenModuleEmptiesItOutOfTheBucket() {
        var model = PanelTabsModel(tabs: [PanelTab(icon: "a", moduleKeys: ["timer"])],
                                   inactive: ["apps:x"])
        model.remove(module: "apps:x")
        XCTAssertTrue(model.inactive.isEmpty)
        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer"])
    }

    func testRemovingAnUnknownModuleChangesNothing() {
        let original = PanelTabsModel(tabs: [PanelTab(icon: "a", moduleKeys: ["timer"])])
        var model = original
        model.remove(module: "apps:missing")
        XCTAssertEqual(model, original)
    }

    func testAModuleTheModelHasNeverSeenIsNotPlacedUntilItIsIntroduced() {
        var model = PanelTabsModel(tabs: [PanelTab(icon: "a", moduleKeys: ["timer"]),
                                          PanelTab(icon: "b", moduleKeys: [])])
        let second = model.tabs[1].id
        model.move(module: "apps:new", toTab: second)
        XCTAssertTrue(model.tabs[1].moduleKeys.isEmpty, "placing an unknown module is a no-op")

        model.ensure(modules: ["apps:new"])
        model.move(module: "apps:new", toTab: second)
        XCTAssertEqual(model.tabs[1].moduleKeys, ["apps:new"])
        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer"], "and it leaves the first tab as it was")
    }

    // MARK: - hidden

    func testInactiveBucketBecomesHiddenOnTheFirstSpace() {
        var model = PanelTabsModel(
            tabs: [PanelTab(icon: "house", moduleKeys: ["timer", "awake"])],
            inactive: ["color", "ocr"]
        )
        model.liftInactiveIntoHidden()

        XCTAssertTrue(model.inactive.isEmpty)
        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer", "awake", "color", "ocr"])
        XCTAssertEqual(model.hidden, ["color", "ocr"])
        XCTAssertFalse(model.isHidden("timer"))
    }

    func testHidingKeepsTheModuleOnItsSpace() {
        var model = PanelTabsModel(tabs: [PanelTab(icon: "house", moduleKeys: ["timer"])])
        model.setHidden("timer", hidden: true)

        XCTAssertEqual(model.tabs[0].moduleKeys, ["timer"])
        XCTAssertTrue(model.isHidden("timer"))

        model.setHidden("timer", hidden: false)
        XCTAssertFalse(model.isHidden("timer"))
    }

    func testHiddenSurvivesEncoding() throws {
        var model = PanelTabsModel(tabs: [PanelTab(icon: "house", moduleKeys: ["timer", "color"])])
        model.setHidden("color", hidden: true)

        let restored = try XCTUnwrap(PanelTabsModel.decode(model.encoded()))
        XCTAssertEqual(restored.hidden, ["color"])
    }

    func testModelsSavedBeforeHiddenExistedStillDecode() throws {
        let raw = """
        {"tabs":[{"id":"\(UUID().uuidString)","icon":"house","moduleKeys":["timer"]}],"inactive":["color"]}
        """
        let model = try XCTUnwrap(PanelTabsModel.decode(raw))

        XCTAssertTrue(model.hidden.isEmpty)
        XCTAssertEqual(model.inactive, ["color"])
    }

    func testHiddenModulesMustExistSomewhereInTheModel() {
        let raw = """
        {"tabs":[{"id":"\(UUID().uuidString)","icon":"house","moduleKeys":["timer"]}],"hidden":["ocr"]}
        """
        XCTAssertNil(PanelTabsModel.decode(raw), "a hidden module that sits nowhere is not a valid model")
    }

    func testRemovingAModuleForgetsThatItWasHidden() {
        var model = PanelTabsModel(tabs: [PanelTab(icon: "house", moduleKeys: ["apps:one"])])
        model.setHidden("apps:one", hidden: true)
        model.remove(module: "apps:one")

        XCTAssertTrue(model.hidden.isEmpty)
    }
}

// MARK: - Position memory (stage 2)

final class PanelTabsPlacementMemoryTests: XCTestCase {

    private func makeModel() -> PanelTabsModel {
        PanelTabsModel(tabs: [
            PanelTab(icon: "house", moduleKeys: ["clipboard"]),
            PanelTab(icon: "clock", moduleKeys: ["todos"]),
        ], inactive: ["tracker"])
    }

    func testRemoveCapturesPlacement() {
        var model = makeModel()
        model.remove(module: "todos")
        XCTAssertEqual(model.lastPlacement["todos"], ModulePlacement(tabID: model.tabs[1].id, index: 0))
    }

    func testRestorePutsModuleBackAtRememberedIndex() {
        var model = PanelTabsModel(tabs: [
            PanelTab(icon: "house", moduleKeys: ["clipboard"]),
            PanelTab(icon: "clock", moduleKeys: ["todos", "tracker"]),
        ])
        model.remove(module: "todos")                   // remembered index 0
        XCTAssertTrue(model.restoreToRememberedPlacement(module: "todos"))
        XCTAssertEqual(model.tabs[1].moduleKeys, ["todos", "tracker"])
        XCTAssertNil(model.lastPlacement["todos"])
    }

    func testRestoreClampsIntoShrunkSpace() {
        var model = makeModel()
        model.move(module: "tracker", toTab: model.tabs[1].id)
        model.reorder(module: "todos", inTab: model.tabs[1].id, to: 1)  // tracker, todos — index 1
        model.remove(module: "todos")
        model.remove(module: "tracker")                                 // space is now empty
        XCTAssertTrue(model.restoreToRememberedPlacement(module: "todos"))
        XCTAssertEqual(model.tabs[1].moduleKeys, ["todos"])             // clamped to 0, no crash
    }

    func testRestoreFallsBackToFirstSpaceWhenRememberedSpaceIsGone() {
        var model = makeModel()
        let clockID = model.tabs[1].id
        model.remove(module: "todos")              // remembers clock space
        model.deleteTab(clockID)                   // clock space dissolves
        XCTAssertTrue(model.restoreToRememberedPlacement(module: "todos"))
        XCTAssertTrue(model.tabs[0].moduleKeys.contains("todos"))
    }

    func testRestoreWithoutMemoryReturnsFalse() {
        var model = makeModel()
        XCTAssertFalse(model.restoreToRememberedPlacement(module: "color"))
    }

    func testExplicitMoveClearsMemory() {
        var model = makeModel()
        model.remove(module: "todos")
        model.inactive.append("todos")   // back in the catalog, off the spatial view
        model.move(module: "todos", toTab: model.tabs[0].id)
        XCTAssertNil(model.lastPlacement["todos"])
    }

    func testMemoryRoundTripsThroughEncoding() {
        var model = makeModel()
        model.remove(module: "todos")
        let decoded = PanelTabsModel.decode(model.encoded())
        XCTAssertEqual(decoded?.lastPlacement, model.lastPlacement)
    }

    func testLegacyEncodingWithoutMemoryDecodes() throws {
        // Models saved before lastPlacement existed must still load.
        var model = makeModel()
        model.remove(module: "todos")
        var object = try XCTUnwrap(
            JSONSerialization.jsonObject(with: Data(model.encoded().utf8)) as? [String: Any])
        XCTAssertNotNil(object.removeValue(forKey: "lastPlacement"))
        let stripped = try XCTUnwrap(
            String(data: JSONSerialization.data(withJSONObject: object), encoding: .utf8))
        XCTAssertNotNil(PanelTabsModel.decode(stripped))
    }
}

// MARK: - Visible-coordinate drops and tap-to-add (stage 3)

final class PanelTabsVisibleDropTests: XCTestCase {

    private func makeModel() -> PanelTabsModel {
        PanelTabsModel(tabs: [PanelTab(icon: "house", moduleKeys: ["a", "b", "c", "d"])])
    }

    func testVisibleKeysSkipHidden() {
        var model = makeModel()
        model.setHidden("b", hidden: true)
        XCTAssertEqual(model.visibleKeys(inTab: model.tabs[0].id), ["a", "c", "d"])
    }

    func testDropAtVisibleEndLandsBeforeTrailingHidden() {
        var model = makeModel()
        model.setHidden("d", hidden: true)   // a b c [d-hidden]
        model.move(module: "x", toTab: model.tabs[0].id)  // pretend x was placed then remove for the drop test
        model.remove(module: "x")
        model.inactive.append("x")
        model.applyDropAtVisibleIndex(module: "x", toTab: model.tabs[0].id, visibleIndex: 3)
        XCTAssertEqual(model.tabs[0].moduleKeys, ["a", "b", "c", "x", "d"])
    }

    func testDropAtVisibleIndexZeroSkipsLeadingHidden() {
        var model = makeModel()
        model.setHidden("a", hidden: true)   // [a-hidden] b c d
        model.inactive.append("x")
        model.applyDropAtVisibleIndex(module: "x", toTab: model.tabs[0].id, visibleIndex: 0)
        XCTAssertEqual(model.tabs[0].moduleKeys, ["a", "x", "b", "c", "d"])
    }

    func testDropBetweenVisibleKeysAccountsForInterleavedHidden() {
        var model = makeModel()
        model.setHidden("b", hidden: true)   // a [b-hidden] c d — visible: a c d
        model.inactive.append("x")
        // Drop at visible index 1 = between a and c in visible terms
        model.applyDropAtVisibleIndex(module: "x", toTab: model.tabs[0].id, visibleIndex: 1)
        XCTAssertEqual(model.tabs[0].moduleKeys, ["a", "b", "x", "c", "d"])
    }

    func testDropRepositionWithinSameColumn() {
        var model = makeModel()
        model.applyDropAtVisibleIndex(module: "a", toTab: model.tabs[0].id, visibleIndex: 2)
        // removing "a" first: b c d, insert at visible index 2 → b c a d
        XCTAssertEqual(model.tabs[0].moduleKeys, ["b", "c", "a", "d"])
    }

    func testPlaceRestoringMemoryUsesMemoryWhenPresent() {
        var model = makeModel()
        model.remove(module: "b")   // memory: tab0 index 1
        XCTAssertTrue(model.placeRestoringMemory(module: "b"))
        XCTAssertEqual(model.tabs[0].moduleKeys, ["a", "b", "c", "d"])
    }

    func testPlaceRestoringMemoryAppendsToFirstSpaceWithoutMemory() {
        var model = makeModel()
        model.inactive.append("x")
        XCTAssertTrue(model.placeRestoringMemory(module: "x"))
        XCTAssertEqual(model.tabs[0].moduleKeys.last, "x")
    }

    func testPlaceRestoringMemoryIsFalseWhenAlreadyPlaced() {
        var model = makeModel()
        XCTAssertFalse(model.placeRestoringMemory(module: "a"))
    }
}

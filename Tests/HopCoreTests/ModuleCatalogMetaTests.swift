import XCTest
@testable import HopCore

final class ModuleCatalogMetaTests: XCTestCase {

    func testScreenReadersCostScreen() {
        for module in ["ocr", "shot", "annotate"] {
            XCTAssertTrue(ModuleCatalogMeta.permissions(for: module).contains(.screen), module)
        }
    }

    func testEventTappersCostAccessibility() {
        XCTAssertTrue(ModuleCatalogMeta.permissions(for: "windows").contains(.accessibility))
        XCTAssertTrue(ModuleCatalogMeta.permissions(for: "keyboard").contains(.accessibility))
    }

    func testFreeModulesCostNothing() {
        for module in ["timer", "todos", "clipboard", "system"] {
            XCTAssertTrue(ModuleCatalogMeta.permissions(for: module).isEmpty, module)
        }
    }

    func testAdaptiveUnionCoversOnlyEnabled() {
        let perms = ModuleCatalogMeta.permissions(forEnabled: ["timer", "shot"])
        XCTAssertEqual(perms, [.screen])
        let none = ModuleCatalogMeta.permissions(forEnabled: ["timer", "todos"])
        XCTAssertEqual(none, [])
    }

    func testAdaptiveOrderingIsStable() {
        let perms = ModuleCatalogMeta.permissions(forEnabled: ["sound", "windows", "shot"])
        XCTAssertEqual(perms, [.accessibility, .screen, .microphone])
    }

    func testEveryCatalogModuleDecides() {
        // The meta tables don't have to cover every module — absence means
        // free/manual — but they must never name a module the catalog dropped.
        let ids = Set(ModuleCatalog.allIDs)
        for key in ModuleCatalogMeta.permissionNeeds.keys {
            XCTAssertTrue(ids.contains(key), "permission row for unknown module \(key)")
        }
        for key in ModuleCatalogMeta.agentControllable {
            XCTAssertTrue(ids.contains(key), "automation row for unknown module \(key)")
        }
    }

    func testShortcutOptInExcludesZonesAndKeyless() {
        XCTAssertFalse(ModuleCatalogMeta.hasShortcutOptIn("windows"))
        XCTAssertFalse(ModuleCatalogMeta.hasShortcutOptIn("todos"))   // no open action
        XCTAssertTrue(ModuleCatalogMeta.hasShortcutOptIn("timer"))
    }
}

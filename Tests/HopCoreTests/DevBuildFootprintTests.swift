import XCTest
@testable import HopCore

final class DevBuildFootprintTests: XCTestCase {
    func testOwnsOnlyTheDevIdentifier() {
        XCTAssertTrue(DevBuildFootprint.owns("com.antonshakirov.minimo.dev"))
        XCTAssertTrue(DevBuildFootprint.owns("com.antonshakirov.minimo.dev.plist"))
        XCTAssertTrue(DevBuildFootprint.owns("com.antonshakirov.minimo.dev.keyboardcheck20261106"))
        XCTAssertTrue(DevBuildFootprint.owns("com.antonshakirov.minimo.dev.savedState"))
        for production in ["com.antonshakirov.minimo", "com.antonshakirov.minimo.plist",
                           "com.antonshakirov.minimo.netfilter", "com.antonshakirov.minimo.devices",
                           "com.antonshakirov.minimo.plugin-runtime", "Hop", "Hop Dev Cleanup"] {
            XCTAssertFalse(DevBuildFootprint.owns(production), production)
        }
    }

    func testLeftoversSkipProductionFiles() throws {
        let library = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: library) }
        let entries = ["Preferences/com.antonshakirov.minimo.dev.plist", "Preferences/com.antonshakirov.minimo.plist",
                       "Application Support/com.antonshakirov.minimo.dev/last-launch",
                       "Application Support/com.antonshakirov.minimo/settings",
                       "Caches/com.antonshakirov.minimo.dev/cache", "Caches/com.antonshakirov.minimo/cache",
                       "Containers/com.antonshakirov.minimo.dev.plugin-runtime/Data",
                       "Containers/com.antonshakirov.minimo.plugin-runtime/Data",
                       "Application Scripts/com.antonshakirov.minimo.dev.plugin-runtime/x"]
        for entry in entries {
            let url = library.appendingPathComponent(entry)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data().write(to: url)
        }
        let found = DevBuildFootprint.leftovers(library: library).map { $0.path.replacingOccurrences(of: library.path + "/", with: "") }
        XCTAssertEqual(Set(found), ["Preferences/com.antonshakirov.minimo.dev.plist",
                                    "Application Support/com.antonshakirov.minimo.dev",
                                    "Caches/com.antonshakirov.minimo.dev",
                                    "Application Scripts/com.antonshakirov.minimo.dev.plugin-runtime"])
    }

    func testFilterActiveIgnoresProductionAndVersionsWaitingForRestart() {
        let production = "*\t*\tTEAM\tcom.antonshakirov.minimo.netfilter (2.3.2/1)\tHop\t[activated enabled]"
        let waiting = "\t\tTEAM\tcom.antonshakirov.minimo.dev.netfilter (2.5.7/1)\tHop Dev\t[terminated waiting to uninstall on reboot]"
        let running = "*\t*\tTEAM\tcom.antonshakirov.minimo.dev.netfilter (2.5.8/1)\tHop Dev\t[activated enabled]"
        XCTAssertFalse(DevBuildFootprint.filterActive(in: [production, waiting].joined(separator: "\n")))
        XCTAssertTrue(DevBuildFootprint.filterActive(in: [production, waiting, running].joined(separator: "\n")))
    }
}

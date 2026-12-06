import XCTest
@testable import HopToolKit

final class ToolManifestTests: XCTestCase {
    func testCapabilityRawValuesAreWireCompatibleWithPluginCapabilities() {
        XCTAssertEqual(ToolCapability.uiTheme.rawValue, "ui.theme")
        XCTAssertEqual(ToolCapability.uiPanel.rawValue, "ui.panel")
        XCTAssertEqual(ToolCapability.timerRead.rawValue, "timer.read")
        XCTAssertEqual(ToolCapability.timerControl.rawValue, "timer.control")
        XCTAssertEqual(ToolCapability.systemRead.rawValue, "system.read")
        XCTAssertEqual(Set(ToolCapability.allCases).count, 13)
    }

    func testValidManifestRoundTripsThroughCodable() throws {
        let manifest = ToolManifest(
            id: "hop.timer",
            version: "1.2.3",
            apiVersion: 1,
            capabilities: [.timerRead, .timerControl],
            entry: "TimerTool",
            kind: .swift
        )
        XCTAssertNoThrow(try manifest.validate())
        let decoded = try JSONDecoder().decode(ToolManifest.self, from: JSONEncoder().encode(manifest))
        XCTAssertEqual(decoded, manifest)
    }

    func testManifestRejectsDuplicateCapabilities() {
        let manifest = ToolManifest(
            id: "hop.timer",
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.timerRead, .timerRead],
            entry: "TimerTool",
            kind: .swift
        )
        XCTAssertThrowsError(try manifest.validate()) { error in
            guard case ToolError.invalidManifest = error else { return XCTFail("unexpected error: \(error)") }
        }
    }

    func testManifestRejectsMalformedIdentityAndVersion() {
        let badID = ToolManifest(id: "Hop", version: "1.0.0", apiVersion: 1, capabilities: [], entry: "x", kind: .manifest)
        XCTAssertThrowsError(try badID.validate())
        let badVersion = ToolManifest(id: "hop", version: "1.0", apiVersion: 1, capabilities: [], entry: "x", kind: .manifest)
        XCTAssertThrowsError(try badVersion.validate())
    }

    func testToolViewTreeRoundTripsThroughCodable() throws {
        let view = ToolView(kind: .column, children: [
            .text("Timer", style: "title"),
            .button("Start", action: "timer.start"),
        ])
        let decoded = try JSONDecoder().decode(ToolView.self, from: JSONEncoder().encode(view))
        XCTAssertEqual(decoded, view)
    }
}

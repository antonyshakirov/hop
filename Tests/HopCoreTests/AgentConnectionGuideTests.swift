import XCTest
@testable import HopCore

final class AgentConnectionGuideTests: XCTestCase {
    private let plain = "/Applications/Hop.app/Contents/MacOS/hopctl"
    private let awkward = "/Users/o'neil/My Apps/Hop.app/Contents/MacOS/hopctl"

    func testEveryProgramHasANonEmptyInstruction() {
        for client in AgentClient.allCases {
            let connection = AgentConnectionGuide.connection(for: client, hopctlPath: plain)
            XCTAssertFalse(connection.text.isEmpty, "\(client)")
            if case .file(let path) = connection.placement { XCTAssertFalse(path.isEmpty, "\(client)") }
            if case .menu(let place) = connection.placement { XCTAssertFalse(place.isEmpty, "\(client)") }
        }
    }

    func testOnlyOtherHasNoProductName() {
        for client in AgentClient.allCases {
            XCTAssertEqual(client.displayName == nil, client == .other, "\(client)")
        }
    }

    func testAnApostropheAndASpaceInThePathAreEscapedInEveryCommand() {
        let quoted = #"'/Users/o'\''neil/My Apps/Hop.app/Contents/MacOS/hopctl'"#
        for client in AgentClient.allCases {
            let connection = AgentConnectionGuide.connection(for: client, hopctlPath: awkward)
            if connection.placement == .terminal {
                XCTAssertTrue(connection.text.contains(quoted), "\(client): \(connection.text)")
            }
        }
        XCTAssertTrue(AgentConnectionGuide.linkCommand(hopctlPath: awkward).contains(quoted))
    }

    func testTheLinkNeedsNoPasswordAndCreatesTheFolder() {
        let link = AgentConnectionGuide.linkCommand(hopctlPath: plain)
        XCTAssertEqual(link, "mkdir -p ~/.local/bin && ln -sf '\(plain)' ~/.local/bin/hopctl")
        XCTAssertFalse(link.contains("sudo"))
    }

    func testEveryJSONBlockIsValidAndRunsHopctlMcp() throws {
        for client in AgentClient.allCases {
            let connection = AgentConnectionGuide.connection(for: client, hopctlPath: awkward)
            if connection.placement == .terminal || client == .goose { continue }
            let object = try JSONSerialization.jsonObject(with: Data(connection.text.utf8)) as? [String: Any]
            let servers = try XCTUnwrap(object?.values.first as? [String: Any], "\(client)")
            let hop = try XCTUnwrap(servers["hop"] as? [String: Any], "\(client)")
            XCTAssertEqual(hop["command"] as? String, awkward, "\(client)")
            XCTAssertEqual(hop["args"] as? [String], ["mcp"], "\(client)")
        }
    }

    func testEachFormatUsesItsOwnTopLevelKey() throws {
        func topKey(_ client: AgentClient) throws -> String {
            let text = AgentConnectionGuide.connection(for: client, hopctlPath: plain).text
            let object = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
            return try XCTUnwrap(object.keys.first)
        }
        XCTAssertEqual(try topKey(.cursor), "mcpServers")
        XCTAssertEqual(try topKey(.vsCode), "servers")
        XCTAssertEqual(try topKey(.zed), "context_servers")
        XCTAssertEqual(try topKey(.other), "mcpServers")
    }

    func testVSCodeNamesTheTransport() throws {
        let text = AgentConnectionGuide.connection(for: .vsCode, hopctlPath: plain).text
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
        let hop = try XCTUnwrap((object["servers"] as? [String: Any])?["hop"] as? [String: Any])
        XCTAssertEqual(hop["type"] as? String, "stdio")
    }

    func testTheCommandsFollowEachProgramsDocumentedSyntax() {
        func text(_ client: AgentClient) -> String {
            AgentConnectionGuide.connection(for: client, hopctlPath: plain).text
        }
        XCTAssertEqual(text(.claudeCode), "claude mcp add --scope user hop -- '\(plain)' mcp")
        XCTAssertEqual(text(.codex), "codex mcp add hop -- '\(plain)' mcp")
        XCTAssertEqual(text(.geminiCLI), "gemini mcp add --scope user hop '\(plain)' mcp")
    }

    func testGooseBlockQuotesThePathAsAYAMLScalar() {
        let text = AgentConnectionGuide.connection(for: .goose, hopctlPath: awkward).text
        XCTAssertTrue(text.contains(#"cmd: "/Users/o'neil/My Apps/Hop.app/Contents/MacOS/hopctl""#))
        XCTAssertTrue(text.contains(#"args: ["mcp"]"#))
    }
}

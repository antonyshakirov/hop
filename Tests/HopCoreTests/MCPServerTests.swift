import XCTest
@testable import HopCore

private final class RecordingBridge: AgentBridgeClient {
    var performed: [(command: [String: Any], validateOnly: Bool)] = []
    var reply: [String: Any] = ["ok": true, "result": ["status": "applied"]]

    func perform(command: [String: Any], validateOnly: Bool) -> [String: Any] {
        performed.append((command, validateOnly))
        return reply
    }
    func state() -> [String: Any] { ["ok": true, "state": ["timer": "idle"]] }
    func capabilities() -> [String: Any] { ["ok": true, "capabilities": ["protocol": 2]] }
}

final class MCPServerTests: XCTestCase {
    private let bridge = RecordingBridge()
    private lazy var server = MCPServer(bridge: bridge)

    private func send(_ json: String) throws -> [String: Any] {
        let line = try XCTUnwrap(server.handle(line: json), "expected a reply")
        XCTAssertFalse(line.contains("\n"))
        return try XCTUnwrap(JSONSerialization.jsonObject(with: Data(line.utf8)) as? [String: Any])
    }

    private func errorCode(_ reply: [String: Any]) -> Int? { (reply["error"] as? [String: Any])?["code"] as? Int }

    private func call(_ name: String, _ arguments: String = "{}") throws -> [String: Any] {
        try send(#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"\#(name)","arguments":\#(arguments)}}"#)
    }

    func testInitializeEchoesASupportedProtocolVersion() throws {
        let reply = try send(#"{"jsonrpc":"2.0","id":7,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{}}}"#)
        let result = try XCTUnwrap(reply["result"] as? [String: Any])
        XCTAssertEqual(result["protocolVersion"] as? String, "2025-03-26")
        XCTAssertEqual((result["serverInfo"] as? [String: Any])?["name"] as? String, "hop")
        XCTAssertNotNil((result["capabilities"] as? [String: Any])?["tools"])
        XCTAssertEqual(reply["id"] as? Int, 7)
    }

    func testInitializeFallsBackForAnUnknownVersion() throws {
        let reply = try send(#"{"jsonrpc":"2.0","id":"a","method":"initialize","params":{"protocolVersion":"1999-01-01"}}"#)
        XCTAssertEqual((reply["result"] as? [String: Any])?["protocolVersion"] as? String, "2025-06-18")
        XCTAssertEqual(reply["id"] as? String, "a")
    }

    func testABooleanIDIsAnInvalidRequest() throws {
        let reply = try send(#"{"jsonrpc":"2.0","id":true,"method":"ping"}"#)
        XCTAssertEqual(errorCode(reply), -32600)
        XCTAssertTrue(reply["id"] is NSNull)
    }

    func testNotificationsGetNoReply() {
        XCTAssertNil(server.handle(line: #"{"jsonrpc":"2.0","method":"notifications/initialized"}"#))
        XCTAssertNil(server.handle(line: #"{"jsonrpc":"2.0","method":"nothing/known"}"#))
    }

    func testPingAnswersWithAnEmptyResult() throws {
        let reply = try send(#"{"jsonrpc":"2.0","id":2,"method":"ping"}"#)
        XCTAssertEqual((reply["result"] as? [String: Any])?.count, 0)
    }

    func testEveryToolListsASchemaAndADescription() throws {
        let reply = try send(#"{"jsonrpc":"2.0","id":3,"method":"tools/list"}"#)
        let tools = try XCTUnwrap((reply["result"] as? [String: Any])?["tools"] as? [[String: Any]])
        let names = tools.compactMap { $0["name"] as? String }
        XCTAssertEqual(Set(names).count, names.count)
        for expected in ["hop_state", "hop_capabilities", "hop_timer_start", "hop_timer_pause", "hop_timer_reset",
                         "hop_stopwatch_start", "hop_stopwatch_stop", "hop_todo_add", "hop_todo_complete",
                         "hop_todo_delete", "hop_tracker_start", "hop_tracker_stop", "hop_convert_image",
                         "hop_do", "hop_validate"] {
            XCTAssertTrue(names.contains(expected), expected)
        }
        for tool in tools {
            let schema = try XCTUnwrap(tool["inputSchema"] as? [String: Any])
            XCTAssertEqual(schema["type"] as? String, "object")
            XCTAssertNotNil(schema["properties"])
            XCTAssertFalse((tool["description"] as? String ?? "").isEmpty)
        }
    }

    func testEveryToolCommandSurvivesTheAppParser() throws {
        let id = UUID().uuidString.lowercased()
        let samples: [(String, String)] = [
            ("hop_timer_start", #"{"minutes":2,"seconds":5}"#), ("hop_timer_pause", "{}"), ("hop_timer_reset", "{}"),
            ("hop_stopwatch_start", "{}"), ("hop_stopwatch_stop", "{}"),
            ("hop_todo_add", #"{"text":"x","note":"n","important":true}"#),
            ("hop_todo_complete", #"{"id":"\#(id)"}"#), ("hop_todo_delete", #"{"id":"\#(id)"}"#),
            ("hop_tracker_start", #"{"task":"t"}"#), ("hop_tracker_stop", "{}"),
            ("hop_convert_image", #"{"paths":["/tmp/a.png"],"format":"jpeg","scale":0.5,"quality":0.7,"out":"/tmp"}"#),
            ("hop_do", #"{"verb":"prompter.play"}"#),
        ]
        for (name, arguments) in samples {
            bridge.performed.removeAll()
            let reply = try call(name, arguments)
            XCTAssertNil(reply["error"], name)
            let command = try XCTUnwrap(bridge.performed.first?.command, name)
            XCTAssertNoThrow(try AgentRequestBuilder.build(command: command), name)
        }
    }

    func testTimerMinutesAndSecondsBecomeOneDuration() throws {
        _ = try call("hop_timer_start", #"{"minutes":5,"seconds":30}"#)
        XCTAssertEqual(bridge.performed.first?.command["do"] as? String, "timer.start")
        XCTAssertEqual(bridge.performed.first?.command["seconds"] as? Int, 330)
    }

    func testGenericVerbMergesArgumentsAndValidateWritesNothing() throws {
        _ = try call("hop_validate", #"{"verb":"audio.master.mute","arguments":{"direction":"output","muted":true}}"#)
        let recorded = try XCTUnwrap(bridge.performed.first)
        XCTAssertTrue(recorded.validateOnly)
        XCTAssertEqual(recorded.command["do"] as? String, "audio.master.mute")
        XCTAssertEqual(recorded.command["muted"] as? Bool, true)
    }

    func testReadOnlyToolsNeverWriteARequest() throws {
        let state = try call("hop_state")
        XCTAssertEqual(((state["result"] as? [String: Any])?["isError"]) as? Bool, false)
        _ = try call("hop_capabilities")
        XCTAssertTrue(bridge.performed.isEmpty)
    }

    func testAnApplicationFailureIsAToolErrorNotAProtocolError() throws {
        bridge.reply = ["ok": false, "error": ["code": "validation_failed", "detail": "x"]]
        let reply = try call("hop_timer_start", #"{"seconds":0}"#)
        XCTAssertNil(reply["error"])
        let result = try XCTUnwrap(reply["result"] as? [String: Any])
        XCTAssertEqual(result["isError"] as? Bool, true)
        let content = try XCTUnwrap((result["content"] as? [[String: Any]])?.first)
        XCTAssertEqual(content["type"] as? String, "text")
        XCTAssertTrue((content["text"] as? String ?? "").contains("validation_failed"))
    }

    func testUnknownMethodIsMinus32601() throws {
        XCTAssertEqual(errorCode(try send(#"{"jsonrpc":"2.0","id":1,"method":"resources/list"}"#)), -32601)
    }

    func testMalformedJSONIsMinus32700WithANullID() throws {
        let reply = try send("{not json")
        XCTAssertEqual(errorCode(reply), -32700)
        XCTAssertTrue(reply["id"] is NSNull)
    }

    func testNonObjectMessageIsMinus32600() throws {
        XCTAssertEqual(errorCode(try send("[1,2]")), -32600)
    }

    func testBadArgumentsAreMinus32602() throws {
        let bad: [(String, String)] = [
            ("hop_timer_start", "{}"), ("hop_timer_start", #"{"seconds":"5"}"#), ("hop_timer_start", #"{"seconds":1.5}"#),
            ("hop_timer_start", #"{"seconds":true}"#), ("hop_timer_start", #"{"seconds":5,"extra":1}"#),
            ("hop_todo_add", "{}"), ("hop_todo_complete", #"{"id":"nope"}"#),
            ("hop_convert_image", #"{"paths":[]}"#), ("hop_convert_image", #"{"paths":[1]}"#),
            ("hop_do", #"{"verb":"nodot"}"#), ("hop_do", #"{"verb":"a.b","arguments":{"do":"x.y"}}"#),
            ("hop_state", #"{"x":1}"#), ("no_such_tool", "{}"),
        ]
        for (name, arguments) in bad {
            XCTAssertEqual(errorCode(try call(name, arguments)), -32602, "\(name) \(arguments)")
        }
        XCTAssertEqual(errorCode(try send(#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"hop_state","arguments":[]}}"#)), -32602)
        XCTAssertEqual(errorCode(try send(#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":[]}"#)), -32602)
        XCTAssertTrue(bridge.performed.isEmpty)
    }

    func testFileBridgeWritesARequestAndReadsTheResult() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("hop-mcp-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let bridge = FileAgentBridge(directory: dir, timeout: 0.3)

        let validated = bridge.perform(command: ["do": "timer.pause"], validateOnly: true)
        XCTAssertEqual(validated["valid"] as? Bool, true)
        XCTAssertFalse(FileManager.default.fileExists(atPath: dir.appendingPathComponent("agent-requests").path))

        let rejected = bridge.perform(command: ["do": "timer.start", "seconds": 0], validateOnly: false)
        XCTAssertEqual(rejected["ok"] as? Bool, false)

        let unanswered = bridge.perform(command: ["do": "timer.pause"], validateOnly: false)
        XCTAssertEqual(unanswered["status"] as? String, "unanswered")
        let written = try FileManager.default.contentsOfDirectory(atPath: dir.appendingPathComponent("agent-requests").path)
        XCTAssertEqual(written.count, 1)
        XCTAssertEqual(bridge.state()["ok"] as? Bool, false)
    }
}

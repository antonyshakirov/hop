import XCTest
@testable import HopCore

final class AgentRequestBuilderTests: XCTestCase {
    private func roundTrip(_ command: [String: Any]) throws -> AgentRequestV2 {
        let now = Date()
        let data = try AgentRequestBuilder.build(command: command, now: now)
        return try AgentRequestV2.parse(data, now: now.addingTimeInterval(1))
    }

    func testATimerRequestRoundTripsThroughTheAppParser() throws {
        let request = try roundTrip(["do": "timer.start", "seconds": 300])
        guard case .legacy(.timerStart(let seconds)) = request.command else { return XCTFail("wrong command") }
        XCTAssertEqual(seconds, 300)
    }

    func testATodoAddRoundTripsWithNoteAndImportance() throws {
        let request = try roundTrip(["do": "todo.add", "text": "write the thing", "note": "a note", "important": true])
        guard case .legacy(.todoAdd(let todo)) = request.command else { return XCTFail("wrong command") }
        XCTAssertEqual(todo.text, "write the thing")
        XCTAssertEqual(todo.note, "a note")
        XCTAssertTrue(todo.important)
    }

    func testAnInvalidCommandIsRejectedBeforeAnythingIsWritten() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["do": "timer.start", "seconds": 0])) { error in
            XCTAssertEqual((error as? AgentProtocolError)?.code, "invalid_duration")
        }
    }

    func testAnUnknownVerbIsRejectedBeforeAnythingIsWritten() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["do": "nonsense.verb"]))
    }

    func testACommandWithoutAVerbIsRejected() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["seconds": 5])) { error in
            XCTAssertEqual(error as? AgentRequestBuilder.BuildError, .missingField("do"))
        }
    }

    func testTheRequestCarriesTheAttestationConfirmation() throws {
        let data = try AgentRequestBuilder.build(command: ["do": "timer.pause"])
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let confirmation = root?["confirmation"] as? [String: Any]
        XCTAssertEqual(confirmation?["method"] as? String, "client_agent_attestation")
    }

    func testTheLifetimeStaysInsideTheCeiling() throws {
        let data = try AgentRequestBuilder.build(command: ["do": "timer.pause"])
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let iso = ISO8601DateFormatter()
        let created = iso.date(from: root?["createdAt"] as? String ?? "")!
        let expires = iso.date(from: root?["expiresAt"] as? String ?? "")!
        XCTAssertLessThanOrEqual(expires.timeIntervalSince(created), 600)
    }

    // MARK: - CLI argument shape

    func testTimerStartSugarExpands() throws {
        let command = try HopctlCommand.command(arguments: ["timer", "start", "300"])
        XCTAssertEqual(command?["do"] as? String, "timer.start")
        XCTAssertEqual(command?["seconds"] as? Int, 300)
    }

    func testTodoAddSugarExpandsFlags() throws {
        let command = try HopctlCommand.command(arguments: ["todo", "add", "write tests", "--note", "the note", "--important"])
        XCTAssertEqual(command?["text"] as? String, "write tests")
        XCTAssertEqual(command?["note"] as? String, "the note")
        XCTAssertEqual(command?["important"] as? Bool, true)
    }

    func testTodoCompleteRequiresAUUID() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: ["todo", "complete", "not-a-uuid"]))
    }

    func testTheGenericDoVerbTypesItsValues() throws {
        let command = try HopctlCommand.command(arguments: ["do", "audio.master.volume", "direction=output", "value=0.5"])
        XCTAssertEqual(command?["do"] as? String, "audio.master.volume")
        XCTAssertEqual(command?["direction"] as? String, "output")
        XCTAssertEqual(command?["value"] as? Double, 0.5)
    }

    func testGenericTypingKeepsBooleansAndIntegers() {
        XCTAssertEqual(HopctlCommand.typedValue("true") as? Bool, true)
        XCTAssertEqual(HopctlCommand.typedValue("42") as? Int, 42)
        XCTAssertEqual(HopctlCommand.typedValue("abc") as? String, "abc")
    }

    func testReadOnlyVerbsProduceNoCommand() throws {
        XCTAssertNil(try HopctlCommand.command(arguments: ["state"]))
        XCTAssertNil(try HopctlCommand.command(arguments: ["capabilities"]))
    }

    func testAGenericAudioCommandRoundTripsThroughTheAppParser() throws {
        let command = try HopctlCommand.command(arguments: ["do", "audio.master.mute", "direction=input", "muted=true"])!
        let request = try roundTrip(command)
        guard case .audio = request.command else { return XCTFail("wrong command") }
    }

    func testEmptyArgumentsThrow() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: [])) { error in
            XCTAssertEqual((error as? HopctlCommand.ParseError), .noVerb)
        }
    }
}

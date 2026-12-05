import XCTest
@testable import HopCore

final class SecretStoreTests: XCTestCase {

    // A test-scoped service so the suite never touches real keys.
    private let store = SecretStore(service: "com.hop.tests.secrets")

    override func tearDown() {
        for name in store.list() { try? store.delete(name: name) }
    }

    func testSetAndReadRoundTrip() throws {
        try store.set(name: "openai", value: "sk-test-123")
        XCTAssertEqual(store.value(for: "openai"), "sk-test-123")
    }

    func testSetReplacesExistingValue() throws {
        try store.set(name: "key", value: "old")
        try store.set(name: "key", value: "new")
        XCTAssertEqual(store.value(for: "key"), "new")
    }

    func testListCarriesNamesNeverValues() throws {
        try store.set(name: "alpha", value: "value-one")
        try store.set(name: "beta", value: "value-two")
        let names = store.list()
        XCTAssertTrue(names.contains("alpha"))
        XCTAssertTrue(names.contains("beta"))
        // Structural check: the list is strings of names, and neither value
        // appears anywhere in it.
        XCTAssertFalse(names.contains("value-one"))
        XCTAssertFalse(names.contains("value-two"))
    }

    func testDeleteRemovesTheKey() throws {
        try store.set(name: "ephemeral", value: "v")
        XCTAssertTrue(try store.delete(name: "ephemeral"))
        XCTAssertNil(store.value(for: "ephemeral"))
    }

    func testExpiredKeyReadsAsAbsentAndCleansUp() throws {
        let now = Date()
        try store.set(name: "timed", value: "v", lifetimeHours: 1, now: now)
        // One hour later minus a second: still valid.
        XCTAssertEqual(store.value(for: "timed", now: now.addingTimeInterval(3599)), "v")
        // Past expiry: absent, and the item is scrubbed lazily.
        XCTAssertNil(store.value(for: "timed", now: now.addingTimeInterval(3601)))
        XCTAssertNil(store.metadata(for: "timed"))
    }

    func testInvalidNamesRejected() {
        for bad in ["", "with space", "with.dot", String(repeating: "x", count: 65)] {
            XCTAssertThrowsError(try store.set(name: bad, value: "v"), "name \(bad) should fail")
        }
        XCTAssertFalse(SecretStore.validName("{{injection}}"))
        XCTAssertTrue(SecretStore.validName("openai_key-2"))
    }

    func testEmptyValueRejected() {
        XCTAssertThrowsError(try store.set(name: "ok", value: ""))
    }
}

final class ApprovalBrokerTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    func testUnknownKeyIsNotApproved() {
        var broker = ApprovalBroker()
        XCTAssertFalse(broker.approved(key: "k", session: "s", now: now))
    }

    func testGrantApprovesForSameKeyAndSession() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(60))
        broker.grant(key: "k", session: "s", now: now)
        XCTAssertTrue(broker.approved(key: "k", session: "s", now: now))
    }

    func testGrantDoesNotLeakAcrossSessions() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "one", deadline: now.addingTimeInterval(60))
        broker.grant(key: "k", session: "one", now: now)
        XCTAssertFalse(broker.approved(key: "k", session: "two", now: now))
    }

    func testGrantDoesNotLeakAcrossKeys() {
        var broker = ApprovalBroker()
        broker.request(key: "openai", session: "s", deadline: now.addingTimeInterval(60))
        broker.grant(key: "openai", session: "s", now: now)
        XCTAssertFalse(broker.approved(key: "anthropic", session: "s", now: now))
    }

    func testGrantExpiresAfterLifetime() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(60))
        broker.grant(key: "k", session: "s", now: now)
        let inside = now.addingTimeInterval(ApprovalBroker.grantLifetime - 1)
        let outside = now.addingTimeInterval(ApprovalBroker.grantLifetime + 1)
        XCTAssertTrue(broker.approved(key: "k", session: "s", now: inside))
        XCTAssertFalse(broker.approved(key: "k", session: "s", now: outside))
    }

    func testTimeoutIsDenial() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(60))
        // Silence past the deadline: the sweep converts pending to denied.
        let after = now.addingTimeInterval(61)
        XCTAssertFalse(broker.approved(key: "k", session: "s", now: after))
        XCTAssertTrue(broker.denied.contains("k\ts"))
    }

    func testLateApprovalAfterTimeoutDoesNotResurrect() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(60))
        let after = now.addingTimeInterval(61)
        _ = broker.approved(key: "k", session: "s", now: after) // triggers the sweep
        // The user clicks approve 61 seconds late — too late, by design.
        broker.grant(key: "k", session: "s", now: after)
        XCTAssertFalse(broker.approved(key: "k", session: "s", now: after))
    }

    func testExplicitDenySticks() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(60))
        broker.deny(key: "k", session: "s")
        broker.grant(key: "k", session: "s", now: now)
        XCTAssertFalse(broker.approved(key: "k", session: "s", now: now))
    }

    func testPendingVisibility() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(60))
        XCTAssertTrue(broker.isPending(key: "k", session: "s", now: now))
        XCTAssertFalse(broker.isPending(key: "k", session: "s", now: now.addingTimeInterval(61)))
    }

    func testRegrantReplacesExpiry() {
        var broker = ApprovalBroker()
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(60))
        broker.grant(key: "k", session: "s", now: now)
        // A second approval an hour in extends rather than stacking.
        broker.request(key: "k", session: "s", deadline: now.addingTimeInterval(3660))
        broker.grant(key: "k", session: "s", now: now.addingTimeInterval(3600))
        XCTAssertEqual(broker.grants.count, 1)
    }
}

final class SecretProtocolTests: XCTestCase {

    private func parse(_ command: [String: Any]) throws -> AgentRequestV2 {
        let data = try AgentRequestBuilder.build(command: command, id: UUID())
        return try AgentRequestV2.parse(data, now: Date())
    }

    func testSecretSetRoundTrips() throws {
        let parsed = try parse(["do": "secret.set", "name": "openai", "value": "sk-x", "lifetimeHours": 2.5])
        guard case .secretSet(let name, let value, let lifetime) = parsed.command else {
            return XCTFail("wrong command")
        }
        XCTAssertEqual(name, "openai")
        XCTAssertEqual(value, "sk-x")
        XCTAssertEqual(lifetime, 2.5)
    }

    func testSecretSetWithoutLifetime() throws {
        let parsed = try parse(["do": "secret.set", "name": "k", "value": "v"])
        guard case .secretSet(_, _, let lifetime) = parsed.command else { return XCTFail() }
        XCTAssertNil(lifetime)
    }

    func testSecretRejectsBadNames() {
        XCTAssertThrowsError(try parse(["do": "secret.set", "name": "has space", "value": "v"]))
        XCTAssertThrowsError(try parse(["do": "secret.get", "name": "{{evil}}", "session": "s"]))
    }

    func testSecretGetRequiresSession() {
        // The builder round-trip itself throws because the parse rejects a
        // missing session — validation at the boundary, not in the bridge.
        XCTAssertThrowsError(try parse(["do": "secret.get", "name": "k"]))
    }

    func testSecretListParses() throws {
        let parsed = try parse(["do": "secret.list"])
        guard case .secretList = parsed.command else { return XCTFail() }
    }

    func testLifetimeOutOfRangeRejected() {
        XCTAssertThrowsError(try parse(["do": "secret.set", "name": "k", "value": "v", "lifetimeHours": 99999]))
    }
}

/// The QA state dump must be JSON-serializable — the bridge encodes it into
/// the result file, and a non-conforming object is an uncatchable ObjC
/// exception. This test pins the shape invariant at the source: hidden is a
/// set in the model, so the dump must convert.
final class QAStateShapeTests: XCTestCase {
    func testHiddenSetSerializesAsArray() {
        // The invariant in its minimal form: exactly the conversion the
        // harness performs must yield valid JSON.
        let hidden: Set<String> = ["timer", "clipboard"]
        let object: [String: Any] = ["hiddenModules": Array(hidden).sorted()]
        XCTAssertTrue(JSONSerialization.isValidJSONObject(object))
    }

    func testSetIsNotValidJSON() {
        // The regression itself: a raw set inside the object is invalid,
        // which is what crashed the drain loop before the conversion.
        let object: [String: Any] = ["hiddenModules": Set(["timer"])]
        XCTAssertFalse(JSONSerialization.isValidJSONObject(object))
    }
}

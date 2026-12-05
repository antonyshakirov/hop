import Foundation
import Security

/// Keys live in the login keychain, one generic-password item per name,
/// service scoped to the app. The value blob is JSON carrying the secret
/// plus its lifetime, so expiry travels with the item rather than in a
/// sidecar plist that could drift. Names are the public surface — listing
/// never returns values.
///
/// Keychain operations run fine in the test process, which is why this
/// layer is thin: the tests exercise the real keychain rather than a fake.
/// SPEC: docs/spec.md — "Secrets".
public struct SecretStore: Sendable {

    public struct Metadata: Equatable, Sendable {
        public let name: String
        public let createdAt: Date
        public let expiresAt: Date?
        public func expired(now: Date) -> Bool {
            guard let expiresAt else { return false }
            return now >= expiresAt
        }
    }

    public enum StoreError: Error, Equatable {
        case invalidName
        case writeFailed
        case encodingFailed
    }

    /// Letters, digits, underscore and dash — the same alphabet the
    /// `{{name}}` placeholder accepts, so every stored key is substitutable.
    public static func validName(_ name: String) -> Bool {
        !name.isEmpty && name.count <= 64 &&
            name.allSatisfy { $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }
    }

    private let service: String

    public init(service: String = "com.antonshakirov.minimo.secrets") {
        self.service = service
    }

    private struct Blob: Codable {
        var value: String
        var createdAt: Date
        var expiresAt: Date?
    }

    /// Creates or replaces a key. Lifetime is in hours; nil means the key
    /// does not expire on its own.
    @discardableResult
    public func set(name: String, value: String, lifetimeHours: Double? = nil, now: Date = Date()) throws -> Metadata {
        guard SecretStore.validName(name), !value.isEmpty else { throw StoreError.invalidName }
        let blob = Blob(value: value, createdAt: now,
                        expiresAt: lifetimeHours.map { now.addingTimeInterval($0 * 3600) })
        guard let data = try? JSONEncoder().encode(blob) else { throw StoreError.encodingFailed }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: name,
        ]
        // Replace semantics: delete then add is simpler than update-or-add
        // across every keychain edge case, and a secret rotation is rare
        // enough that the extra write costs nothing.
        SecItemDelete(query as CFDictionary)
        var item = query
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        guard SecItemAdd(item as CFDictionary, nil) == errSecSuccess else { throw StoreError.writeFailed }
        return Metadata(name: name, createdAt: blob.createdAt, expiresAt: blob.expiresAt)
    }

    /// The plaintext value — the one operation approvals gate. Expired keys
    /// read as absent and are cleaned up lazily.
    public func value(for name: String, now: Date = Date()) -> String? {
        guard let blob = blob(for: name) else { return nil }
        if let expiresAt = blob.expiresAt, now >= expiresAt {
            try? delete(name: name)
            return nil
        }
        return blob.value
    }

    public func metadata(for name: String) -> Metadata? {
        guard let blob = blob(for: name) else { return nil }
        return Metadata(name: name, createdAt: blob.createdAt, expiresAt: blob.expiresAt)
    }

    /// Names only. Listing is the discovery surface for agents and must
    /// never carry values, by construction — there is no values variant.
    public func list() -> [String] {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecReturnAttributes as String: true,
            kSecMatchLimit as String: kSecMatchLimitAll,
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let items = result as? [[String: Any]] else { return [] }
        return items.compactMap { $0[kSecAttrAccount as String] as? String }.sorted()
    }

    @discardableResult
    public func delete(name: String) throws -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: name,
        ]
        return SecItemDelete(query as CFDictionary) == errSecSuccess
    }

    private func blob(for name: String) -> Blob? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: name,
            kSecReturnData as String: true,
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data,
              let blob = try? JSONDecoder().decode(Blob.self, from: data) else { return nil }
        return blob
    }
}

/// Per-key per-session approval with timeout-denial, pure and testable.
/// A grant is bound to one key AND one session — an approval for the
/// openai key in one agent session never leaks into another, and every
/// grant expires so a forgotten session cannot mint fresh access forever.
/// Pending requests time out to denial: silence is never consent.
///
/// SPEC: docs/spec.md — "Secrets".
public struct ApprovalBroker {

    public struct Grant: Equatable, Codable, Sendable {
        public let key: String
        public let session: String
        public let expiresAt: Date
    }

    public private(set) var grants: [Grant] = []
    /// Keys of pending requests as "key\tsession" with their deadline —
    /// after it passes unanswered, the request is denied by timeout and
    /// remembered as denied so a late approval click cannot resurrect it.
    public private(set) var pending: [String: Date] = [:]
    public private(set) var denied: Set<String> = []

    public init() {}

    private static func id(_ key: String, _ session: String) -> String { key + "\t" + session }

    /// How long a grant lives once given: short enough that compromise of
    /// a session token expires quickly, long enough that a working agent
    /// is not re-prompted mid-task.
    public static let grantLifetime: TimeInterval = 3600

    public mutating func request(key: String, session: String, deadline: Date) {
        pending[ApprovalBroker.id(key, session)] = deadline
    }

    public mutating func grant(key: String, session: String, now: Date) {
        let id = ApprovalBroker.id(key, session)
        // A request whose deadline passed is timeout-denied — a late click
        // must not approve it, because the agent has already been told no.
        guard !denied.contains(id) else { return }
        pending.removeValue(forKey: id)
        grants.removeAll { $0.key == key && $0.session == session }
        grants.append(Grant(key: key, session: session, expiresAt: now.addingTimeInterval(ApprovalBroker.grantLifetime)))
    }

    public mutating func deny(key: String, session: String) {
        let id = ApprovalBroker.id(key, session)
        pending.removeValue(forKey: id)
        denied.insert(id)
    }

    /// Sweeps pending requests past their deadline into denial. The app
    /// calls this lazily on every check rather than running a timer —
    /// expiry is a function of time, not of scheduling.
    public mutating func sweepTimeouts(now: Date) {
        for (id, deadline) in pending where now >= deadline {
            pending.removeValue(forKey: id)
            denied.insert(id)
        }
    }

    public mutating func approved(key: String, session: String, now: Date) -> Bool {
        sweepTimeouts(now: now)
        if denied.contains(ApprovalBroker.id(key, session)) { return false }
        guard let grant = grants.first(where: { $0.key == key && $0.session == session }) else { return false }
        return now < grant.expiresAt
    }

    public func isPending(key: String, session: String, now: Date) -> Bool {
        guard let deadline = pending[ApprovalBroker.id(key, session)] else { return false }
        return now < deadline
    }

    /// Rehydration hooks for the persisted snapshot — used only at the app
    /// boundary when approval state reloads after a restart.
    public mutating func restore(grant: Grant) { grants.append(grant) }
    public mutating func restoreDenied(_ id: String) { denied.insert(id) }
}

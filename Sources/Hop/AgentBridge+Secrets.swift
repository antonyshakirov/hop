import AppKit
import Foundation
import HopCore

extension AgentBridge {

    /// The approval surface for `secret.get`. Design invariants, all
    /// enforced structurally rather than by discipline:
    ///
    /// - The value leaves the keychain only for a session holding a live
    ///   grant. Everything else is a rejection whose code names the state:
    ///   `approval_required` (ask the user now), `approval_denied` (the
    ///   user or the timeout said no — re-asking within this session is
    ///   pointless), `secret_not_found`.
    /// - The prompt is triggered here but answered asynchronously; the
    ///   bridge never blocks the drain loop on a human. An agent that
    ///   needs the value retries — hopctl's own retry does exactly this.
    /// - Timeout is denial. The alert auto-dismisses at the deadline and
    ///   the broker's lazy sweep makes the denial stick even if the
    ///   dismissal path itself fails.
    /// - No usage log. The plan is explicit: knowing when a key was used
    ///   is itself sensitive metadata, so nothing is written anywhere.
    func performSecretGet(name: String, session: String, now: Date = Date()) -> AgentResultV2 {
        var broker = Self.loadApprovals()
        if broker.approved(key: name, session: session, now: now) {
            guard let value = SecretStore().value(for: name, now: now) else { return .rejected("secret_not_found") }
            // The value rides as the result's single entityID — the one
            // free-form string list the protocol carries. The result file
            // lives in the same owner-only directory as every other
            // protocol artifact, and the client deletes nothing because
            // the store already rotates results per request id.
            var granted = AgentResultV2(status: "applied", code: "secret_value", entityIDs: [])
            granted.entityIDs = [value]
            return granted
        }
        guard SecretStore().metadata(for: name) != nil else { return .rejected("secret_not_found") }
        if broker.isPending(key: name, session: session, now: now) {
            return .rejected("approval_required")
        }
        if Self.deniedRecently(name: name, session: session, now: now, broker: &broker) {
            return .rejected("approval_denied")
        }
        // First ask in this session: open the request and show the prompt.
        let deadline = now.addingTimeInterval(60)
        broker.request(key: name, session: session, deadline: deadline)
        Self.saveApprovals(broker)
        Task { @MainActor in
            Self.promptApproval(key: name, session: session, deadline: deadline)
        }
        return .rejected("approval_required")
    }

    private static func deniedRecently(name: String, session: String, now: Date, broker: inout ApprovalBroker) -> Bool {
        broker.sweepTimeouts(now: now)
        let id = name + "\t" + session
        return broker.denied.contains(id)
    }

    /// Approval state persists in the same owner-only directory as the
    /// protocol itself, one small JSON file. Grants are session-bound and
    /// expire in an hour regardless, so persistence across app restarts is
    /// a convenience, not a leak — a restarted app honoring a live grant is
    /// exactly what the user already approved.
    static func loadApprovals(now: Date = Date()) -> ApprovalBroker {
        guard let data = try? Data(contentsOf: approvalsURL),
              let snapshot = try? JSONDecoder().decode(ApprovalSnapshot.self, from: data) else { return ApprovalBroker() }
        var broker = ApprovalBroker()
        for grant in snapshot.grants { broker.restore(grant: grant) }
        for id in snapshot.denied { broker.restoreDenied(id) }
        return broker
    }

    static func saveApprovals(_ broker: ApprovalBroker) {
        let snapshot = ApprovalSnapshot(grants: broker.grants, denied: Array(broker.denied))
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? FileManager.default.createDirectory(at: approvalsURL.deletingLastPathComponent(), withIntermediateDirectories: true,
                                                 attributes: [.posixPermissions: 0o700])
        try? data.write(to: approvalsURL, options: .atomic)
    }

    private static var approvalsURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let bundle = Bundle.main.bundleIdentifier ?? "com.antonshakirov.minimo"
        return base.appendingPathComponent(bundle, isDirectory: true).appendingPathComponent("secret-approvals.json")
    }

    struct ApprovalSnapshot: Codable {
        var grants: [ApprovalBroker.Grant]
        var denied: [String]
    }

    /// The user-facing prompt: one alert, one key, one session, 60 seconds
    /// to decide. The timer dismisses to denial — the cancel button and the
    /// timeout are the same answer, deliberately.
    @MainActor static func promptApproval(key: String, session: String, deadline: Date) {
        let alert = NSAlert()
        alert.messageText = "An agent is asking for the secret “\(key)”"
        alert.informativeText = "Approving grants access to this key for one hour in this session only. The secret never appears in commands, output, or logs."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Approve for this session")
        alert.addButton(withTitle: "Deny")
        let window = alert.window
        var finished = false
        // The timer MUST sit in common modes: runModal spins the runloop in
        // modal-panel mode, where a default-mode timer never fires — the
        // alert would hold the main actor forever, and with it the whole
        // bridge. Timeout-denial is a load-bearing promise, not a nicety.
        let timer = Timer(timeInterval: max(1, deadline.timeIntervalSinceNow), repeats: false) { _ in
            if !finished { NSApp.stopModal(withCode: .alertSecondButtonReturn) }
        }
        RunLoop.main.add(timer, forMode: .common)
        NSApp.activate(ignoringOtherApps: true)
        let response = alert.runModal()
        finished = true
        timer.invalidate()
        _ = window
        var broker = loadApprovals()
        if response == .alertFirstButtonReturn {
            broker.grant(key: key, session: session, now: Date())
        } else {
            broker.deny(key: key, session: session)
        }
        saveApprovals(broker)
    }
}

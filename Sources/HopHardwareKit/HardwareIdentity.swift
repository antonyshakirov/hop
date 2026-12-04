import Foundation
import Security

public enum HardwareIdentity {
    public static let applications = ["com.antonshakirov.minimo", "com.antonshakirov.minimo.dev"]
    public static let devApplication = "com.antonshakirov.minimo.dev"
    public static let helperSuffix = ".hardware-helper"
    public static let releaseApplication = "com.antonshakirov.minimo"
    /// Visible in `pmset -g assertions`; other tools look for it before touching SleepDisabled.
    /// ASCII only: pmset prints non-ASCII characters as replacement bytes.
    public static let lidAssertionName = "Hop closed lid"
    /// Shared directory used by every build before per-app journals; the release app keeps it.
    public static let legacyJournalPath = "/var/db/com.antonshakirov.hop-hardware"

    // SPEC: docs/spec.md — Parallel dev build, per-app hardware journals.
    /// Nil for an identifier that is not one of `applications`.
    public static func journalPath(application: String, base: String = legacyJournalPath) -> String? {
        switch application {
        case releaseApplication: return base
        case devApplication: return base + ".dev"
        default: return nil
        }
    }

    public static func requirement(identifier: String, team: String) -> String? {
        let allowed = applications + applications.map { $0 + helperSuffix }
        guard allowed.contains(identifier), team.range(of: "^[A-Z0-9]{10}$", options: .regularExpression) != nil
        else { return nil }
        return "identifier \"\(identifier)\" and anchor apple generic and certificate leaf[field.1.2.840.113635.100.6.1.13] and certificate leaf[subject.OU] = \"\(team)\""
    }

    public static func ownTeam() -> String? {
        var code: SecCode?, staticCode: SecStaticCode?, information: CFDictionary?
        guard SecCodeCopySelf([], &code) == errSecSuccess, let code,
              SecCodeCopyStaticCode(code, [], &staticCode) == errSecSuccess, let staticCode,
              SecCodeCopySigningInformation(staticCode, SecCSFlags(rawValue: kSecCSSigningInformation), &information) == errSecSuccess
        else { return nil }
        return (information as? [String: Any])?[kSecCodeInfoTeamIdentifier as String] as? String
    }
}

import Foundation
import HopCore

/// The onboarding's running order, compressed to five steps (2026-12-05):
/// start / choose tools / arrange / permissions / done. What is stored is the
/// INDEX in `ordered`; the compressed sequence has no generated group screens,
/// so the index is stable arithmetic rather than the old per-group collapse.
/// SPEC: docs/spec.md — "Onboarding".
enum OnboardStep: Equatable {
    case start
    case chooseTools
    case arrange
    case permissions
    case done

    static var ordered: [OnboardStep] {
        [.start, .chooseTools, .arrange, .permissions, .done]
    }

    /// Where a stored index lands, clamped to a step that exists.
    static func stored(_ index: Int) -> OnboardStep {
        let all = ordered
        guard index >= 0, index < all.count else { return .start }
        return all[index]
    }

    static func index(of step: OnboardStep) -> Int {
        ordered.firstIndex(of: step) ?? 0
    }

    /// The stored index is renumbered whenever the sequence changes shape, so
    /// a wizard left halfway reopens on the screen the person left — or on the
    /// nearest equivalent after a compression.
    /// Version 0: before the sound screen (network followed Mac at index 8).
    /// Version 1: before the prompter screen (network followed sound at index 9).
    /// Version 2: the fifteen-step wizard.
    /// Version 3: compressed to five — welcome/setup/privacy fold into start,
    /// all nine module-group screens fold into chooseTools, layout becomes
    /// arrange, permissions and done keep their roles.
    static let sequenceVersion = 3

    static func migratedIndex(_ index: Int, from version: Int) -> Int {
        switch version {
        case 0:
            guard (0..<13).contains(index) else { return 0 }
            return migratedIndex(index > 7 ? index + 1 : index, from: 1)
        case 1:
            guard (0..<14).contains(index) else { return 0 }
            return migratedIndex(index > 8 ? index + 1 : index, from: 2)
        case 2:
            // The fifteen-step sequence: 0 welcome, 1 setup, 2 privacy,
            // 3...11 the module groups, 12 layout, 13 permissions, 14 done.
            guard (0..<15).contains(index) else { return 0 }
            switch index {
            case 0...2: return 0    // start
            case 3...11: return 1   // chooseTools
            case 12: return 2       // arrange
            case 13: return 3       // permissions
            default: return 4       // done
            }
        default:
            return ordered.indices.contains(index) ? index : 0
        }
    }

    static func migrateStoredProgress(in defaults: UserDefaults) {
        let version = defaults.integer(forKey: "onboardingSequenceVersion")
        guard version < sequenceVersion else { return }
        let previous = defaults.integer(forKey: SettingsKey.onboardingStep)
        defaults.set(migratedIndex(previous, from: version), forKey: SettingsKey.onboardingStep)
        defaults.set(sequenceVersion, forKey: "onboardingSequenceVersion")
    }
}

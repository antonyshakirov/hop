import Foundation
import HopCore

/// The onboarding's running order: start / tools / permissions / done.
/// "tools" is one merged screen — the catalog grouped by the spaces the
/// modules actually sit on, with toggles, shortcut opt-ins and tap-to-move
/// in the same rows — because arrangement questions about a module the
/// person has not met yet are unanswerable, and a separate arrange screen
/// forced exactly those. What is stored is the INDEX in `ordered`.
/// SPEC: docs/spec.md — "Onboarding".
enum OnboardStep: Equatable {
    case start
    case chooseTools
    case permissions
    case done

    static var ordered: [OnboardStep] {
        [.start, .chooseTools, .permissions, .done]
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
    /// Version 4: arrange folds into chooseTools — the merged tools screen.
    static let sequenceVersion = 4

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
            // Mapped onto the FIVE-step v3 sequence first, then chained.
            guard (0..<15).contains(index) else { return 0 }
            let v3: Int
            switch index {
            case 0...2: v3 = 0    // start
            case 3...11: v3 = 1   // chooseTools
            case 12: v3 = 2       // arrange
            case 13: v3 = 3       // permissions
            default: v3 = 4       // done
            }
            return migratedIndex(v3, from: 3)
        case 3:
            // Five steps: 0 start, 1 chooseTools, 2 arrange, 3 permissions,
            // 4 done. Arrange folds into the merged tools screen.
            guard (0..<5).contains(index) else { return 0 }
            switch index {
            case 0: return 0
            case 1, 2: return 1   // chooseTools absorbs arrange
            case 3: return 2      // permissions
            default: return 3     // done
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

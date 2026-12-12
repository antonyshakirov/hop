import Foundation
import HopCore

/// The onboarding's running order. What is stored is the INDEX in `ordered`: the
/// group screens are generated from the catalog, so they have no cases of their
/// own to number, and numbering them by arithmetic on a raw value collapsed all
/// six into one step.
/// SPEC: docs/spec.md — "Onboarding".
enum OnboardStep: Equatable {
    case welcome
    case setup
    case privacy
    case modules(Int)
    case layout
    case hotkeys
    case permissions
    case done

    static var ordered: [OnboardStep] {
        [.welcome, .setup, .privacy]
            + (0..<ModuleGroup.all.count).map { OnboardStep.modules($0) }
            + [.layout, .hotkeys, .permissions, .done]
    }

    /// SPEC: docs/spec.md — "Onboarding", skip.
    var allowsSkip: Bool {
        switch self {
        case .welcome, .setup, .done: return false
        default: return true
        }
    }

    var groupIndex: Int? {
        if case .modules(let i) = self { return i }
        return nil
    }

    /// Where a stored index lands, clamped to a step that exists.
    static func stored(_ index: Int) -> OnboardStep {
        let all = ordered
        guard index >= 0, index < all.count else { return .welcome }
        return all[index]
    }

    static func index(of step: OnboardStep) -> Int {
        ordered.firstIndex(of: step) ?? 0
    }

    /// The stored index is renumbered whenever a screen is inserted, so a
    /// wizard left halfway reopens on the screen the person left.
    /// Version 0: before the sound screen (network followed Mac at index 8).
    /// Version 1: before the prompter screen (network followed sound at index 9).
    /// Version 2: before sound and the prompter shared one screen (prompter at 9, network at 10).
    /// Version 3: before the hotkeys screen (permissions followed layout at index 12).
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
            guard (0..<15).contains(index) else { return 0 }
            return migratedIndex(index > 8 ? index - 1 : index, from: 3)
        case 3:
            guard (0..<14).contains(index) else { return 0 }
            return index > 11 ? index + 1 : index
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

/// SPEC: docs/spec.md — "Onboarding".
struct ModuleGroup {
    let titleKey: L10nKey
    let modules: [String]

    static let all: [ModuleGroup] = ModuleCatalog.onboardingGroups.compactMap { group in
        L10nKey(rawValue: group.titleID).map {
            ModuleGroup(titleKey: $0, modules: group.modules)
        }
    }
}

/// SPEC: docs/spec.md — "Onboarding", skip.
struct OnboardSummary: Equatable {
    private(set) var returnIndex: Int?

    var isShown: Bool { returnIndex != nil }

    static let donationKeys: [L10nKey] = [.onbFreeBody, .donateTitle]

    @discardableResult
    mutating func skip(from index: Int) -> Bool {
        guard OnboardStep.stored(index).allowsSkip else { return false }
        returnIndex = index
        return true
    }

    mutating func back() { returnIndex = nil }
}

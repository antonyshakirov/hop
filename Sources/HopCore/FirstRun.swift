import Foundation

/// Whether this Mac has run Hop before.
/// SPEC: docs/spec.md — "Onboarding", who the wizard is for.
public enum FirstRun {
    /// Keys an older version is certain to have written, none of them a
    /// registered default.
    public static let marks = [
        "panelTabs", "activeSpaceID", "canonicalLayoutSeeded", "trackerTabSeeded",
        "todosSeeded", "moduleVisibilityMigrated", "optInModulesSeeded",
        "optInModulesSeeded170", "onboardingStep",
    ]

    /// Prefixes of the per-release flags every version writes as it announces
    /// itself: `newsSeen.1.9`, `featureSeen.torrent`, `permissionsReset.1.10.0`.
    public static let markPrefixes = ["newsSeen.", "newsShown.", "featureSeen.",
                                     "permissionsReset."]

    /// True when the app's own defaults hold nothing an earlier version left.
    /// Read BEFORE this launch writes anything of its own.
    public static func isFresh(domain: [String: Any]) -> Bool {
        for key in domain.keys {
            if marks.contains(key) { return false }
            if markPrefixes.contains(where: { key.hasPrefix($0) }) { return false }
        }
        return true
    }

    /// SPEC: docs/spec.md — "Onboarding", a wizard left halfway opens again.
    public static func needsWizard(domain: [String: Any]) -> Bool {
        if domain["onboardingDone"] as? Bool == true { return false }
        if isFresh(domain: domain) { return true }
        return domain["onboardingStep"] != nil || domain["onboardingSeededAllOn"] as? Bool == true
    }

    /// What finishing or opening the wizard may change. A replay (the wizard
    /// opened again after it was done) must keep what the person set: no
    /// switching every module back on, no new donation date, and an apps grid
    /// only when there is none yet.
    public struct WizardEffects: Equatable {
        public let seedsEveryModule: Bool
        public let stampsDonationDate: Bool
        public let addsAppsGrid: Bool
    }

    public static func wizardEffects(isReplay: Bool, wantsApps: Bool, hasAppsGrid: Bool) -> WizardEffects {
        WizardEffects(seedsEveryModule: !isReplay,
                      stampsDonationDate: !isReplay,
                      addsAppsGrid: wantsApps && !hasAppsGrid)
    }
}

import Foundation

/// SPEC: docs/spec.md — "The donation banner": shown once per install, gone for good after either button.
public enum DonationBanner {
    /// A new key name is the only way to show it again.
    public static let doneKey = "donateBanner.1.done"
    public static let dueAtKey = "donateBanner.1.dueAt"

    public static let freshInstallDelay: TimeInterval = 14 * 24 * 60 * 60

    /// A missing due date is never due: launch stamps updaters, the wizard stamps fresh installs.
    public static func isDue(done: Bool, dueAt: Date?, onboardingDone: Bool, now: Date) -> Bool {
        guard onboardingDone, !done, let dueAt else { return false }
        return now >= dueAt
    }

    public static func dueDateAfterWizard(now: Date) -> Date {
        now.addingTimeInterval(freshInstallDelay)
    }

    public static func stampForUpdater(_ defaults: UserDefaults, onboardingDone: Bool, now: Date) {
        guard onboardingDone, defaults.object(forKey: dueAtKey) == nil else { return }
        defaults.set(now, forKey: dueAtKey)
    }

    public static func pageURL(russian: Bool) -> String {
        russian ? "https://web.tribute.tg/d/Nvp" : "https://web.tribute.tg/d/Nvk"
    }
}

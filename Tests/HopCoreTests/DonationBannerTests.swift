import XCTest
@testable import HopCore

/// When the one-time donation banner is owed, and when it never is.
final class DonationBannerTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 2_000_000_000)

    func testAnUpdaterSeesItAtOnce() {
        let suite = "donate-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        DonationBanner.stampForUpdater(defaults, onboardingDone: true, now: now)
        let dueAt = defaults.object(forKey: DonationBanner.dueAtKey) as? Date
        XCTAssertEqual(dueAt, now)
        XCTAssertTrue(DonationBanner.isDue(done: false, dueAt: dueAt, onboardingDone: true, now: now))
    }

    func testAFreshInstallSeesItFourteenDaysAfterTheWizard() {
        let dueAt = DonationBanner.dueDateAfterWizard(now: now)
        XCTAssertEqual(dueAt.timeIntervalSince(now), 14 * 86_400)
        XCTAssertFalse(DonationBanner.isDue(done: false, dueAt: dueAt, onboardingDone: true, now: now))
        XCTAssertFalse(DonationBanner.isDue(done: false, dueAt: dueAt, onboardingDone: true,
                                            now: now.addingTimeInterval(14 * 86_400 - 1)))
        XCTAssertTrue(DonationBanner.isDue(done: false, dueAt: dueAt, onboardingDone: true,
                                           now: now.addingTimeInterval(14 * 86_400)))
    }

    func testItStaysUntilDismissedHoweverLateItIs() {
        let dueAt = DonationBanner.dueDateAfterWizard(now: now)
        XCTAssertTrue(DonationBanner.isDue(done: false, dueAt: dueAt, onboardingDone: true,
                                           now: now.addingTimeInterval(400 * 86_400)))
    }

    func testDismissedMeansNeverAgain() {
        XCTAssertFalse(DonationBanner.isDue(done: true, dueAt: now, onboardingDone: true,
                                            now: now.addingTimeInterval(1000 * 86_400)))
    }

    func testNotWhileTheWizardIsNotDone() {
        XCTAssertFalse(DonationBanner.isDue(done: false, dueAt: now, onboardingDone: false, now: now))
    }

    func testLaunchStampsNothingBeforeTheWizardAndNeverOverwrites() {
        let suite = "donate-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        DonationBanner.stampForUpdater(defaults, onboardingDone: false, now: now)
        XCTAssertNil(defaults.object(forKey: DonationBanner.dueAtKey))
        let later = DonationBanner.dueDateAfterWizard(now: now)
        defaults.set(later, forKey: DonationBanner.dueAtKey)
        DonationBanner.stampForUpdater(defaults, onboardingDone: true, now: now)
        XCTAssertEqual(defaults.object(forKey: DonationBanner.dueAtKey) as? Date, later)
    }

    func testRussianGoesToItsOwnPage() {
        XCTAssertEqual(DonationBanner.pageURL(russian: true), "https://web.tribute.tg/d/Nvp")
        XCTAssertEqual(DonationBanner.pageURL(russian: false), "https://web.tribute.tg/d/Nvk")
    }
}

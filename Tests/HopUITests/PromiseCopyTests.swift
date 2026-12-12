import CryptoKit
import XCTest
@testable import Hop

/// The privacy, free-forever and donation copy is a promise to users, so a
/// translation edit or an outside contribution must not change it unnoticed.
final class PromiseCopyTests: XCTestCase {
    private let keys: [L10nKey] = [
        .donateAction, .donateBody, .donateTitle, .onbFreeBody,
        .onbPrivacyNoAnalytics, .onbPrivacyNoServer, .onbPrivacyOpenSource, .onbPrivacyTitle,
        .permNeverBody, .permNeverTitle, .permPledgeBody, .permPledgeLink, .permPledgeTitle,
    ]

    func testEnglishPromisesAreUnchanged() {
        XCTAssertEqual(L10n.t(.onbFreeBody, .en), "free forever, and kept going by donations")
        XCTAssertEqual(L10n.t(.onbPrivacyNoAnalytics, .en), "we collect nothing about you")
        XCTAssertEqual(L10n.t(.permNeverTitle, .en), "what Hop never does")
        XCTAssertTrue(L10n.t(.permPledgeBody, .en).hasPrefix("Hop has no server, no analytics, no telemetry"))
    }

    func testPromiseCopyInEveryLanguageMatchesTheFingerprint() {
        var joined = ""
        for lang in AppLanguage.allCases {
            for key in keys {
                let value = L10n.t(key, lang)
                XCTAssertFalse(value.isEmpty, "\(lang.rawValue).\(key.rawValue) is empty")
                joined += "\(lang.rawValue).\(key.rawValue)=\(value)\n"
            }
        }
        let digest = SHA256.hash(data: Data(joined.utf8)).map { String(format: "%02x", $0) }.joined()
        // Update only after reading every changed promise line in the diff.
        XCTAssertEqual(digest, "a8ea5f1a5fb1f251349677224ac26ea0d70b1af1f093db50f73e8ac81490c9f2")
    }
}

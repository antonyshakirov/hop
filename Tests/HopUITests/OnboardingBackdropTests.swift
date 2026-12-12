import SwiftUI
import XCTest
@testable import Hop

final class OnboardingBackdropTests: XCTestCase {
    func testStopsOnlyWhenTheWindowIsInactive() {
        XCTAssertTrue(OnboardingBackdrop.isPaused(.inactive))
        XCTAssertFalse(OnboardingBackdrop.isPaused(.key))
        XCTAssertFalse(OnboardingBackdrop.isPaused(.active))
    }
}

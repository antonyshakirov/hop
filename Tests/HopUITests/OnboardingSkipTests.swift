import AppKit
import SwiftUI
import XCTest
import HopCore
@testable import Hop

@MainActor
final class OnboardingSkipTests: XCTestCase {
    func testSkipIsOfferedOnlyAfterLanguageAndThemeAndBeforeTheEnd() {
        let offered = OnboardStep.ordered.filter(\.allowsSkip)
        XCTAssertFalse(offered.contains(.welcome))
        XCTAssertFalse(offered.contains(.setup))
        XCTAssertFalse(offered.contains(.done))
        XCTAssertTrue(offered.contains(.privacy))
        XCTAssertTrue(offered.contains(.permissions))
        XCTAssertEqual(offered.count, OnboardStep.ordered.count - 3)
    }

    func testSkipKeepsTheChosenModulesAndBackReturnsToTheStep() {
        let key = "clipboard"
        let wasOff = PanelView.storedModuleIsInactive(key)
        defer { wasOff ? PanelView.deactivateStoredModule(key) : PanelView.activateStoredModule(key) }
        PanelView.activateStoredModule(key)
        PanelView.deactivateStoredModule(key)

        var summary = OnboardSummary()
        let from = OnboardStep.index(of: .modules(1))
        XCTAssertTrue(summary.skip(from: from))
        XCTAssertTrue(summary.isShown)
        XCTAssertTrue(PanelView.storedModuleIsInactive(key), "the choice made before the skip survives it")
        XCTAssertEqual(summary.returnIndex, from)
        summary.back()
        XCTAssertFalse(summary.isShown)

        XCTAssertFalse(summary.skip(from: OnboardStep.index(of: .welcome)))
        XCTAssertFalse(summary.skip(from: OnboardStep.index(of: .done)))
        XCTAssertFalse(summary.isShown)
    }

    func testSummaryCarriesTheDonationLineInEveryLanguage() {
        XCTAssertEqual(OnboardSummary.donationKeys, [.onbFreeBody, .donateTitle])
        for lang in AppLanguage.allCases {
            for key in OnboardSummary.donationKeys + [.onbSkip, .onbSummaryTitle, .onbSummarySubtitle] {
                XCTAssertFalse(L10n.t(key, lang).isEmpty, "\(key) in \(lang.rawValue)")
            }
        }
    }

    /// The wizard window is 880x700; the summary is taller than the content area
    /// and must scroll there while the footer keeps its place under the scroll.
    func testSummaryScrollsInsideTheWizardWindowAndKeepsTheFooter() throws {
        let model = AppModel(preview: true)
        let view = OnboardingView(updater: model.updater, shelves: model.appShelves,
                                  finish: {}, openOnSummaryFrom: OnboardStep.index(of: .privacy))
        let host = NSHostingView(rootView: view)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 880, height: 700),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = host
        window.orderBack(nil)
        defer { window.orderOut(nil) }
        for _ in 0..<10 { RunLoop.current.run(until: Date().addingTimeInterval(0.05)) }
        host.layoutSubtreeIfNeeded()

        func scrollViews(_ v: NSView) -> [NSScrollView] {
            (v as? NSScrollView).map { [$0] } ?? [] + v.subviews.flatMap(scrollViews)
        }
        let scroll = try XCTUnwrap(scrollViews(host).max { $0.frame.height < $1.frame.height })
        let document = try XCTUnwrap(scroll.documentView)
        XCTAssertGreaterThan(document.frame.height, scroll.contentSize.height,
                             "the summary must overflow the scroll area, not the window")
        XCTAssertLessThan(scroll.frame.height, 700, "the footer keeps its own strip below the scroll")
        XCTAssertGreaterThanOrEqual(scroll.frame.height, 600)
        Self.retained.append(contentsOf: [model as AnyObject, window])
    }

    private static var retained: [AnyObject] = []
}

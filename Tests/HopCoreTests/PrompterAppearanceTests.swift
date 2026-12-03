import XCTest
@testable import HopCore

/// SPEC: docs/spec.md — "Prompter", appearance.
final class PrompterAppearanceTests: XCTestCase {
    private func suite() -> UserDefaults {
        let defaults = UserDefaults(suiteName: "prompter-look-\(UUID().uuidString)")!
        return defaults
    }

    func testDefaultsMatchTheSpec() {
        let look = PrompterAppearance()
        XCTAssertEqual(look.style, .island)
        XCTAssertEqual(look.font, .auto)
        XCTAssertEqual([look.dim, look.brightness, look.size, look.weight, look.letterWidth],
                       [62, 88, 24, 500, 100])
        XCTAssertEqual([look.lineSpacing, look.panelWidth, look.panelHeight], [14, 700, 200])
        XCTAssertEqual(look.blur, 30)
        XCTAssertEqual([look.tone.rawValue, look.anchor.rawValue], ["dark", "top"])
        XCTAssertEqual(look.dimAlpha, 0.62, accuracy: 0.0001)
        XCTAssertEqual(look.textAlpha, 0.88, accuracy: 0.0001)
        XCTAssertEqual(look.lineSpacingFactor, 1.4, accuracy: 0.0001)
    }

    func testEveryValueIsClampedToItsRange() {
        var look = PrompterAppearance()
        look.dim = -5; look.blur = 400; look.brightness = 500; look.size = 3; look.weight = 1000
        look.letterWidth = 10; look.lineSpacing = 40; look.panelWidth = 100; look.panelHeight = 9000
        XCTAssertEqual(look.dim, 0)
        XCTAssertEqual(look.blur, 100)
        XCTAssertEqual(look.brightness, 100)
        XCTAssertEqual(look.size, 8)
        XCTAssertEqual(look.weight, 800)
        XCTAssertEqual(look.letterWidth, 75)
        XCTAssertEqual(look.lineSpacing, 18)
        XCTAssertEqual(look.panelWidth, 280)
        XCTAssertEqual(look.panelHeight, 1000)
        look.dim = 120; look.size = 100; look.weight = 0
        XCTAssertEqual([look.dim, look.size, look.weight], [100, 48, 300])
    }

    func testSavedLookComesBackAndStaleValuesAreClamped() {
        let defaults = suite()
        var look = PrompterAppearance()
        look.style = .glass; look.readingLine = true; look.font = .newYork; look.size = 36; look.weight = 700
        look.sideProgress = false; look.marks = 30; look.fontFamily = "Georgia"
        look.blur = 12; look.tone = .light; look.anchor = .bottomTrailing
        look.save(to: defaults)
        XCTAssertEqual(PrompterAppearance.load(from: defaults), look)

        defaults.set(-7, forKey: PrompterAppearance.Key.dim)
        defaults.set(150, forKey: PrompterAppearance.Key.marks)
        defaults.set("nonsense", forKey: PrompterAppearance.Key.style)
        let loaded = PrompterAppearance.load(from: defaults)
        XCTAssertEqual(loaded.dim, 0)
        XCTAssertEqual(loaded.marks, 100)
        XCTAssertFalse(loaded.sideProgress)
        XCTAssertEqual(loaded.style, .island, "an unknown style falls back to the default")
    }

    func testFormerHazeAndReadingLineStylesLoadAsGlass() {
        let defaults = suite()
        defaults.set("haze", forKey: PrompterAppearance.Key.style)
        XCTAssertEqual(PrompterAppearance.load(from: defaults).style, .glass)
        XCTAssertFalse(PrompterAppearance.load(from: defaults).readingLine)
        defaults.set("readingLine", forKey: PrompterAppearance.Key.style)
        XCTAssertEqual(PrompterAppearance.load(from: defaults).style, .glass)
        XCTAssertTrue(PrompterAppearance.load(from: defaults).readingLine)
    }

    func testTheBlurGoesFromSharpToItsMostAndIgnoresTheFill() {
        var look = PrompterAppearance()
        look.blur = 0
        XCTAssertEqual(look.blurRadius, 0)
        look.blur = 100
        look.dim = 10
        XCTAssertEqual(look.blurRadius, PrompterAppearance.maxBlurRadius)
    }

    func testAnOldMaterialCarriesOverToTheBlur() {
        let defaults = suite()
        for (material, blur) in [("blur", 60), ("frosted", 30), ("clear", 10)] {
            defaults.set(material, forKey: PrompterAppearance.Key.material)
            XCTAssertEqual(PrompterAppearance.load(from: defaults).blur, blur)
        }
        PrompterAppearance.load(from: defaults).save(to: defaults)
        XCTAssertNil(defaults.object(forKey: PrompterAppearance.Key.material))
    }

    func testAnchorsSpanTheFreeAreaInsideTheMargin() {
        let area = (x: 0.0, y: 0.0, width: 1000.0, height: 600.0), size = (width: 200.0, height: 100.0)
        XCTAssertTrue(PrompterAnchor.topLeading.origin(size: size, area: area, margin: 20) == (20, 480))
        XCTAssertTrue(PrompterAnchor.center.origin(size: size, area: area, margin: 20) == (400, 250))
        XCTAssertTrue(PrompterAnchor.bottomTrailing.origin(size: size, area: area, margin: 20) == (780, 20))
        XCTAssertTrue(PrompterAnchor.top.origin(size: size, area: area, margin: 20) == (400, 480))
    }

    func testADroppedCardSnapsToTheClosestAnchor() {
        let area = (x: 0.0, y: 0.0, width: 1000.0, height: 600.0), size = (width: 200.0, height: 100.0)
        XCTAssertEqual(PrompterAnchor.nearest(origin: (60, 60), size: size, area: area, margin: 20), .bottomLeading)
        XCTAssertEqual(PrompterAnchor.nearest(origin: (430, 230), size: size, area: area, margin: 20), .center)
        XCTAssertEqual(PrompterAnchor.nearest(origin: (900, 300), size: size, area: area, margin: 20), .trailing)
        XCTAssertEqual(PrompterAnchor.nearest(origin: (380, 520), size: size, area: area, margin: 20), .top)
    }

    func testResetClearsTheLookOnly() {
        let defaults = suite()
        defaults.set(30, forKey: "prompterSpeed")
        var look = PrompterAppearance()
        look.style = .glass; look.readingLine = true; look.size = 40; look.sideProgress = false; look.marks = 0
        look.save(to: defaults)
        PrompterAppearance.reset(in: defaults)
        XCTAssertEqual(PrompterAppearance.load(from: defaults), PrompterAppearance())
        XCTAssertEqual(defaults.integer(forKey: "prompterSpeed"), 30)
    }

    func testWeightScaleRisesWithWeight() {
        var look = PrompterAppearance()
        var last = -2.0
        for weight in stride(from: 300, through: 800, by: 50) {
            look.weight = weight
            XCTAssertGreaterThan(look.weightScale, last)
            last = look.weightScale
        }
        look.weight = 400
        XCTAssertEqual(look.weightScale, 0, accuracy: 0.0001)
    }

    func testAnInstalledFamilyHasNoWidthAxis() {
        var look = PrompterAppearance()
        look.font = .sfPro
        XCTAssertTrue(look.widthAdjustable(autoUsesSystemFont: true))
        look.fontFamily = "Georgia"
        XCTAssertFalse(look.widthAdjustable(autoUsesSystemFont: true))
    }

    func testOnlySFProHasTheWidthAxis() {
        XCTAssertTrue(PrompterFontChoice.sfPro.hasWidthAxis(autoUsesSystemFont: false))
        XCTAssertTrue(PrompterFontChoice.auto.hasWidthAxis(autoUsesSystemFont: true))
        XCTAssertFalse(PrompterFontChoice.auto.hasWidthAxis(autoUsesSystemFont: false))
        for font in [PrompterFontChoice.sfRounded, .newYork, .helveticaNeue, .avenirNext, .sfMono] {
            XCTAssertFalse(font.hasWidthAxis(autoUsesSystemFont: true), "\(font)")
        }
    }

    func testAheadLinesAreDimmerThanReadOnes() {
        var look = PrompterAppearance()
        look.brightness = 100
        XCTAssertEqual(look.aheadAlpha, 0.36, accuracy: 0.0001)
    }

    func testALineLightsWhenItsMiddleIsWithinTheLeadOfTheMarks() {
        let middles = [10.0, 44.0, 78.0, 112.0, 146.0]
        let viewport = 200.0
        let mark = viewport * PrompterScroll.readingLevel
        XCTAssertEqual(PrompterReadingLine.readCount(middles: middles, offset: 0, viewportHeight: viewport),
                       middles.filter { $0 <= mark }.count)
        // 108 is past the marks (94) but within half a 34 pt line of them.
        XCTAssertEqual(PrompterReadingLine.readCount(middles: [40, 74, 108], offset: 0, viewportHeight: viewport, lead: 17), 3)
        XCTAssertEqual(PrompterReadingLine.readCount(middles: [40, 74, 112], offset: 0, viewportHeight: viewport, lead: 17), 2)
        XCTAssertEqual(PrompterReadingLine.readCount(middles: middles, offset: 1000, viewportHeight: viewport), 5)
        XCTAssertEqual(PrompterReadingLine.readCount(middles: [], offset: 0, viewportHeight: viewport), 0)
    }

    func testScrollingBackMakesLinesGreyAgain() {
        let middles = [10.0, 44.0, 78.0, 112.0]
        let forward = PrompterReadingLine.readCount(middles: middles, offset: 60, viewportHeight: 200)
        let back = PrompterReadingLine.readCount(middles: middles, offset: 0, viewportHeight: 200)
        XCTAssertGreaterThan(forward, back)
    }
}

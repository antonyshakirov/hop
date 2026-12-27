import HopHardwareKit
import XCTest
@testable import Hop

final class TemperatureSourceTests: XCTestCase {
    private let die: (cpu: Double?, gpu: Double?, ssd: Double?) = (46, nil, 40)

    func testCoreSensorsReplaceTheCoolerDieReading() {
        let result = TemperatureReader.merged(hid: die, hidNamesCores: false, chip: .init(cpu: 63, gpu: 57))
        XCTAssertEqual(result.cpu, 63)
        XCTAssertEqual(result.gpu, 57)
        XCTAssertEqual(result.ssd, 40)
    }

    func testNamedSensorsKeepPriority() {
        let result = TemperatureReader.merged(hid: (70, 66, nil), hidNamesCores: true, chip: .init(cpu: 63, gpu: 57))
        XCTAssertEqual(result.cpu, 70)
        XCTAssertEqual(result.gpu, 66)
    }

    func testDieReadingStaysWhenNothingElseAnswers() {
        let result = TemperatureReader.merged(hid: die, hidNamesCores: false, chip: .init(cpu: nil, gpu: nil))
        XCTAssertEqual(result.cpu, 46)
        XCTAssertNil(result.gpu)
    }
}

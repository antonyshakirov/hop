import HopCore
import XCTest

final class CPUCoresTests: XCTestCase {
    func testCountsCoresAboveThreshold() {
        let deltas: [UInt64] = [
            80, 10, 10, 0,   // 90 % busy
            30, 10, 60, 0,   // 40 %
            0, 0, 100, 0,    // idle
            50, 0, 20, 30,   // nice counts as work: 80 %
        ]
        let result = CPUCores.busyCount(deltas: deltas)
        XCTAssertEqual(result.busy, 2)
        XCTAssertEqual(result.total, 4)
    }

    func testExactlyAtThresholdIsNotBusy() {
        XCTAssertEqual(CPUCores.busyCount(deltas: [70, 0, 30, 0]).busy, 0)
    }

    func testCoreWithoutTicksIsNotBusy() {
        XCTAssertEqual(CPUCores.busyCount(deltas: [0, 0, 0, 0]).busy, 0)
    }
}

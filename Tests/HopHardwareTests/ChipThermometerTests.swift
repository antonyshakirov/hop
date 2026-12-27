import XCTest
@testable import HopHardwareKit

final class ChipThermometerTests: XCTestCase {
    private final class Transport: SMCTransport {
        var values: [(String, Float)] = []
        func read(_ key: String) -> SMCValue? {
            values.first { $0.0 == key }.map { SMCValue(type: "flt ", bytes: withUnsafeBytes(of: $0.1) { Array($0) }) }
        }
        func write(_ key: String, bytes: [UInt8]) throws { XCTFail("The thermometer must never write") }
        func keyCount() -> Int { values.count }
        func key(at index: Int) -> String? { values[index].0 }
    }

    private func reading(_ values: [(String, Float)]) -> ChipThermometer.Reading {
        let transport = Transport()
        transport.values = values
        let thermometer = ChipThermometer(connect: { transport })
        thermometer.resolve()
        return thermometer.read()
    }

    func testAveragesCoresAndGraphicsSeparatelyIgnoringImplausibleKeys() {
        let result = reading([("Tp01", 60), ("Tp05", 70), ("Te05", 65), ("Tp09", 0), ("Tp0D", 200),
                              ("Tg05", 50), ("Tg0D", 54), ("TB0T", 30)])
        XCTAssertEqual(result, .init(cpu: 65, gpu: 52))
    }

    func testEfficiencyCoresAloneDoNotSpeakForTheProcessor() {
        XCTAssertEqual(reading([("Te05", 45), ("Tg05", 50)]), .init(cpu: nil, gpu: 50))
    }

    func testIsEmptyBeforeTheLookupAndWithoutAnSMC() {
        let empty = ChipThermometer.Reading(cpu: nil, gpu: nil)
        let thermometer = ChipThermometer(connect: { nil })
        XCTAssertEqual(thermometer.read(), empty)
        thermometer.resolve()
        XCTAssertEqual(thermometer.read(), empty)
    }

    func testAFailedLookupIsRetried() {
        let transport = Transport()
        transport.values = [("Tp01", 60)]
        var calls = 0
        let thermometer = ChipThermometer(connect: { calls += 1; return calls == 1 ? nil : transport })
        let deadline = Date().addingTimeInterval(5)
        while thermometer.read().cpu == nil, Date() < deadline {
            thermometer.prepare()
            Thread.sleep(forTimeInterval: 0.01)
        }
        XCTAssertEqual(thermometer.read().cpu, 60)
        XCTAssertEqual(calls, 2)
    }

    func testMatchesTheCoolingWindow() {
        let transport = Transport()
        transport.values = [("Tp01", 61), ("Tp05", 72), ("Te05", 58), ("Tg05", 50)]
        let thermometer = ChipThermometer(connect: { transport })
        thermometer.resolve()
        XCTAssertEqual(thermometer.read().cpu, SMCFanHardware(transport: transport, canWrite: { false }).read().temperature)
    }
}

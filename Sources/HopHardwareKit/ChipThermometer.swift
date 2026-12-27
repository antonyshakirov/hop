import Foundation

// SPEC: docs/spec.md - "Monitor", CPU/GPU temperatures.
/// Apple documents none of these SMC keys, so a Mac without them reads nil.
public final class ChipThermometer: @unchecked Sendable {
    public struct Reading: Equatable, Sendable {
        public let cpu: Double?
        public let gpu: Double?
        public init(cpu: Double?, gpu: Double?) { self.cpu = cpu; self.gpu = gpu }
    }

    private let connect: () -> SMCTransport?
    private let lock = NSLock()
    private var transport: SMCTransport?
    private var keys: [String] = []
    private var started = false
    private var attemptsLeft = 3

    public convenience init() { self.init(connect: { SMC() }) }
    init(connect: @escaping () -> SMCTransport?) { self.connect = connect }

    static func isCore(_ key: String) -> Bool { key.hasPrefix("Tp") || key.hasPrefix("Te") }

    static func average(of keys: [String], in transport: SMCTransport) -> Double? {
        let values = keys.compactMap { transport.read($0)?.number }
            .filter { $0.isFinite && (10...130).contains($0) }
        return values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    /// Off the caller's thread: the SMC lists thousands of keys.
    public func prepare() {
        lock.lock()
        let needed = !started && attemptsLeft > 0
        if needed { started = true; attemptsLeft -= 1 }
        lock.unlock()
        guard needed else { return }
        DispatchQueue.global(qos: .utility).async { [self] in resolve() }
    }

    func resolve() {
        let found = connect()
        let names = found.map { smc in
            (0..<smc.keyCount()).compactMap { smc.key(at: $0) }
                .filter { Self.isCore($0) || $0.hasPrefix("Tg") }
        } ?? []
        lock.lock(); defer { lock.unlock() }
        // An empty list is not kept: the SMC can refuse while the Mac wakes.
        guard let found, !names.isEmpty else { started = false; return }
        transport = found
        keys = names
    }

    public func read() -> Reading {
        lock.lock(); defer { lock.unlock() }
        guard let transport else { return Reading(cpu: nil, gpu: nil) }
        // Efficiency cores alone would understate a chip whose performance
        // cores report under other names.
        let cores = keys.contains { $0.hasPrefix("Tp") } ? keys.filter(Self.isCore) : []
        return Reading(cpu: Self.average(of: cores, in: transport),
                       gpu: Self.average(of: keys.filter { $0.hasPrefix("Tg") }, in: transport))
    }

    /// For the `--sensors` dump. Blocks on the lookup.
    public func allSensors() -> [(name: String, value: Double)] {
        resolve()
        lock.lock(); defer { lock.unlock() }
        guard let transport else { return [] }
        return keys.compactMap { key in transport.read(key)?.number.map { (key, $0) } }
    }
}

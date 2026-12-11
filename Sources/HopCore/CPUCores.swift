import Foundation

/// SPEC: docs/spec.md — Monitor, busy cores.
public enum CPUCores {
    /// A core counts as busy above this share of non-idle ticks between two polls.
    public static let busyThreshold = 0.7

    /// Per-core tick deltas in `PROCESSOR_CPU_LOAD_INFO` order: user, system, idle, nice.
    public static func busyCount(deltas: [UInt64], threshold: Double = busyThreshold) -> (busy: Int, total: Int) {
        let total = deltas.count / 4
        var busy = 0
        for core in 0..<total {
            let base = core * 4
            let used = deltas[base] + deltas[base + 1] + deltas[base + 3]
            let all = used + deltas[base + 2]
            if all > 0, Double(used) / Double(all) > threshold { busy += 1 }
        }
        return (busy, total)
    }
}

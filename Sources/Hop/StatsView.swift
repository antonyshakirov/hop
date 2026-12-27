import HopCore
import HopHardwareKit
import SwiftUI

/// System tab: compact metric rows with colored icons and meaning-driven
/// value highlighting. Polling runs only while the tab is on screen.
struct StatsView: View {
    @ObservedObject var stats: SystemStatsController
    @ObservedObject var cooling: CoolingController
    let lang: AppLanguage
    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    var preview = false
    var openCooling: (() -> Void)?

    @AppStorage("tempUnit") private var tempUnitRaw = "auto"
    @AppStorage(StatsFormatting.diskDisplayKey) private var diskDisplay = StatsFormatting.DiskDisplay.used
    @AppStorage("monitorDetailed") private var detailedSetting = false
    @AppStorage(SettingsKey.monitorCoolingVisible) private var coolingVisible = true

    /// A picture always shows its charts: the row of figures alone is what the
    /// module looks like with the setting off.
    private var detailed: Bool { preview || detailedSetting }
    // calm mode: only problems get color; the rainbow is opt-in
    @AppStorage("monitorColorful") private var colorful = false
    // chart window: how many minutes of history to show (1/5/10/30)
    @AppStorage("monitorWindowMin") private var monitorWindowMin = 5

    @AppStorage(Thresholds.loadYellowKey) private var loadYellow = Thresholds.loadYellowDefault
    @AppStorage(Thresholds.loadRedKey) private var loadRed = Thresholds.loadRedDefault
    @AppStorage(Thresholds.gpuYellowKey) private var gpuYellow = Thresholds.gpuYellowDefault
    @AppStorage(Thresholds.gpuRedKey) private var gpuRed = Thresholds.gpuRedDefault
    @AppStorage(Thresholds.diskYellowKey) private var diskYellow = Thresholds.diskYellowDefault
    @AppStorage(Thresholds.diskRedKey) private var diskRed = Thresholds.diskRedDefault
    @AppStorage(Thresholds.battYellowKey) private var battYellow = Thresholds.battYellowDefault
    @AppStorage(Thresholds.battRedKey) private var battRed = Thresholds.battRedDefault
    @AppStorage(Thresholds.swapYellowKey) private var swapYellow = Thresholds.swapYellowDefault
    @AppStorage(Thresholds.swapRedKey) private var swapRed = Thresholds.swapRedDefault

    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }

    /// auto → follows the system region (US etc. — °F), otherwise an explicit choice
    private var useFahrenheit: Bool {
        switch tempUnitRaw {
        case "f": return true
        case "c": return false
        default: return Locale.current.measurementSystem == .us
        }
    }

    private func tempText(_ v: Double?) -> String {
        guard let v else { return "—" }
        let shown = useFahrenheit ? v * 9 / 5 + 32 : v
        return "\(Int(shown.rounded()))°"
    }

    var body: some View {
        let s = stats.sample
        let chartEnd = Date()
        // the window is clamped to the history actually collected: right
        // after launch the buffer is shorter than 5 minutes and the areas
        // started mid-chart, reading as charts of different widths
        let windowStart = chartEnd.addingTimeInterval(-Double(monitorWindowMin) * 60)
        let chartStart = max(windowStart, stats.history.cpuLoad.first?.t ?? windowStart)
        VStack(spacing: detailed ? 12 : 10) {
            row(icon: "cpu", color: Theme.accentBlue, label: "cpu",
                value: cpuValue(s))
            if detailed {
                // both lines are shades of the metric's color; the 0–100 scale is shared (% and °C)
                SparklineCard(series: [
                    .init(label: t(.legendLoad), points: windowed(stats.history.cpuLoad, from: chartStart),
                          color: Theme.accentBlue, maxValue: 1),
                    .init(label: t(.legendTemp), points: windowed(stats.history.cpuTemp, from: chartStart),
                          color: Theme.graphShade(Theme.accentBlue), maxValue: 100),
                ], start: chartStart, end: chartEnd)
                .padding(.bottom, 6)
            }
            if !preview {
            row(icon: "memorychip", color: Theme.accentPurple, label: "gpu",
                value: gpuValue(s))
            // Same card as the cpu's, for the same reason: the gpu row carries
            // a load and a temperature, and a number alone does not say whether
            // it has been climbing. Drawn only when this Mac reports at least
            // one of the two — on a machine that reports neither, an empty
            // chart is worse than no chart.
            if detailed, s.gpuLoad != nil || s.gpuTemp != nil {
                SparklineCard(series: [
                    .init(label: t(.legendLoad), points: windowed(stats.history.gpuLoad, from: chartStart),
                          color: Theme.accentPurple, maxValue: 1),
                    .init(label: t(.legendTemp), points: windowed(stats.history.gpuTemp, from: chartStart),
                          color: Theme.graphShade(Theme.accentPurple), maxValue: 100),
                ], start: chartStart, end: chartEnd)
                .padding(.bottom, 6)
            }
            }
            row(icon: "square.stack.3d.up", color: Theme.accentGreen, label: t(.statMemory),
                value: memValue(s))
            if detailed {
                SparklineCard(series: [
                    .init(label: t(.legendMemShare), points: windowed(stats.history.memShare, from: chartStart),
                          color: Theme.accentGreen, maxValue: 1),
                ], start: chartStart, end: chartEnd)
                .padding(.bottom, 6)
            }
            if !preview {
            row(icon: "arrow.up.arrow.down", color: Theme.accentCyan, label: t(.statNetwork),
                value: netValue(s))
            if detailed {
                // download and upload as two IDENTICAL stacked areas with ↓/↑
                // markers: one filled + one bare line read as unrelated charts
                let downPoints = windowed(stats.history.netDown, from: chartStart)
                let upPoints = windowed(stats.history.netUp, from: chartStart)
                let peak = max(downPoints.map(\.v).max() ?? 0,
                               upPoints.map(\.v).max() ?? 0)
                VStack(spacing: 4) {
                    SparklineCard(series: [
                        .init(label: "↓ \(t(.legendDown))", points: downPoints,
                              color: Theme.accentCyan, maxValue: max(peak, 1)),
                    ], start: chartStart, end: chartEnd,
                       cornerSymbol: "arrow.down", height: 24)
                    SparklineCard(series: [
                        .init(label: "↑ \(t(.legendUp))", points: upPoints,
                              color: Theme.graphShade(Theme.accentCyan), maxValue: max(peak, 1)),
                    ], start: chartStart, end: chartEnd,
                       cornerSymbol: "arrow.up", height: 24)
                }
                .padding(.bottom, 6)
            }
            row(icon: "internaldrive", color: Theme.accentYellow, label: t(.statDisk),
                value: diskValue(s))
            if let b = s.battery {
                row(icon: batteryIcon(b), color: batteryColor(b), label: t(.statBattery),
                    value: batteryValue(b))
                if b.cycles != nil || b.healthPercent != nil {
                    row(icon: "heart.fill", color: Theme.iconHealth, label: t(.statHealth),
                        value: healthValue(b))
                }
                if b.isCharging || b.adapterWatts != nil {
                    row(icon: "bolt.fill", color: Theme.iconPower, label: t(.statPower),
                        value: powerValue(b))
                }
            }
            // time since the Mac last rebooted
            row(icon: "arrow.triangle.2.circlepath", color: Theme.textSecondary, label: t(.statReboot),
                value: Text(StatsFormatting.uptime(
                    s.uptime, day: t(.unitDay), hour: t(.unitHour), minute: t(.unitMin)
                )).foregroundColor(Theme.textSecondary))
            }
        }
        .padding(.vertical, 4)
        .safeAreaInset(edge: .bottom, spacing: coolingVisible && !preview && openCooling != nil ? 10 : 0) {
            if let openCooling, !preview, coolingVisible {
                Button(action: openCooling) {
                    row(icon: "fan", color: Theme.textSecondary, label: t(.coolingTitle),
                        value: coolingValue)
                        .lineLimit(1)
                        .padding(.vertical, 4).contentShape(Rectangle())
                }
                .buttonStyle(.plain).hoverHighlight(6, bleed: 8)
            }
        }
        // A snapshot keeps the staged numbers: polling would overwrite the
        // sample the render was set up with, and the gpu row would go back to
        // reporting this Mac's idle while the chart above it shows a load.
        .onAppear { if !Snapshot.active, !preview { stats.startPolling() } }
        .onDisappear { if !preview { stats.stopPolling() } }
    }

    private var coolingValue: Text {
        let arrow = Text(Image(systemName: "arrow.up.right")).foregroundColor(Theme.textSecondary)
        guard let mode = cooling.activeFanMode,
              let key = [FanPolicy.Mode.maximum: L10nKey.coolingMaximum,
                         .fixed: .coolingFixed, .curve: .coolingCurve][mode] else { return arrow }
        return Text(t(key)).font(Theme.font(.caption)).foregroundColor(Theme.textSecondary)
            + Text("  ") + arrow
    }

    /// Slice of history within the window: points older than its start are not drawn.
    private func windowed(
        _ points: [SystemStatsController.HistoryPoint], from start: Date
    ) -> [SystemStatsController.HistoryPoint] {
        points.filter { $0.t >= start }
    }

    // MARK: - Row

    private func row(icon: String, color: Color, label: String, value: Text) -> some View {
        // rows are larger in chart mode: the metric must outweigh the chart
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: detailed ? 12 : 10))
                .foregroundStyle(color)
                .frame(width: 16)
            Text(label)
                .font(Theme.mono(detailed ? 12 : 11))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 62, alignment: .leading)
            Spacer()
            value.font(Theme.mono(detailed ? 12 : 11))
        }
    }

    private var dot: Text {
        Text(" · ").foregroundColor(Theme.textTertiary)
    }

    // MARK: - Level-based highlighting

    // Color logic: green/gray-white — all fine, yellow — borderline, red — a problem.
    // Thresholds are configurable in system settings.
    private func loadColor(_ v: Double?, gpu: Bool = false) -> Color {
        guard let v else { return Theme.textTertiary }
        if v * 100 >= Double(gpu ? gpuRed : loadRed) { return Theme.accentRed }
        if v * 100 >= Double(gpu ? gpuYellow : loadYellow) { return Theme.accentYellow }
        return Theme.textSecondary
    }

    /// Temperature has no user threshold. Apple publishes no limit and Apple
    /// Silicon sits at 90-100 °C under load by design, so any fixed number
    /// invents a verdict; macOS already weighs the chip, its cooling and the
    /// room and publishes one. Every temperature on the tab — cpu, gpu, ssd,
    /// battery — takes its colour from that single signal, because they are all
    /// symptoms of the same machine being hot.
    private func tempColor(_ t: Double?) -> Color {
        guard t != nil else { return Theme.textTertiary }
        switch stats.sample.thermal {
        case .critical: return Theme.accentRed
        case .warning: return Theme.accentYellow
        case .normal: return colorful ? Theme.accentGreen : Theme.textSecondary
        case nil: return Theme.textSecondary   // no signal — no verdict
        }
    }

    // MARK: - Values

    private func loadAndTemp(_ load: Double?, _ temp: Double?, gpu: Bool = false) -> Text {
        Text(StatsFormatting.percent(load)).foregroundColor(loadColor(load, gpu: gpu))
            + dot
            + Text(tempText(temp)).foregroundColor(tempColor(temp))
    }

    /// SPEC: docs/spec.md — Monitor, busy cores.
    private func cpuValue(_ s: StatsSample) -> Text {
        var text = Text(StatsFormatting.percent(s.cpuLoad)).foregroundColor(loadColor(s.cpuLoad))
        if let busy = s.cpuBusyCores, let cores = s.cpuCores, cores > 0 {
            text = text + dot + Text("\(busy)/\(cores)").foregroundColor(loadColor(Double(busy) / Double(cores)))
        }
        return text + dot + Text(tempText(s.cpuTemp)).foregroundColor(tempColor(s.cpuTemp))
    }

    private func gpuValue(_ s: StatsSample) -> Text {
        // PMU chips have no dedicated GPU sensor — don't show a dash
        guard s.gpuTemp != nil else {
            return Text(StatsFormatting.percent(s.gpuLoad))
                .foregroundColor(loadColor(s.gpuLoad, gpu: true))
        }
        return loadAndTemp(s.gpuLoad, s.gpuTemp, gpu: true)
    }

    /// Memory: the figure is RAM used, swap alongside — they no longer
    /// include each other (the old sum read as if swap were on top of it).
    /// Each figure carries its OWN verdict: the used figure follows macOS's
    /// pressure signal, the swap figure follows how much of a RAM's worth is on
    /// disk. SPEC: docs/spec.md — "Memory (monitor)".
    private func memValue(_ s: StatsSample) -> Text {
        let used = strainColor(MemoryStrain.fromPressure(s.memPressure))
        let onDisk = strainColor(MemoryStrain.fromSwap(
            swapBytes: s.swapUsed, physicalBytes: s.memTotal,
            yellowPercent: swapYellow, redPercent: swapRed))
        var text = Text(StatsFormatting.gb(s.memUsed)).foregroundColor(used)
            + Text(" / \(StatsFormatting.gb(s.memTotal)) \(t(.unitGB))").foregroundColor(Theme.textSecondary)
        // if there is swap — clarify how much of it went to disk;
        // with its own unit: a bare "swap 2.0" left the scale ambiguous
        if let swap = s.swapUsed, swap > 50_000_000 {
            text = text + Text("  swap \(StatsFormatting.gb(swap)) \(t(.unitGB))")
                .foregroundColor(onDisk)
        }
        return text
    }

    private func strainColor(_ level: MemoryStrain.Level) -> Color {
        switch level {
        case .critical: return Theme.accentRed
        case .warning: return Theme.accentYellow
        case .normal: return colorful ? Theme.accentGreen : Theme.textSecondary
        case .unknown: return Theme.textSecondary // no signal — no verdict
        }
    }

    // both arrows use informational colors (not status): ↓ blue, ↑ cyan
    private func netValue(_ s: StatsSample) -> Text {
        Text("↓ \(speedText(s.netDown))").foregroundColor(colorful ? Theme.accentBlue : Theme.textSecondary)
            + Text("   ")
            + Text("↑ \(speedText(s.netUp))").foregroundColor(colorful ? Theme.accentCyan : Theme.textSecondary)
    }

    private func diskValue(_ s: StatsSample) -> Text {
        guard let free = s.diskFree, let total = s.diskTotal, total > 0 else {
            return Text("—").foregroundColor(Theme.textTertiary)
        }
        let usedShare = (total - free) / total
        let usedPercent = Int((usedShare * 100).rounded())
        // the disk has its own thresholds: below diskYellow is normal
        let diskColor: Color = usedShare * 100 >= Double(diskRed)
            ? Theme.accentRed
            : usedShare * 100 >= Double(diskYellow) ? Theme.accentYellow : Theme.textSecondary
        var result: Text
        switch diskDisplay {
        case .used:
            // used/total — the convention in system monitors; decimal GB like Finder
            result = Text("\(StatsFormatting.diskGb(total - free))/\(StatsFormatting.diskGb(total)) \(t(.unitGB))")
                .foregroundColor(Theme.textSecondary)
                + dot
                + Text("\(usedPercent)%").foregroundColor(diskColor)
        case .free:
            result = Text("\(StatsFormatting.diskGb(free)) \(t(.unitGB)) \(t(.statFree))").foregroundColor(diskColor)
        }
        if let t = s.ssdTemp {
            result = result + dot
                + Text(tempText(t)).foregroundColor(tempColor(t))
        }
        return result
    }

    private func batteryIcon(_ b: BatteryInfo) -> String {
        if b.isCharging { return "battery.100percent.bolt" }
        guard let p = b.percent else { return "battery.100percent" }
        switch p {
        case ..<13: return "battery.0percent"
        case ..<38: return "battery.25percent"
        case ..<63: return "battery.50percent"
        case ..<88: return "battery.75percent"
        default: return "battery.100percent"
        }
    }

    private func batteryColor(_ b: BatteryInfo) -> Color {
        guard let p = b.percent else { return Theme.textTertiary }
        if p <= battRed { return Theme.accentRed }
        if p <= battYellow { return Theme.accentYellow }
        return colorful ? Theme.accentGreen : Theme.textSecondary
    }

    func batteryValue(_ b: BatteryInfo) -> Text {
        let percent: Text = b.percent.map {
            Text("\($0)%").foregroundColor(batteryColor(b))
        } ?? Text("—").foregroundColor(Theme.textTertiary)
        var value = percent
        if let temperature = b.tempC {
            value = value + dot
                + Text(tempText(temperature)).foregroundColor(tempColor(temperature))
        }
        return value
            + (b.isCharging
                ? dot + Text(t(.statCharging)).foregroundColor(colorful ? Theme.accentGreen : Theme.textSecondary)
                : Text(""))
    }

    private func healthValue(_ b: BatteryInfo) -> Text {
        var parts: [Text] = []
        if let h = b.healthPercent {
            parts.append(
                Text("\(h)%")
                    .foregroundColor(h < 80 ? Theme.accentYellow : Theme.textSecondary)
            )
        }
        if let c = b.cycles {
            parts.append(Text("\(c) \(t(.statCycles))").foregroundColor(Theme.textSecondary))
        }
        guard var result = parts.first else {
            return Text("—").foregroundColor(Theme.textTertiary)
        }
        for part in parts.dropFirst() {
            result = result + dot + part
        }
        return result
    }

    private func powerValue(_ b: BatteryInfo) -> Text {
        var parts: [Text] = []
        if let a = b.adapterWatts {
            parts.append(Text("\(t(.statAdapter)) \(a)\(t(.unitW))").foregroundColor(Theme.textSecondary))
        }
        if let w = b.batteryWatts, abs(w) > 0.5 {
            parts.append(
                w > 0
                    ? Text("\(t(.statCharge)) +\(wattsText(w))").foregroundColor(colorful ? Theme.accentGreen : Theme.textSecondary)
                    : Text("\(t(.statDraw)) \(wattsText(w))").foregroundColor(colorful ? Theme.accentOrange : Theme.textSecondary)
            )
        }
        guard var result = parts.first else {
            return Text("—").foregroundColor(Theme.textTertiary)
        }
        for part in parts.dropFirst() {
            result = result + dot + part
        }
        return result
    }

    // MARK: - Localized units

    // Decimal units (1 MB = 10^6), matching Finder, the torrent rows and the
    // converter — the old binary divisors under-reported rates by up to 5%
    // and disagreed with every other speed shown in the app.
    private func speedText(_ v: Double?) -> String {
        guard let v else { return "—" }
        if v >= 1_000_000 { return String(format: "%.1f %@", v / 1_000_000, t(.unitMBs)) }
        if v >= 1000 { return String(format: "%.0f %@", v / 1000, t(.unitKBs)) }
        return "\(Int(v)) \(t(.unitBs))"
    }

    private func agoText(_ uptime: TimeInterval?) -> String {
        let duration = StatsFormatting.uptime(
            uptime, day: t(.unitDay), hour: t(.unitHour), minute: t(.unitMin)
        )
        return L10n.fill(.agoFormat, lang, duration)
    }

    private func wattsText(_ v: Double?) -> String {
        guard let v else { return "—" }
        return String(format: "%.0f%@", abs(v), t(.unitW))
    }
}

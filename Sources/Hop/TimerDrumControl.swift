import AppKit
import HopCore
import SwiftUI

/// The drum: a linear minute strip for setting the countdown fast. Drag
/// anywhere on the strip — the value follows the finger, coasts on release,
/// ticks a haptic per minute and snaps to whole minutes. The quick starts
/// along the right edge cover the values a timer is actually set for, so
/// most uses never drag at all. Digit-scrubbing the display stays for
/// precision; this control is for speed.
///
/// All the physics live in `TimerDrum` (HopCore, tested) — this view is
/// only the rendering and the drag plumbing. SPEC: docs/spec.md — "Timer".
struct TimerDrumControl: View {
    @ObservedObject var engine: TimerEngine
    let lang: AppLanguage

    /// The drum's current value in minutes. Resets to 5 every time the
    /// control appears — the one duration nobody should have to drag to.
    @State private var minutes: Double = 5
    @State private var dragging = false
    @State private var lastDragX: CGFloat?
    @State private var velocity: Double = 0 // points per second
    @State private var lastDragTime: Date?
    @State private var coastTimer: Timer?
    @State private var stripWidth: Double = 0

    private var snappedMinutes: Int { TimerDrum.snapped(minutes) }

    var body: some View {
        HStack(spacing: 10) {
            drumStrip
            quickStarts
        }
        .onAppear {
            minutes = 5
        }
        .onDisappear { stopCoast() }
    }

    /// The strip itself: a track filling with the value, a thumb at the
    /// end. Dragging horizontally maps points to minutes through the drum.
    private var drumStrip: some View {
        GeometryReader { geo in
            let fraction = CGFloat(minutes / Double(TimerDrum.maximumMinutes))
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.divider)
                Capsule()
                    .fill(Theme.textSecondary.opacity(0.6))
                    .frame(width: max(14, geo.size.width * fraction))
                Circle()
                    .fill(Theme.textPrimary)
                    .frame(width: 10, height: 10)
                    .offset(x: max(2, geo.size.width * fraction - 5))
            }
            .frame(height: 14)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if !dragging {
                            dragging = true
                            stopCoast()
                            // A touch plants the value where the finger
                            // landed — the strip is absolute, not relative.
                            stripWidth = Double(geo.size.width)
                            minutes = TimerDrum.minutes(atX: Double(value.location.x), width: stripWidth)
                            lastDragX = value.location.x
                            lastDragTime = Date()
                            return
                        }
                        let now = Date()
                        if let lastX = lastDragX, let lastT = lastDragTime {
                            let dx = Double(value.location.x - lastX)
                            let dt = now.timeIntervalSince(lastT)
                            if dt > 0 { velocity = dx / dt }
                            let old = minutes
                            minutes = TimerDrum.minutes(atX: Double(value.location.x), width: stripWidth)
                            if TimerDrum.ticked(from: old, to: minutes) { tick() }
                        }
                        lastDragX = value.location.x
                        lastDragTime = now
                    }
                    .onEnded { _ in
                        dragging = false
                        lastDragX = nil
                        let idle = lastDragTime.map { Date().timeIntervalSince($0) } ?? 0
                        velocity = TimerDrum.releaseVelocity(velocity, idle: idle)
                        // A flick coasts; a placement does not.
                        if TimerDrum.shouldCoast(velocity: velocity, minutes: minutes) {
                            startCoast()
                        } else {
                            snapAndCommit()
                        }
                        velocity = 0
                    }
            )
        }
        .frame(height: 24)
        .help("\(snappedMinutes) min")
    }

    private var quickStarts: some View {
        HStack(spacing: 8) {
            ForEach(TimerDrum.quickStarts, id: \.self) { preset in
                Button {
                    minutes = Double(preset)
                    commit()
                } label: {
                    Text("\(preset)")
                        .font(Theme.mono(10))
                        .foregroundStyle(snappedMinutes == preset ? Theme.textPrimary : Theme.textTertiary)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("\(preset) min")
            }
        }
    }

    private func tick() {
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
    }

    // MARK: - Coasting

    /// Exponential decay after release: a display-linked timer steps the
    /// value by the decayed velocity until the drum itself says stop.
    private func startCoast() {
        let releaseVelocity = velocity
        let started = Date()
        let timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [self] t in
            let elapsed = Date().timeIntervalSince(started)
            let v = TimerDrum.coastVelocity(atElapsed: elapsed, release: releaseVelocity)
            guard TimerDrum.shouldCoast(velocity: v, minutes: minutes) else {
                t.invalidate()
                snapAndCommit()
                return
            }
            let old = minutes
            minutes = TimerDrum.coasted(minutes, velocity: v, dt: 1.0 / 60.0, width: stripWidth)
            if TimerDrum.ticked(from: old, to: minutes) { tick() }
        }
        coastTimer = timer
    }

    private func stopCoast() {
        coastTimer?.invalidate()
        coastTimer = nil
    }

    private func snapAndCommit() {
        stopCoast()
        minutes = Double(TimerDrum.snapped(minutes))
        commit()
    }

    /// The drum sets the duration but never starts the clock — starting is
    /// the transport's job, and a control that fires the timer on release
    /// would punish exploration.
    private func commit() {
        guard snappedMinutes >= 1 else { return }
        engine.setDuration(TimeInterval(snappedMinutes * 60))
    }
}

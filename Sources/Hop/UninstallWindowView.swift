import AppKit
import HopCore
import SwiftUI
import UniformTypeIdentifiers

/// The uninstaller's window: drop an app or pick one, see everything it left
/// behind with sizes, untick what should stay, and move the rest to the trash.
///
/// Two things this window refuses to do, because they are what the category is
/// known for: delete anything outright (it all goes to the trash, so a mistake
/// costs a restore rather than the file), and claim a clean sweep. The report
/// ends with what STAYED and why.
struct UninstallWindowView: View {
    @EnvironmentObject var model: AppModel
    @ObservedObject var uninstall: UninstallController
    let lang: AppLanguage
    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    var preview = false

    @State private var targeted = false

    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }
    @State private var expandedLeftovers: Set<String> = []

    /// The window's inset. Applied to each part rather than to the window, so a
    /// scrolling list can carry it INSIDE itself: with the inset on the
    /// outside, the scroll bar sits at the edge of the CONTENT and draws over
    /// the rows. Inside, the rows stop short of the bar and the bar runs down
    /// the edge of the window, where it belongs.
    private static let inset: CGFloat = 18

    var body: some View {
        if preview { previewBody } else { window }
    }

    /// What the clean-up found, and nothing to press: the picture beside a switch
    /// has to fit whole.
    private var previewBody: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            ownerSection(title: t(.uninstallAllCaches), owners: uninstall.cacheOwners,
                         action: "", toggle: { _ in }, toggleAll: { _ in }, run: {})
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Theme.panelBackground)
    }

    private var window: some View {
        VStack(alignment: .leading, spacing: 14) {
            header.padding(.horizontal, Self.inset)
            if let report = uninstall.report {
                self.report(report).padding(.horizontal, Self.inset)
            } else if uninstall.mode == .clean {
                cleanBody
            } else if uninstall.target == nil {
                uninstallPicker
            } else {
                appHeader.padding(.horizontal, Self.inset)
                traceList
                mixedNote.padding(.horizontal, Self.inset)
                footer.padding(.horizontal, Self.inset)
            }
        }
        .padding(.vertical, Self.inset)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        // SPEC: docs/spec.md — "Uninstaller", the window answers a click before the disk does.
        .disabled(uninstall.state == .working)
        .overlay(alignment: .topTrailing) {
            if uninstall.state == .working {
                ProgressView().controlSize(.small).padding(Self.inset)
            }
        }
        // The window follows its content: with only the drop plate on screen a
        // fixed height left a dark void under it, the same gap the converter
        // and the archives had before they learned to fit.
        .background(GeometryReader { geo in
            Color.clear
                .onAppear { model.uninstallContentHeight = geo.size.height }
                .onChange(of: geo.size.height) { _, height in
                    model.uninstallContentHeight = height
                }
        })
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.panelBackground)
        .snapshotAwareDrop(of: [.fileURL], isTargeted: $targeted) { providers in
            Task {
                for provider in providers {
                    if let url = await DroppedFiles.url(from: provider) {
                        uninstall.choose(path: url.path)
                        break
                    }
                }
            }
            return true
        }
    }

    // MARK: - Head

    private var header: some View {
        HStack {
            // A chosen app is a click away from being the WRONG app, so the way
            // back has to be where a way back always is: an arrow at the left
            // of the title. "another app" said the same thing in words and did
            // not read as back.
            if uninstall.target != nil || uninstall.report != nil {
                Button { uninstall.back() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 22, height: 22)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverHighlight(5)
                .help(t(.uninstallBack))
            }
            Text(t(uninstall.mode == .clean ? .uninstallModeClean : .uninstallLabel))
                .font(Theme.font(.title, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            if !preview {
            Button { uninstall.promptToChoose() } label: {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 24, height: 24)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverHighlight(5)
            .help(t(.uninstallPick))
            }
        }
    }

    /// Removing an app: the drop plate, then every app on this Mac, so a
    /// removal is a click and not only a drag.
    private var uninstallPicker: some View {
        // ONE scroll for the whole screen rather than a scrolling list inside a
        // tall window: the plate scrolls up with the apps, the list runs to the
        // bottom of the window, and there is no second bar inside the first.
        SnapshotAwareScroll {
            VStack(alignment: .leading, spacing: 10) {
                dropPlate.padding(.horizontal, Self.inset)
                Group {
                    scanningNote
                    removedSection.padding(.bottom, 14)
                    leftoverSection.padding(.bottom, 14)
                }
                .padding(.horizontal, Self.inset)
                HStack(spacing: 8) {
                    Text(t(.uninstallPickApp))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                    Spacer(minLength: 8)
                    // Name or size. A list of a hundred apps answers "what
                    // shall I remove" only when the big ones can come first.
                    ForEach(UninstallController.AppSort.allCases, id: \.rawValue) { order in
                        Button { uninstall.appSort = order } label: {
                            Text(t(order == .name ? .uninstallSortName : .uninstallSortSize))
                                .font(Theme.font(.micro))
                                .foregroundStyle(uninstall.appSort == order
                                                 ? Theme.textPrimary : Theme.textTertiary)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .hoverDim()
                        .help(t(order == .name ? .uninstallSortName : .uninstallSortSize))
                    }
                }
                .padding(.horizontal, Self.inset)
                VStack(spacing: 3) {
                    ForEach(uninstall.installedApps) { app in
                        Button { uninstall.choose(path: app.path) } label: {
                            HStack(spacing: 8) {
                                Image(nsImage: app.icon)
                                    .resizable()
                                    .frame(width: 18, height: 18)
                                Text(Substitutions.isolate(app.name))
                                    .font(Theme.font(.caption))
                                    .foregroundStyle(Theme.textPrimary)
                                    .lineLimit(1)
                                Spacer(minLength: 8)
                                if app.weighed {
                                    // total first, then what it is made of: the
                                    // bundle plus everything of its elsewhere
                                    Text(Self.sizeText(app.totalBytes))
                                        .font(Theme.font(.micro))
                                        .foregroundStyle(Theme.textSecondary)
                                        .monospacedDigit()
                                    // NAMED parts. The second number is not the
                                    // cache: it is everything the app left in a
                                    // couple of dozen places — support, its
                                    // container, preferences, logs, and the
                                    // cache among them — and calling that
                                    // "cache" would make removing it sound
                                    // harmless.
                                    Text("(\(Self.sizeText(app.appBytes)) \(t(.uninstallPartApp)) + \(Self.sizeText(app.traceBytes)) \(t(.uninstallPartData)))")
                                        .font(Theme.font(.micro))
                                        .foregroundStyle(Theme.textTertiary)
                                        .monospacedDigit()
                                } else {
                                    Text(Substitutions.isolate(app.identifier))
                                        .font(Theme.font(.micro))
                                        .foregroundStyle(Theme.textTertiary)
                                        .lineLimit(1)
                                        .truncationMode(.head)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
                        .hoverHighlight(6)
                    }
                }
                .padding(.horizontal, Self.inset)
            }
        }
    }

    /// Everything that is cleaning up rather than removing: caches by app,
    /// installers, leftovers of apps long gone, and the trash. One screen, because
    /// they are one intention and three of them do not deserve three windows.
    private var cleanBody: some View {
        SnapshotAwareScroll {
            // 28 rather than 16: a section ends in a button and the next one
            // opens with a tick, and at 16 those two lines read as one row.
            VStack(alignment: .leading, spacing: 28) {
                scanningNote
                ownerSection(title: t(.uninstallAllCaches), owners: uninstall.cacheOwners,
                             action: t(.uninstallClearCache)) { index in
                    uninstall.cacheOwners[index].ticked.toggle()
                } toggleAll: { on in
                    for index in uninstall.cacheOwners.indices {
                        uninstall.cacheOwners[index].ticked = on
                    }
                } run: {
                    uninstall.clearTickedCaches()
                }
                removedSection
                leftoverSection
                installersBody
                heavySection
                trashSection
            }
            .padding(.horizontal, Self.inset)
            .padding(.bottom, 4)
        }
    }

    /// SPEC: docs/spec.md — "Leftovers, by name and by file", the line that explains macOS's question.
    @ViewBuilder private var scanningNote: some View {
        if uninstall.scanning {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 7) {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 11, height: 11)
                    Text(t(.uninstallScanning))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                }
                Text(t(.uninstallAccessNote))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, 2)
        }
    }

    /// SPEC: docs/spec.md — "Removed apps, by their installer records".
    @ViewBuilder private var removedSection: some View {
        if !uninstall.removedApps.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(t(.uninstallRemovedApps))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(uninstall.removedApps) { app in
                    HStack(spacing: 8) {
                        tick(app.ticked) {
                            guard let index = uninstall.removedApps.firstIndex(where: { $0.id == app.id })
                            else { return }
                            uninstall.removedApps[index].ticked.toggle()
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            Text(Substitutions.isolate(app.names.joined(separator: ", ")))
                                .font(Theme.font(.caption))
                                .foregroundStyle(Theme.textPrimary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            Text(Substitutions.isolate(app.receipt))
                                .font(Theme.font(.micro))
                                .foregroundStyle(Theme.textTertiary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        Spacer(minLength: 8)
                        badge(t(.uninstallGoneBadge), color: Theme.accentOrange)
                        Button { uninstall.choose(removed: app) } label: {
                            Image(systemName: "chevron.forward")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)
                                .frame(width: 20, height: 18)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .hoverHighlight(4)
                        .help(t(.tipExpand))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
                }
                if !preview {
                    HStack {
                        selectAll(uninstall.removedApps.allSatisfy(\.ticked), enabled: true) { on in
                            for index in uninstall.removedApps.indices {
                                uninstall.removedApps[index].ticked = on
                            }
                        }
                        Spacer()
                        Button { uninstall.removeTickedRemovedApps() } label: {
                            Text(t(.uninstallRemoveLeftovers))
                                .font(Theme.font(.caption, weight: .bold))
                                .foregroundStyle(Theme.playFg)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .hoverDim()
                        .disabled(!uninstall.removedApps.contains(where: \.ticked))
                    }
                }
            }
        }
    }

    /// SPEC: docs/spec.md — "Leftovers, by name and by file".
    @ViewBuilder private var leftoverSection: some View {
        if !uninstall.leftovers.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(t(.uninstallLeftovers))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(uninstall.leftovers) { owner in
                    leftoverRow(owner)
                }
                if !preview {
                    HStack {
                        selectAll(uninstall.leftovers.allSatisfy(\.ticked), enabled: true) { on in
                            for index in uninstall.leftovers.indices {
                                uninstall.leftovers[index].ticked = on
                            }
                        }
                        Spacer()
                        Button { uninstall.removeTickedLeftovers() } label: {
                            Text(t(.uninstallRemoveLeftovers))
                                .font(Theme.font(.caption, weight: .bold))
                                .foregroundStyle(Theme.playFg)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .hoverDim()
                        .disabled(!uninstall.leftovers.contains(where: \.ticked))
                    }
                }
            }
        }
    }

    private func tick(_ on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: on ? "checkmark.square.fill" : "square")
                .font(.system(size: 12))
                .foregroundStyle(on ? Theme.textPrimary : Theme.textTertiary)
                .frame(width: 18, height: 18)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverDim()
    }

    private func leftoverRow(_ owner: UninstallController.CacheOwner) -> some View {
        let open = expandedLeftovers.contains(owner.id) || (Snapshot.active && owner.ticked)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                tick(owner.ticked) {
                    guard let index = uninstall.leftovers.firstIndex(where: { $0.id == owner.id }) else { return }
                    uninstall.leftovers[index].ticked.toggle()
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(Substitutions.isolate(owner.name))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text(Substitutions.isolate(owner.identifier))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength: 8)
                Text(Self.sizeText(owner.chosenBytes))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .monospacedDigit()
                Button {
                    if expandedLeftovers.remove(owner.id) == nil { expandedLeftovers.insert(owner.id) }
                } label: {
                    Image(systemName: open ? "chevron.up" : "chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 20, height: 18)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverHighlight(4)
                .help(t(open ? .tipCollapse : .tipExpand))
            }
            if open {
                ForEach(owner.paths, id: \.self) { path in
                    HStack(spacing: 8) {
                        tick(owner.ticked && !owner.skipped.contains(path)) {
                            uninstall.toggleLeftoverPath(owner.identifier, path)
                        }
                        Text(Substitutions.isolate((path as NSString).abbreviatingWithTildeInPath))
                            .font(Theme.font(.micro))
                            .foregroundStyle(Theme.textSecondary)
                            .lineLimit(1)
                            .truncationMode(.head)
                        Spacer(minLength: 8)
                        Text(Self.sizeText(owner.sizes[path] ?? 0))
                            .font(Theme.font(.micro))
                            .foregroundStyle(Theme.textTertiary)
                            .monospacedDigit()
                    }
                    .padding(.leading, 18)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
    }

    /// A list of apps (or identifiers) with a size each and one button.
    @ViewBuilder private func ownerSection(
        title: String, owners: [UninstallController.CacheOwner], action: String,
        toggle: @escaping (Int) -> Void, toggleAll: @escaping (Bool) -> Void,
        run: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(owners.enumerated()), id: \.element.id) { index, owner in
                HStack(spacing: 8) {
                    Button { toggle(index) } label: {
                        Image(systemName: owner.ticked ? "checkmark.square.fill" : "square")
                            .font(.system(size: 12))
                            .foregroundStyle(owner.ticked ? Theme.textPrimary : Theme.textTertiary)
                            .frame(width: 18, height: 18)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.uninstallScanning))
                    .hoverDim()
                    // The section heading already says what these rows are; the
                    // same sentence under every one of them was noise.
                    Text(Substitutions.isolate(owner.name))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Spacer(minLength: 8)
                    // The picture has to say WHAT is being removed: a name and
                    // a size beside a tick read as the app itself going in the
                    // bin.
                    if preview {
                        Text(t(.uninstallCacheWord))
                            .font(Theme.font(.micro))
                            .foregroundStyle(Theme.textTertiary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Theme.chipBg, in: RoundedRectangle(cornerRadius: 4))
                    }
                    Text(Self.sizeText(owner.bytes))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .monospacedDigit()
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
            }
            // "all" sits at the BOTTOM LEFT, its box in the same column as
            // every other box in the list and its line level with the button it
            // feeds. At the top right it was a stray control above the ticks it
            // belongs to.
            if !preview {
            HStack {
                selectAll(!owners.isEmpty && owners.allSatisfy(\.ticked),
                          enabled: !owners.isEmpty, toggleAll: toggleAll)
                Spacer()
                Button(action: run) {
                    Text(action)
                        .font(Theme.font(.caption, weight: .bold))
                        .foregroundStyle(Theme.playFg)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverDim()
                .disabled(!owners.contains(where: \.ticked))
            }
            }
        }
    }

    /// One tick for a whole section. A list of forty apps holding a cache is a
    /// list nobody ticks forty times; ticking all of them is the common case
    /// here, and the second click clears the lot again.
    private func selectAll(_ on: Bool, enabled: Bool,
                           toggleAll: @escaping (Bool) -> Void) -> some View {
        Button { toggleAll(!on) } label: {
            HStack(spacing: 5) {
                Image(systemName: on ? "checkmark.square.fill" : "square")
                    .font(.system(size: 12))
                    .foregroundStyle(on ? Theme.textPrimary : Theme.textTertiary)
                    .frame(width: 18, height: 18)
                Text(t(.uninstallSelectAll))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(.leading, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.uninstallSelectAll))
        .hoverDim()
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
        .help(t(.uninstallSelectAll))
    }

    /// Big app data with no tick and no button: the honest answer to "why is
    /// Telegram not in the cache list" is that its 23 GB is cache and data in one
    /// folder, and only Telegram knows which is which.
    @ViewBuilder private var heavySection: some View {
        if !uninstall.heavyData.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(t(.uninstallHeavySection))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(uninstall.heavyData) { owner in
                    HStack(spacing: 8) {
                        Text(Substitutions.isolate(owner.name))
                            .font(Theme.font(.caption))
                            .foregroundStyle(Theme.textSecondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer(minLength: 8)
                        Text(Self.sizeText(owner.bytes))
                            .font(Theme.font(.micro))
                            .foregroundStyle(Theme.textTertiary)
                            .monospacedDigit()
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
                }
            }
        }
    }

    /// The trash, with a number and the only irreversible button in the module.
    private var trashSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(t(.uninstallTrashSection))
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
            HStack(spacing: 8) {
                Image(systemName: "trash")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textSecondary)
                Text("\(uninstall.trashItems) · \(Self.sizeText(uninstall.trashBytes))")
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textPrimary)
                    .monospacedDigit()
                Spacer()
                if uninstall.emptyingTrash {
                    ProgressView().controlSize(.small).frame(width: 11, height: 11)
                }
                Button { uninstall.emptyTrash() } label: {
                    HoverLabel(text: t(.uninstallEmptyTrash), size: 10, color: Theme.accentRed)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.uninstallEmptyTrash))
                .disabled(uninstall.trashItems == 0 || uninstall.emptyingTrash)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
        }
    }

    /// What the cache mode will not touch, with its size: the honest half of
    /// "clear the cache".
    @ViewBuilder private var mixedNote: some View {
        if uninstall.mode == .clean, !uninstall.mixed.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                Text(t(.uninstallMixedNote))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(uninstall.mixed) { trace in
                    Text("• \(Substitutions.isolate(trace.name)) · \(Self.sizeText(trace.bytes))")
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
        }
    }

    /// The installers list: no app involved, so it has its own body and its own
    /// button.
    private var installersBody: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(t(.uninstallInstallersNote))
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
            if uninstall.installers.isEmpty, !uninstall.scanning {
                Text(t(.uninstallNoInstallers))
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textTertiary)
                    .padding(.vertical, 10)
            } else {
                VStack(spacing: 4) {
                    Group {
                        ForEach(Array(uninstall.installers.enumerated()), id: \.element.id) {
                            index, file in
                            HStack(spacing: 8) {
                                Button { uninstall.installers[index].ticked.toggle() } label: {
                                    Image(systemName: file.ticked
                                          ? "checkmark.square.fill" : "square")
                                        .font(.system(size: 12))
                                        .foregroundStyle(file.ticked
                                                         ? Theme.textPrimary : Theme.textTertiary)
                                        .frame(width: 18, height: 18)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .help(t(.uninstallNoInstallers))
                                .hoverDim()
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(Substitutions.isolate(file.found.name))
                                        .font(Theme.font(.caption))
                                        .foregroundStyle(Theme.textPrimary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                    Text(Self.dateText(file.found.modified))
                                        .font(Theme.font(.micro))
                                        .foregroundStyle(Theme.textTertiary)
                                }
                                Spacer(minLength: 8)
                                Text(Self.sizeText(file.found.bytes))
                                    .font(Theme.font(.micro))
                                    .foregroundStyle(Theme.textTertiary)
                                    .monospacedDigit()
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
                HStack {
                    selectAll(!uninstall.installers.isEmpty
                              && uninstall.installers.allSatisfy(\.ticked),
                              enabled: !uninstall.installers.isEmpty) { on in
                        for index in uninstall.installers.indices {
                            uninstall.installers[index].ticked = on
                        }
                    }
                    Spacer()
                    Button { uninstall.removeTickedInstallers() } label: {
                        Text(t(.uninstallRemoveInstallers))
                            .font(Theme.font(.caption, weight: .bold))
                            .foregroundStyle(Theme.playFg)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.uninstallRemoveInstallers))
                    .hoverDim()
                    .disabled(!uninstall.installers.contains(where: \.ticked))
                }
            }
        }
    }

    /// A size a person can read: gigabytes when it is gigabytes, megabytes when
    /// it is not. A list of "0.0 GB" says nothing about which row is worth a
    /// click.
    static func sizeText(_ bytes: Int64) -> String {
        let gb = Double(bytes) / 1_000_000_000
        if gb >= 1 { return String(format: "%.1f GB", gb) }
        let mb = Double(bytes) / 1_000_000
        return mb >= 10 ? String(format: "%.0f MB", mb) : String(format: "%.1f MB", mb)
    }

    /// Built once: a DateFormatter costs real work to create, and this runs per
    /// row of a list that can hold every app on the Mac.
    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    private static func dateText(_ date: Date) -> String {
        dayFormatter.string(from: date)
    }

    private var dropPlate: some View {
        DropPlate(targeted: targeted, help: t(.uninstallPick), browse: uninstall.promptToChoose) {
            VStack(spacing: 8) {
                Image(systemName: "trash")
                    .font(.system(size: 22))
                    .foregroundStyle(targeted ? Theme.editing : Theme.textTertiary)
                Text(t(.uninstallDrop))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                Text(t(.uninstallTrashNote))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 34)
        }
    }

    @ViewBuilder private var appHeader: some View {
        if let target = uninstall.target {
            HStack(spacing: 10) {
                Image(nsImage: target.icon)
                    .resizable()
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Substitutions.isolate(target.name))
                        .font(Theme.font(.body, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(Substitutions.isolate(target.bundleIdentifier,
                                               or: Substitutions.isolate(target.path)))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer()
            }
        }
    }

    // MARK: - What was found

    private var traceList: some View {
        SnapshotAwareScroll {
            VStack(spacing: 4) {
                ForEach(Array(uninstall.traces.enumerated()), id: \.element.id) { index, trace in
                    row(trace, index: index)
                }
                if uninstall.traces.isEmpty, uninstall.state != .scanning {
                    Text(t(.uninstallNothingFound))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textTertiary)
                        .padding(.vertical, 12)
                }
            }
            .padding(.horizontal, Self.inset)
        }
        .frame(maxHeight: Snapshot.active ? nil : 320)
    }

    private func row(_ trace: UninstallController.Trace, index: Int) -> some View {
        HStack(spacing: 8) {
            Button {
                uninstall.traces[index].ticked.toggle()
            } label: {
                Image(systemName: trace.ticked ? "checkmark.square.fill" : "square")
                    .font(.system(size: 12))
                    .foregroundStyle(trace.ticked ? Theme.textPrimary : Theme.textTertiary)
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(t(.uninstallNothingFound))
            .hoverDim()
            VStack(alignment: .leading, spacing: 1) {
                Text(Substitutions.isolate(trace.name))
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                HStack(spacing: 6) {
                    Text(Substitutions.isolate(trace.path))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(1)
                        .truncationMode(.head)
                    if trace.candidate.shared {
                        badge(t(.uninstallShared), color: Theme.accentYellow)
                    } else if !trace.candidate.byIdentifier {
                        badge(t(.uninstallByName), color: Theme.textTertiary)
                    }
                    if AppUninstall.needsAdmin(path: trace.path, kind: trace.kind) {
                        badge(t(.uninstallNeedsAdmin), color: Theme.textTertiary)
                    }
                }
            }
            Spacer(minLength: 8)
            Text(Self.sizeText(trace.bytes))
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
                .monospacedDigit()
                .opacity(trace.bytes > 10_000_000 ? 1 : 0)   // hide noise for tiny plists
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
    }

    private func badge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(Theme.font(.micro, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 4)
            .padding(.vertical, 1)
            .background(Theme.chipBg, in: RoundedRectangle(cornerRadius: 3))
    }

    // MARK: - Foot

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            if uninstall.blockedByRunning {
                Text(t(.uninstallCantQuit))
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.accentRed)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 10) {
                Text(t(.uninstallTrashNote))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Button {
                    Task { await uninstall.removeTicked() }
                } label: {
                    Text(uninstall.needsAdmin ? t(.uninstallRemoveAdmin)
                                              : t(.uninstallRemove))
                        .font(Theme.font(.caption, weight: .bold))
                        .foregroundStyle(Theme.playFg)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.uninstallTrashNote))
                .hoverDim()
                .disabled(uninstall.state == .working || uninstall.totalBytes == 0
                          && !uninstall.traces.contains(where: \.ticked))
            }
        }
    }

    private func report(_ report: UninstallController.Report) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(t(.uninstallDone)) · \(report.trashed)")
                .font(Theme.font(.callout, weight: .semibold))
                .foregroundStyle(Theme.accentGreen)
            if !report.failed.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t(.uninstallFailed))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.accentRed)
                    ForEach(report.failed, id: \.self) { path in
                        Text(Substitutions.isolate(path))
                            .font(Theme.font(.micro))
                            .foregroundStyle(Theme.textTertiary)
                            .lineLimit(1)
                            .truncationMode(.head)
                    }
                }
            }
            // Refused by macOS rather than failed: the fix is a switch in System
            // Settings, and saying so is the difference between a dead end and a
            // next step.
            if !report.needsFullDisk.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text(t(.uninstallNeedsFullDisk))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.accentYellow)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(report.needsFullDisk, id: \.self) { path in
                        Text(Substitutions.isolate(path))
                            .font(Theme.font(.micro))
                            .foregroundStyle(Theme.textTertiary)
                            .lineLimit(1)
                            .truncationMode(.head)
                    }
                    Button {
                        if let url = URL(string:
                            "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles") {
                            NSWorkspace.shared.open(url)
                        }
                    } label: {
                        HoverLabel(text: t(.uninstallOpenFullDisk), size: 9.5,
                                   color: Theme.textSecondary)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.uninstallOpenFullDisk))
                }
            }
            // The honest half: what no uninstaller can take away.
            VStack(alignment: .leading, spacing: 3) {
                Text(t(.uninstallStayed))
                    .font(Theme.font(.caption, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
                ForEach(report.stayed, id: \.rawValue) { item in
                    Text("• " + t(Self.remainderKey(item)))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private static func remainderKey(_ item: AppUninstall.Remainder) -> L10nKey {
        switch item {
        case .spotlight: return .uninstallLeftSpotlight
        case .systemLogs: return .uninstallLeftLogs
        case .keychain: return .uninstallLeftKeychain
        case .systemExtension: return .uninstallLeftExtension
        }
    }
}

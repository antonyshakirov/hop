import AppKit
import HopCore
import SwiftUI

/// `--prompter-shots <dir>`: the prompter's island, pill and scripts window
/// drawn off screen into PNGs. The live panel is hidden from screen capture by
/// design, so this is the only way to look at it without a person at the Mac.
@MainActor
enum PrompterShots {
    static func run(into path: String) {
        let out = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-shots-\(UUID().uuidString)")
        let suite = "prompter-shots-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let controller = PrompterController(library: PrompterLibrary(directory: folder), defaults: defaults,
                                            isModuleOn: { true }, holdKeys: { _ in })
        let lang = L10n.current
        controller.expand()

        let panel = PrompterPanelView(controller: controller)
        let pill = PrompterPillView(controller: controller)
        let settings = NSHostingView(rootView: PrompterSettingsSection(prompter: controller, lang: lang)
            .padding(16).frame(width: 460).background(Theme.background))
        for style in PrompterStyle.allCases {
            controller.updateAppearance { $0.style = style }
            let name = style.rawValue
            panel.apply(active: false, screen: nil)
            // both shots at the same offset: hovering must not move the text
            panel.scroll(byPoints: -150)
            for hover in [false, true] {
                panel.setHover(hover)
                if hover { panel.previewTip(button: 3) }
                screen(panel, style: style, to: out.appendingPathComponent(hover ? "\(name)-hover.png" : "\(name).png"))
            }
            panel.setHover(false)
            pill.refresh()
            screen(pill, style: style, collapsed: true, to: out.appendingPathComponent("\(name)-collapsed.png"))
            panel.scroll(byPoints: 150)
        }
        controller.updateAppearance { $0.letterWidth = 125; $0.font = .sfPro }
        panel.apply(active: false, screen: nil)
        controller.updateAppearance { $0.style = .island }
        panel.apply(active: false, screen: nil)
        screen(panel, style: .island, to: out.appendingPathComponent("island-wide-letters.png"))
        controller.updateAppearance { $0.font = .newYork; $0.letterWidth = 100 }
        render(settings, size: NSSize(width: 460, height: 380), to: out.appendingPathComponent("settings.png"))
        controller.updateAppearance { $0.style = .glass }
        Theme.forcedDark = true
        let menu = NSHostingView(rootView: PrompterLookMenu(prompter: controller, lang: lang) {})
        menu.appearance = NSAppearance(named: .darkAqua)
        render(menu, size: menu.fittingSize, to: out.appendingPathComponent("look-menu.png"))
        Theme.forcedDark = false

        let scripts = NSHostingView(rootView: PrompterScriptsView(model: PrompterScriptsModel(prompter: controller),
                                                                  prompter: controller, lang: lang)
            .frame(width: 720, height: 480))
        render(scripts, size: NSSize(width: 720, height: 480), to: out.appendingPathComponent("scripts.png"))
        finish(removing: folder, suite: suite)
    }

    /// `--prompter-live-shots <dir>`: each glass look on the real screen for a moment, captured with the blur the
    /// window server draws, which the offscreen shots cannot show.
    static func live(into path: String) {
        let out = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-live-\(UUID().uuidString)")
        let suite = "prompter-live-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let controller = PrompterController(library: PrompterLibrary(directory: folder), defaults: defaults,
                                            isModuleOn: { true }, holdKeys: { _ in })
        controller.expand()
        guard let screen = NSScreen.screens.first else { exit(1) }
        var looks: [(String, (inout PrompterAppearance) -> Void)] = [("island", { $0.style = .island })]
        looks.append(("island-light", { $0.style = .island; $0.tone = .light }))
        for tone in PrompterTone.allCases {
            looks.append(("glass-\(tone.rawValue)", { $0 = PrompterAppearance(); $0.style = .glass; $0.tone = tone }))
        }
        for (dim, blur) in [(0, 0), (5, 0), (0, 30), (5, 30), (30, 100), (100, 30)] {
            looks.append(("glass-dim\(dim)-blur\(blur)", { $0.style = .glass; $0.tone = .dark; $0.dim = dim; $0.blur = blur }))
        }
        looks += [("island-readingLine", { $0 = PrompterAppearance(); $0.readingLine = true; $0.marks = 100 }),
                  ("glass-readingLine", { $0 = PrompterAppearance(); $0.style = .glass; $0.readingLine = true; $0.marks = 100 })]
        let escape = PrompterEscapeWindow(controller: controller)
        escape.sharingType = .readOnly
        for (name, change) in looks {
            controller.updateAppearance(change)
            let panel = PrompterPanelView(controller: controller)
            let size = PrompterGeometry.expandedSize(controller.appearance)
            let frame = NSRect(x: screen.frame.midX - size.width / 2, y: screen.frame.midY - size.height / 2,
                               width: size.width, height: size.height)
            let window = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            window.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = PrompterPanelView.castsShadow(controller.appearance)
            window.ignoresMouseEvents = true
            window.contentView = panel
            panel.apply(active: true, screen: screen)
            window.orderFrontRegardless()
            window.invalidateShadow()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 1.0))
            let shot = frame.insetBy(dx: -30, dy: -30)
            let capture = Process()
            capture.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            capture.arguments = ["-x", "-R\(Int(shot.minX)),\(Int(screen.frame.maxY - shot.maxY)),\(Int(shot.width)),\(Int(shot.height))",
                                 out.appendingPathComponent("\(name).png").path]
            try? capture.run()
            capture.waitUntilExit()
            if name == "island" || name == "glass-dark" {
                escape.setFrame(PrompterEscapeWindow.frame(card: PrompterResize.card(inWindow: frame, look: controller.appearance),
                                                           area: screen.visibleFrame), display: true)
                escape.orderFrontRegardless()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
                let wide = frame.union(escape.frame).insetBy(dx: -30, dy: -30)
                let escaped = Process()
                escaped.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
                escaped.arguments = ["-x", "-R\(Int(wide.minX)),\(Int(screen.frame.maxY - wide.maxY)),\(Int(wide.width)),\(Int(wide.height))",
                                     out.appendingPathComponent("\(name)-clickThrough.png").path]
                try? escaped.run()
                escaped.waitUntilExit()
                escape.orderOut(nil)
                let menu = PrompterLookMenuWindow(content: PrompterLookMenu(prompter: controller, lang: L10n.current) {})
                menu.sharingType = .readOnly
                let button = NSRect(x: frame.midX - 14, y: frame.minY + 10, width: 28, height: 28)
                menu.show(below: button, on: screen)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.8))
                let menuShot = frame.union(menu.frame).insetBy(dx: -30, dy: -30)
                let shot = Process()
                shot.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
                shot.arguments = ["-x", "-R\(Int(menuShot.minX)),\(Int(screen.frame.maxY - menuShot.maxY)),\(Int(menuShot.width)),\(Int(menuShot.height))",
                                  out.appendingPathComponent("\(name)-menu.png").path]
                try? shot.run()
                shot.waitUntilExit()
                menu.dismiss()
            }
            window.orderOut(nil)
            panel.apply(active: false, screen: nil)
        }
        finish(removing: folder, suite: suite)
    }

    /// `exit` skips `defer`, so the scratch library and defaults are removed by hand.
    private static func finish(removing folder: URL, suite: String) -> Never {
        try? FileManager.default.removeItem(at: folder)
        UserDefaults.standard.removePersistentDomain(forName: suite)
        exit(0)
    }

    /// A panel in front of a mock screen: menu bar, notch, a dark desktop and a light window below,
    /// where a light glass has the least to hold on to.
    private static func screen(_ view: NSView, style: PrompterStyle, collapsed: Bool = false, to url: URL) {
        let look = PrompterAppearance()
        let size = NSSize(width: 800, height: 380)
        let backdrop = ShotBackdrop(frame: NSRect(origin: .zero, size: size))
        let notchHeight: CGFloat = 37
        let frame: NSRect
        if collapsed {
            let pill = (view as? PrompterPillView)?.fittingWidth ?? 0
            switch style {
            case .island:
                frame = NSRect(x: (size.width - 324) / 2, y: size.height - notchHeight, width: 324, height: notchHeight)
            case .glass:
                frame = NSRect(x: (size.width - pill) / 2, y: size.height - 45 - 30, width: pill, height: 30)
            }
        } else {
            let panel = PrompterGeometry.expandedSize({ var l = look; l.style = style; return l }())
            let top = size.height - (style.sitsUnderMenuBar ? 45 : 0)
            frame = NSRect(x: (size.width - panel.width) / 2, y: top - panel.height, width: panel.width, height: panel.height)
        }
        view.frame = frame
        backdrop.addSubview(view)
        render(backdrop, size: size, to: url)
        view.removeFromSuperview()
    }

    private static func render(_ view: NSView, size: NSSize, to url: URL) {
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -10_000, y: -10_000), size: size),
                              styleMask: .borderless, backing: .buffered, defer: false)
        window.backgroundColor = NSColor(white: 0.5, alpha: 1)
        window.isReleasedWhenClosed = false
        view.frame = NSRect(origin: .zero, size: size)
        window.contentView = view
        view.frame = NSRect(origin: .zero, size: size)
        window.orderFront(nil)
        view.layoutSubtreeIfNeeded()
        view.displayIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
        let scale: CGFloat = 2
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * scale),
                                         pixelsHigh: Int(size.height * scale), bitsPerSample: 8,
                                         samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                         colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let context = NSGraphicsContext(bitmapImageRep: rep) else { return }
        let cg = context.cgContext
        cg.scaleBy(x: scale, y: scale)
        cg.setFillColor(NSColor(white: 0.5, alpha: 1).cgColor)
        cg.fill(CGRect(origin: .zero, size: size))
        if view is ShotBackdrop, let layer = view.layer {
            layer.render(in: cg)
        } else {
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = context
            view.displayIgnoringOpacity(view.bounds, in: context)
            NSGraphicsContext.restoreGraphicsState()
        }
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
        window.orderOut(nil)
    }

}

/// The desktop behind a shot: menu bar and notch on a dark wallpaper, a light window below.
private final class ShotBackdrop: NSView {
    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        let wallpaper = CAGradientLayer()
        wallpaper.frame = bounds
        wallpaper.colors = [NSColor(red: 0.17, green: 0.21, blue: 0.26, alpha: 1).cgColor,
                            NSColor(red: 0.11, green: 0.13, blue: 0.16, alpha: 1).cgColor]
        wallpaper.startPoint = CGPoint(x: 0, y: 1)
        wallpaper.endPoint = CGPoint(x: 1, y: 0)
        layer?.addSublayer(wallpaper)
        let window = CALayer()
        window.frame = CGRect(x: 60, y: 0, width: bounds.width - 120, height: bounds.height - 150)
        window.backgroundColor = NSColor(white: 0.96, alpha: 1).cgColor
        window.cornerRadius = 12
        layer?.addSublayer(window)
        let bar = CALayer()
        bar.frame = CGRect(x: 0, y: bounds.height - 37, width: bounds.width, height: 37)
        bar.backgroundColor = NSColor(white: 0.12, alpha: 0.85).cgColor
        layer?.addSublayer(bar)
        let notch = CALayer()
        notch.frame = CGRect(x: (bounds.width - 196) / 2, y: bounds.height - 37, width: 196, height: 37)
        notch.backgroundColor = NSColor.black.cgColor
        notch.cornerRadius = 14
        notch.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer?.addSublayer(notch)
    }

    required init?(coder: NSCoder) { fatalError() }
}

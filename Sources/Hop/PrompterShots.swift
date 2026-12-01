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
        defer { try? FileManager.default.removeItem(at: folder) }
        let defaults = UserDefaults(suiteName: "prompter-shots-\(UUID().uuidString)")!
        let controller = PrompterController(library: PrompterLibrary(directory: folder), defaults: defaults,
                                            isModuleOn: { true }, holdKeys: { _ in })
        let lang = L10n.current
        controller.expand()

        let island = PrompterIslandView(controller: controller)
        let size = PrompterGeometry.panelSize
        island.apply(active: false, screen: NSScreen.main)
        render(island, size: size, to: out.appendingPathComponent("island.png"))
        island.setHover(true)
        render(island, size: size, to: out.appendingPathComponent("island-hover.png"))

        let pill = PrompterPillView(controller: controller)
        pill.refresh()
        render(pill, size: NSSize(width: PrompterGeometry.capsuleSize.width + PrompterGeometry.pillSideExtra * 2, height: 37), to: out.appendingPathComponent("pill.png"))

        let scripts = NSHostingView(rootView: PrompterScriptsView(model: PrompterScriptsModel(prompter: controller),
                                                                  prompter: controller, lang: lang)
            .frame(width: 720, height: 480))
        render(scripts, size: NSSize(width: 720, height: 480), to: out.appendingPathComponent("scripts.png"))
        exit(0)
    }

    private static func render(_ view: NSView, size: NSSize, to url: URL) {
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -10_000, y: -10_000), size: size),
                              styleMask: .borderless, backing: .buffered, defer: false)
        window.backgroundColor = NSColor(white: 0.5, alpha: 1)
        window.isReleasedWhenClosed = false
        view.frame = NSRect(origin: .zero, size: size)
        window.contentView = view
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
        if view is PrompterIslandView || view is PrompterPillView, let layer = view.layer {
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

import Foundation
import HopCore
import HopToolKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

/// The image converter as a unified tool: the same CoreGraphics pipeline the
/// app's FileConverter uses, wrapped in the ToolProvider contract so it runs
/// in the sidecar. A crash here cannot take the app down.
public final class ToolImageConverter: ToolProvider, @unchecked Sendable {
    public let manifest: ToolManifest

    public init() {
        self.manifest = ToolManifest(
            id: "hop.tool.image-converter",
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.imageConvert, .fileRead, .fileWrite],
            entry: "image-converter",
            kind: .swift
        )
    }

    public func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "Image Converter", style: "title"),
            ToolNode(type: .text, text: "Converts images between formats with scaling and quality options.", style: "body"),
            ToolNode(type: .divider),
            ToolNode(type: .button, title: "Open Converter", action: "hop.converter.open")
        ])
    }

    public func settingsDescription() -> ToolSettingsDescription? {
        ToolSettingsDescription(nodes: [
            ToolNode(type: .text, text: "Default Format", style: "title"),
            ToolNode(type: .text, text: "png, jpeg, heic, tiff, webp", style: "caption"),
            ToolNode(type: .text, text: "Default Scale", style: "title"),
            ToolNode(type: .text, text: "1.0 (no scaling)", style: "caption"),
            ToolNode(type: .text, text: "Default Quality", style: "title"),
            ToolNode(type: .text, text: "0.85 (0.1-1.0)", style: "caption")
        ])
    }

    public func activate() async throws { }
    public func deactivate() async throws { }

    public func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        guard verb.name == "convert.image" else {
            throw ToolError.unknownVerb(verb.name)
        }

        guard let pathValues = args["paths"]?.array else {
            throw ToolError.invalidInput("paths array required")
        }
        let paths = pathValues.compactMap { $0.string }
        guard !paths.isEmpty else {
            throw ToolError.invalidInput("at least one path required")
        }
        guard paths.count <= 20 else {
            throw ToolError.invalidInput("maximum 20 paths")
        }

        let format = args["format"]?.string ?? "png"
        guard ["png", "jpeg", "heic", "tiff", "webp"].contains(format) else {
            throw ToolError.invalidInput("invalid format: \(format)")
        }

        let scale = args["scale"]?.number ?? 1.0
        guard (0.05...1.0).contains(scale) else {
            throw ToolError.invalidInput("scale out of range")
        }

        let quality = args["quality"]?.number ?? 0.85
        guard (0.1...1.0).contains(quality) else {
            throw ToolError.invalidInput("quality out of range")
        }

        let outDir = args["out"]?.string.map { ($0 as NSString).expandingTildeInPath }

        var converted: [String] = []

        for path in paths {
            let url = URL(fileURLWithPath: path)
            let dest = outDir.map { URL(fileURLWithPath: $0, isDirectory: true) } ?? url.deletingLastPathComponent()
            let output = try convertImage(source: url, destination: dest, format: format, scale: scale, quality: quality)
            converted.append(output.path)
        }

        return AgentResult(
            status: .applied,
            entityIDs: converted
        )
    }

    public func permissionsNeeded() -> Set<ModulePermission> {
        []
    }

    // MARK: - Conversion (same pipeline as FileConverter.convertImage / ImagePassthrough)

    private func convertImage(source: URL, destination: URL, format: String, scale: Double, quality: Double) throws -> URL {
        guard let cgSource = CGImageSourceCreateWithURL(source as CFURL, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(cgSource, 0, nil) as? [CFString: Any] else {
            throw ToolError.invalidInput("cannot read: \(source.lastPathComponent)")
        }

        let width = (props[kCGImagePropertyPixelWidth] as? Double) ?? 0
        let height = (props[kCGImagePropertyPixelHeight] as? Double) ?? 0
        let maxSide = max(width, height) * scale

        let thumbOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: max(16, maxSide)
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(cgSource, 0, thumbOptions as CFDictionary) else {
            throw ToolError.invalidInput("cannot create thumbnail")
        }

        let (type, ext) = utType(for: format)
        let name = source.deletingPathExtension().lastPathComponent
        let outURL = uniqueURL(destination, name: name, ext: ext)

        if ImagePassthrough.isNoOp(source: source, format: format, scale: scale, quality: quality) {
            try FileManager.default.copyItem(at: source, to: outURL)
            return outURL
        }

        guard let dest = CGImageDestinationCreateWithURL(
            outURL as CFURL, type.identifier as CFString, 1, nil
        ) else {
            throw ToolError.invalidInput("cannot create destination")
        }

        CGImageDestinationAddImage(dest, image, [
            kCGImageDestinationLossyCompressionQuality: quality,
            kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFSoftware: "Hop"]
        ] as CFDictionary)

        guard CGImageDestinationFinalize(dest) else {
            throw ToolError.invalidInput("failed to write image")
        }

        return outURL
    }

    private func utType(for format: String) -> (UTType, String) {
        switch format.lowercased() {
        case "png": return (.png, "png")
        case "jpeg", "jpg": return (.jpeg, "jpg")
        case "heic": return (.heic, "heic")
        case "tiff": return (.tiff, "tiff")
        case "webp": return (.webP, "webp")
        default: return (.png, "png")
        }
    }

    private func uniqueURL(_ dir: URL, name: String, ext: String, suffix: String = "-min") -> URL {
        var candidate = dir.appendingPathComponent("\(name)\(suffix).\(ext)")
        var index = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = dir.appendingPathComponent("\(name)\(suffix)-\(index).\(ext)")
            index += 1
        }
        return candidate
    }
}
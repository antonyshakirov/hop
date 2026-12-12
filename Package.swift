// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Hop",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "HopAudioDSP", publicHeadersPath: "include"),
        .target(name: "HopAudioEngine", dependencies: ["HopCore", "HopAudioDSP"]),
        .executableTarget(name: "HopAudioWorker", dependencies: ["HopCore", "HopAudioDSP", "HopAudioEngine"]),
        // HopCore keeps the full optimizer: the timer maths, the parsing rules and
        // everything else with tests behind it lives here, and it costs seconds.
        .target(name: "HopCore"),
        .target(name: "HopHardwareKit"),
        .target(name: "HopPluginAPI"),
        .target(name: "HopPluginProcess", publicHeadersPath: "include"),
        .testTarget(name: "HopPluginAPITests", dependencies: ["HopPluginAPI"], resources: [.copy("Fixtures")]),
        .executableTarget(name: "HopPluginRuntime", dependencies: ["HopPluginAPI"]),
        .testTarget(name: "HopPluginRuntimeTests", dependencies: ["HopPluginRuntime", "HopPluginAPI"], resources: [.copy("Fixtures")]),
        .executableTarget(name: "HopHardwareHelper", dependencies: ["HopHardwareKit"]),
        // The app layer builds with -Osize, and that is a 27× difference measured
        // on this tree (2026-07-26): a release build of the UI module took 16m46s
        // with -O and 37s with -Osize, for a binary of exactly the same size
        // (11.6 MB). At -O the optimizer hits a pathological case on this module —
        // 29k lines of SwiftUI closures plus the 18-language string tables — and
        // spends a quarter of an hour inlining what a menu-bar app never notices:
        // the actual work happens inside AppKit and SwiftUI, and Hop's own hot
        // paths are in HopCore, still at -O. -Osize is a shipping Apple
        // optimization level ("Optimize for size" in Xcode), not a debug setting.
        .executableTarget(
            name: "Hop",
            dependencies: ["HopCore", "HopAudioDSP", "HopAudioEngine", "HopHardwareKit", "HopPluginAPI", "HopPluginProcess"],
            // The locale JSONs are copied into the bundle by build-app.sh and read
            // from the source folder in dev builds, so SwiftPM has nothing to do.
            exclude: ["locales"],
            swiftSettings: [.unsafeFlags(["-Osize"], .when(configuration: .release))]
        ),
        // SPEC: docs/spec.md — "Network access". The content filter, shipped
        // inside the app as a system extension; build-app.sh wraps it.
        .executableTarget(
            name: "HopNetFilter",
            dependencies: ["HopCore"],
            swiftSettings: [.unsafeFlags(["-Osize"], .when(configuration: .release))]
        ),
        // hopctl: the CLI client of the agent protocol — timer, todos, tracker
        // and the generic verb surface, with validation that is the app's own
        // parse. Only HopCore, so it builds in seconds and carries no UI.
        .executableTarget(name: "hopctl", dependencies: ["HopCore"]),
        .testTarget(name: "HopCoreTests", dependencies: ["HopCore"], resources: [.copy("Fixtures")]),
        .testTarget(name: "HopUITests", dependencies: ["Hop", "HopAudioDSP", "HopPluginRuntime"], resources: [.copy("PluginFixtures")]),
        .testTarget(name: "HopHardwareTests", dependencies: ["HopHardwareKit"]),
    ]
)

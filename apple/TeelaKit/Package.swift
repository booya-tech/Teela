// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "TeelaKit",
    // watchOS and macOS are declared now, before either app exists. Compiling
    // against them is what stops the token layer growing iOS-only APIs.
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
        .watchOS(.v11),
        .visionOS(.v2)
    ],
    products: [
        .library(name: "TeelaCore", targets: ["TeelaCore"]),
        .library(name: "TeelaDesignSystem", targets: ["TeelaDesignSystem"]),
        .library(name: "TeelaFeatures", targets: ["TeelaFeatures"])
    ],
    targets: [
        .target(
            name: "TeelaCore",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        // No dependency on TeelaCore, deliberately. The design system knows
        // "priority high" as a colour, not as a domain type.
        .target(
            name: "TeelaDesignSystem",
            resources: [.process("Resources")],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        // The first thing to import both. The design system stays domain-agnostic, so
        // composition has to happen a layer up.
        .target(
            name: "TeelaFeatures",
            dependencies: ["TeelaCore", "TeelaDesignSystem"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "TeelaCoreTests",
            dependencies: ["TeelaCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)

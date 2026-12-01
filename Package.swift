// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "random",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Random", targets: ["Random"]),

        .library(name: "Random Foundation Integration", targets: ["Random Foundation Integration"]),
        .library(name: "Random Test Support", targets: ["Random Test Support"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Random",
            dependencies: [],
            path: "Sources/Random"
        ),

        .target(
            name: "Random Foundation Integration",
            dependencies: [
                .target(name: "Random")
            ],
            path: "Sources/Random Foundation Integration"
        ),
        .target(
            name: "Random Test Support",
            dependencies: [
                .target(name: "Random")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Random Tests",
            dependencies: [
                .target(name: "Random"),
                .target(name: "Random Test Support"),
                .target(name: "Random Foundation Integration"),
            ],
            path: "Tests/Random Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}

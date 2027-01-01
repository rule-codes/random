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
        .library(name: "Random Dependency", targets: ["Random Dependency"]),
        .library(name: "Random Sample", targets: ["Random Sample"]),
        .library(name: "Random Test Support", targets: ["Random Test Support"]),
    ],
    traits: [
        .trait(name: "Dependency", description: "Random Dependency: the key `random` of the dependency values, a shared and locked `Random.Generator`"),
        .trait(name: "Sample", description: "Random Sample: samples drawn without replacement from a collection or a sequence"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/dependency", branch: "main"),
        .package(url: "https://github.com/rule-codes/exponential", branch: "main"),
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Random",
            dependencies: [
                .target(name: "Random Shims", condition: .when(platforms: [.linux, .android]))
            ],
            path: "Sources/Random"
        ),
        .target(
            name: "Random Dependency",
            dependencies: [
                .target(name: "Random"),
                .product(name: "Dependency", package: "dependency", condition: .when(traits: ["Dependency"])),
                .product(name: "Lock", package: "lock", condition: .when(traits: ["Dependency"])),
            ],
            path: "Sources/Random Dependency"
        ),
        .target(
            name: "Random Shims",
            path: "Sources/Random Shims",
            publicHeadersPath: "include"
        ),
        .target(
            name: "Random Sample",
            dependencies: [
                .target(name: "Random"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Sample"])),
                .product(name: "Exponential", package: "exponential", condition: .when(traits: ["Sample"])),
            ],
            path: "Sources/Random Sample"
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
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Tests/Random Tests"
        ),
        .testTarget(
            name: "Random Dependency Tests",
            dependencies: [
                .target(name: "Random Dependency"),
                .target(name: "Random Test Support"),
                .product(name: "Dependency Test Support", package: "dependency", condition: .when(traits: ["Dependency"])),
            ],
            path: "Tests/Random Dependency Tests"
        ),
        .testTarget(
            name: "Random Sample Tests",
            dependencies: [
                .target(name: "Random Sample"),
                .target(name: "Random Test Support"),
            ],
            path: "Tests/Random Sample Tests"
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

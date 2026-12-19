// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "machine",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [.library(name: "Machine", targets: ["Machine"])],
    traits: [.trait(name: "Analyze", description: "Graph analysis of machine programs")],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/graph",
            branch: "main",
            traits: [.trait(name: "Algorithms", condition: .when(traits: ["Analyze"]))]
        ),
    ],
    targets: [
        .target(
            name: "Machine",
            dependencies: [
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Graph", package: "graph"),
            ]
        ),
        .testTarget(
            name: "Machine Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Graph", package: "graph"), .target(name: "Machine"),
            ]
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

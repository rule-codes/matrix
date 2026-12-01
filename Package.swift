// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "matrix",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Matrix", targets: ["Matrix"]),

        .library(name: "Matrix Foundation Integration", targets: ["Matrix Foundation Integration"]),
        .library(name: "Matrix Test Support", targets: ["Matrix Test Support"]),
    ],
    traits: [
        .trait(name: "Projection", description: "Projection integration"),
        .trait(name: "Quaternion", description: "Quaternion integration"),
        .trait(name: "Rotation", description: "Rotation integration", enabledTraits: ["Trigonometry"]),
        .trait(name: "Scale", description: "Scale integration"),
        .trait(name: "Shear", description: "Shear integration"),
        .trait(name: "Trigonometry", description: "Circular trigonometry for rotation matrices"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/projection", branch: "main"),
        .package(url: "https://github.com/rule-codes/quaternion", branch: "main"),
        .package(url: "https://github.com/rule-codes/rotation", branch: "main"),
        .package(url: "https://github.com/rule-codes/trigonometry", branch: "main"),
        .package(url: "https://github.com/rule-codes/scale", branch: "main"),
        .package(url: "https://github.com/rule-codes/shear", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
    ],
    targets: [
        .target(
            name: "Matrix",
            dependencies: [
                .product(name: "Projection", package: "projection"),
                .product(name: "Quaternion", package: "quaternion"),
                .product(name: "Rotation", package: "rotation"),
                .product(name: "Trigonometry", package: "trigonometry"),
                .product(name: "Scale", package: "scale"),
                .product(name: "Shear", package: "shear"),

                .product(
                    name: "Vector",
                    package: "vector"
                ),
            ],
            path: "Sources/Matrix"
        ),
        .target(
            name: "Matrix Foundation Integration",
            dependencies: [
                .target(
                    name: "Matrix"
                )
            ],
            path: "Sources/Matrix Foundation Integration"
        ),
        .target(
            name: "Matrix Test Support",
            dependencies: [
                .target(
                    name: "Matrix"
                )
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Matrix Tests",
            dependencies: [
                .target(
                    name: "Matrix"
                ),
                .target(
                    name: "Matrix Test Support"
                ),
                .product(name: "Projection", package: "projection"),
                .product(name: "Quaternion", package: "quaternion"),
                .product(name: "Rotation", package: "rotation"),
                .product(name: "Trigonometry", package: "trigonometry"),
                .product(name: "Scale", package: "scale"),
                .product(name: "Shear", package: "shear"),
            ],
            path: "Tests/Matrix Tests"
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

// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "matrix",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Matrix", targets: ["Matrix"])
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
        .package(url: "https://github.com/rule-codes/angle", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main"),
        .package(url: "https://github.com/rule-codes/projection", branch: "main"),
        .package(url: "https://github.com/rule-codes/quaternion", branch: "main"),
        .package(url: "https://github.com/rule-codes/rotation", branch: "main"),
        .package(url: "https://github.com/rule-codes/trigonometry", branch: "main"),
        .package(url: "https://github.com/rule-codes/scale", branch: "main"),
        .package(url: "https://github.com/rule-codes/shear", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Matrix",
            dependencies: [
                .product(name: "Finite", package: "finite"),
                .product(name: "Projection", package: "projection", condition: .when(traits: ["Projection"])),
                .product(name: "Quaternion", package: "quaternion", condition: .when(traits: ["Quaternion"])),
                .product(name: "Rotation", package: "rotation", condition: .when(traits: ["Rotation"])),
                .product(name: "Angle", package: "angle"),
                .product(name: "Trigonometry", package: "trigonometry"),
                .product(name: "Scale", package: "scale", condition: .when(traits: ["Scale"])),
                .product(name: "Shear", package: "shear", condition: .when(traits: ["Shear"])),

                .product(
                    name: "Vector",
                    package: "vector"
                ),
            ],
            path: "Sources/Matrix"
        ),
        .testTarget(
            name: "Matrix Tests",
            dependencies: [
                .target(
                    name: "Matrix"
                ),
                .product(name: "Quaternion", package: "quaternion", condition: .when(traits: ["Quaternion"])),
                .product(name: "Rotation", package: "rotation", condition: .when(traits: ["Rotation"])),
                .product(name: "Angle", package: "angle", condition: .when(traits: ["Rotation"])),
                .product(name: "Trigonometry", package: "trigonometry", condition: .when(traits: ["Rotation"])),
                .product(name: "Scale", package: "scale", condition: .when(traits: ["Scale"])),
                .product(name: "Shear", package: "shear", condition: .when(traits: ["Shear"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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

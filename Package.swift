// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WurdaDesign",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .watchOS(.v10),
    ],
    products: [
        .library(name: "WurdaDesign", targets: ["WurdaDesign"]),
        .library(name: "WurdaDesignUI", targets: ["WurdaDesignUI"]),
        .library(name: "WurdaMapUI", targets: ["WurdaMapUI"]),
        .executable(name: "WurdaDesignGallery", targets: ["WurdaDesignGallery"]),
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(
            name: "WurdaDesign",
            path: "Sources/WurdaDesign",
            resources: [
                .process("Resources"),
            ]
        ),
        .target(
            name: "WurdaDesignUI",
            dependencies: ["WurdaDesign"],
            path: "Sources/WurdaDesignUI"
        ),
        .target(
            name: "WurdaMapUI",
            dependencies: ["WurdaDesign"],
            path: "Sources/WurdaMapUI"
        ),
        .executableTarget(
            name: "WurdaDesignGallery",
            dependencies: ["WurdaDesign", "WurdaDesignUI"],
            path: "Sources/WurdaDesignGallery"
        ),
        .testTarget(
            name: "WurdaDesignTests",
            dependencies: ["WurdaDesign"],
            path: "Tests/WurdaDesignTests"
        ),
        .testTarget(
            name: "WurdaDesignUITests",
            dependencies: [
                "WurdaDesign",
                "WurdaDesignUI",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests/WurdaDesignUITests",
            exclude: ["__Snapshots__"]
        ),
        .testTarget(
            name: "WurdaMapUITests",
            dependencies: [
                "WurdaDesign",
                "WurdaMapUI",
            ],
            path: "Tests/WurdaMapUITests",
            exclude: [
                "Fixtures/generate-golden.mjs",
            ],
            resources: [
                .process("Fixtures/web-parity-golden.json"),
            ]
        ),
    ]
)

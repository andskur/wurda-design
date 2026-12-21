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
        .library(
            name: "WurdaDesign",
            targets: ["WurdaDesign"]
        ),
    ],
    targets: [
        .target(
            name: "WurdaDesign",
            path: "Sources/WurdaDesign",
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "WurdaDesignTests",
            dependencies: ["WurdaDesign"],
            path: "Tests/WurdaDesignTests"
        ),
    ]
)

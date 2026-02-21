// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "ImgBBKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .tvOS(.v16),
        .watchOS(.v9),
        .visionOS(.v1),
    ],
    products: [
        .library(
            name: "ImgBBKit",
            targets: ["ImgBBKit"]
        ),
    ],
    targets: [
        .target(name: "ImgBBKit"),
        .testTarget(
            name: "ImgBBKitTests",
            dependencies: ["ImgBBKit"],
            resources: [
                .copy("Fixtures"),
            ]
        ),
    ]
)

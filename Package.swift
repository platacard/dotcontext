// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "DotContext",
    platforms: [.macOS(.v14)],
    products: [
        .library(
            name: "DotContext",
            targets: ["DotContext"]
        ),
    ],
    targets: [
        .target(name: "DotContext"),
        .testTarget(
            name: "DotContextTests",
            dependencies: ["DotContext"]
        ),
    ]
)

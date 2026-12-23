// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SDIconsKit",
    platforms: [
        .iOS("17.4"),
    ],
    products: [
        .library(
            name: "SDIconsKit",
            targets: ["SDIconsKit"]
        ),
    ],
    targets: [
        .target(
            name: "SDIconsKit",
            dependencies: [
            ],
            resources: [
                .process("Media.xcassets"),
            ]
        ),
        .testTarget(
            name: "SDIconsKitTests",
            dependencies: ["SDIconsKit"]
        ),
    ]
)

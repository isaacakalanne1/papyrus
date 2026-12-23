// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "PapyrusStyleKit",
    platforms: [
        .iOS("17.4"),
        .macOS("14.0"),
    ],
    products: [
        .library(
            name: "PapyrusStyleKit",
            targets: ["PapyrusStyleKit"]
        ),
    ],
    targets: [
        .target(
            name: "PapyrusStyleKit"),
        .testTarget(
            name: "PapyrusStyleKitTests",
            dependencies: ["PapyrusStyleKit"]
        ),
    ]
)

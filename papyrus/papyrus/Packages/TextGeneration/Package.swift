// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "TextGeneration",
    platforms: [
        .iOS("17.4"),
        .macOS("14.0"),
    ],
    products: [
        .library(
            name: "TextGeneration",
            targets: ["TextGeneration"]
        ),
        .library(
            name: "TextGenerationMocks",
            targets: ["TextGenerationMocks"]
        ),
    ],
    dependencies: [
        .package(name: "Settings", path: "../Settings"),
        .package(name: "SDNetworkCore", path: "../SDNetworkCore"),
    ],
    targets: [
        .target(
            name: "TextGeneration",
            dependencies: [
                "Settings",
                "SDNetworkCore",
            ]
        ),
        .target(
            name: "TextGenerationMocks",
            dependencies: [
                "TextGeneration",
            ],
            path: "Mocks"
        ),
        .testTarget(
            name: "TextGenerationTests",
            dependencies: [
                "TextGeneration",
                "TextGenerationMocks",
                "SDNetworkCore",
            ]
        ),
    ]
)

// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Settings",
    platforms: [
        .iOS("17.4"),
        .macOS("14.0"),
    ],
    products: [
        .library(
            name: "Settings",
            targets: ["Settings"]
        ),
        .library(
            name: "SettingsMocks",
            targets: ["SettingsMocks"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/isaacakalanne1/reduxkit.git", exact: "1.0.4"),
        .package(name: "PapyrusStyleKit", path: "../PapyrusStyleKit"),
    ],
    targets: [
        .target(
            name: "Settings",
            dependencies: [
                "PapyrusStyleKit",
                .product(name: "ReduxKit", package: "reduxkit"),
            ]
        ),
        .target(
            name: "SettingsMocks",
            dependencies: [
                "Settings",
            ],
            path: "Mocks"
        ),
        .testTarget(
            name: "SettingsTests",
            dependencies: ["Settings", "SettingsMocks", "PapyrusStyleKit"]
        ),
    ]
)

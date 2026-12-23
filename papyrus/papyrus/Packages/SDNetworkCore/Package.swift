// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SDNetworkCore",
    platforms: [
        .iOS("17.4"),
        .macOS("10.15"),
    ],
    products: [
        .library(
            name: "SDNetworkCore",
            targets: ["SDNetworkCore"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk", exact: "12.3.0"),
    ],
    targets: [
        .target(
            name: "SDNetworkCore",
            dependencies: [
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
            ]
        ),
        .testTarget(
            name: "SDNetworkCoreTests",
            dependencies: ["SDNetworkCore"]
        ),
    ]
)

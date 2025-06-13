// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Groove",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "Groove",
            targets: ["Groove"]
        ),
    ],
    targets: [
        .target(
            name: "Groove",
            path: "Sources/Groove"
        ),
        .testTarget(
            name: "GrooveTests",
            dependencies: ["Groove"],
            path: "Tests/GrooveTests"
        ),
    ]
)

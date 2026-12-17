// swift-tools-version: 6.4

import PackageDescription

let swiftSettings = [SwiftSetting.enableUpcomingFeature("ApproachableConcurrency")]
let package = Package(
    name: "EasyLog",
    platforms: [
        .iOS(.v15), .macOS(.v12), .tvOS(.v15), .watchOS(.v10), .visionOS(.v1)
    ],
    products: [
        .library(name: "EasyLog", targets: ["EasyLog"]),
        .library(name: "EasyConsoleLog", targets: ["EasyConsoleLog"])
    ],
    targets: [
        .target(name: "EasyLog", swiftSettings: swiftSettings),
        .testTarget(name: "EasyLogTests", dependencies: ["EasyLog"], swiftSettings: swiftSettings),

        .target(name: "EasyConsoleLog", dependencies: ["EasyLog"], swiftSettings: swiftSettings),
        .testTarget(name: "EasyConsoleLogTests", dependencies: ["EasyConsoleLog"], swiftSettings: swiftSettings)
    ]
)

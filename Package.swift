// swift-tools-version: 6.4

import PackageDescription

let swiftSettings = [SwiftSetting.enableUpcomingFeature("ApproachableConcurrency")]
let easyMock = Target.Dependency.product(name: "EasyMock", package: "easy-mock-swift-package")
let package = Package(
    name: "EasyLog",
    platforms: [
        .iOS(.v15), .macOS(.v12), .tvOS(.v15), .watchOS(.v10), .visionOS(.v1)
    ],
    products: [
        .library(name: "EasyLog", targets: ["EasyLog"]),
        .library(name: "EasyConsoleLog", targets: ["EasyConsoleLog"]),
        .library(name: "EasyPostHogLog", targets: ["EasyPostHogLog"])
    ],
    dependencies: [
        .package(url: "https://github.com/PaoloProdossimoLopes/easy-mock-swift-package.git", from: "0.2.0"),
        .package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
    ],
    targets: [
        .target(name: "EasyLog", swiftSettings: swiftSettings),
        .testTarget(name: "EasyLogTests", dependencies: ["EasyLog", easyMock], swiftSettings: swiftSettings),

        .target(name: "EasySharedLog", swiftSettings: swiftSettings),
        .testTarget(name: "EasySharedLogTests", dependencies: ["EasySharedLog", easyMock], swiftSettings: swiftSettings),

        .target(
            name: "EasyConsoleLog",
            dependencies: ["EasyLog", "EasySharedLog"],
            swiftSettings: swiftSettings
        ),
        .testTarget(name: "EasyConsoleLogTests", dependencies: ["EasyConsoleLog", easyMock], swiftSettings: swiftSettings),

        .target(
            name: "EasyPostHogLog",
            dependencies: [
                "EasyLog",
                "EasySharedLog",
                .product(name: "PostHog", package: "posthog-ios")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "EasyPostHogLogTests",
            dependencies: ["EasyPostHogLog", easyMock],
            swiftSettings: swiftSettings
        )
    ]
)

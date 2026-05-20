// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "mapkit_lookaround",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "mapkit-lookaround", targets: ["mapkit_lookaround"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "mapkit_lookaround",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)

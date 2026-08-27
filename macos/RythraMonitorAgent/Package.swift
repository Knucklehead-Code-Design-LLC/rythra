// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "RythraMonitorAgent",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .library(
            name: "RythraMonitorAgent",
            targets: ["RythraMonitorAgent"]
        ),
    ],
    targets: [
        .target(name: "RythraMonitorAgent"),
        .testTarget(
            name: "RythraMonitorAgentTests",
            dependencies: ["RythraMonitorAgent"]
        ),
    ]
)

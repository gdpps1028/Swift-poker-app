// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Poker",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        // An xtool project should contain exactly one library product,
        // representing the main app.
        .library(
            name: "Poker",
            targets: ["Poker"]
        ),
    ],
    targets: [
        .target(
            name: "Poker",
            dependencies: [],
            resources: [
                .copy("assets")
            ]
        ),
    ]
)

// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "StateCheck",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(
            name: "state-check",
            targets: ["StateCheck"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/swiftlang/swift-syntax.git",
            from: "602.0.0"
        )
    ],
    targets: [
        .target(
            name: "StateCheckKit",
            dependencies: [
                .product(
                    name: "SwiftParser",
                    package: "swift-syntax"
                ),
                .product(
                    name: "SwiftSyntax",
                    package: "swift-syntax"
                )
            ]
        ),
        .executableTarget(
            name: "StateCheck",
            dependencies: ["StateCheckKit"]
        ),
        .testTarget(
            name: "StateCheckKitTests",
            dependencies: ["StateCheckKit"]
        )
    ]
)

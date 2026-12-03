// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "ModelCheck",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(
            name: "model-check",
            targets: ["ModelCheck"]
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
            name: "ModelCheckKit",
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
            name: "ModelCheck",
            dependencies: ["ModelCheckKit"]
        ),
        .testTarget(
            name: "ModelCheckKitTests",
            dependencies: ["ModelCheckKit"]
        )
    ]
)

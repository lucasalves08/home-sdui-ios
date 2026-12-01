// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HomeSDUIKit",
    defaultLocalization: "pt",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "HomeSDUIKit", targets: ["HomeSDUIKit"])
    ],
    targets: [
        .target(
            name: "HomeSDUIKit",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "HomeSDUIKitTests",
            dependencies: ["HomeSDUIKit"],
            resources: [.process("Fixtures")]
        )
    ]
)

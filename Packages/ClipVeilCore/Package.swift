// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ClipVeilCore",
    platforms: [
        .macOS(.v26),
        .iOS(.v26),
    ],
    products: [
        .library(name: "ClipVeilCore", targets: ["ClipVeilCore"])
    ],
    targets: [
        .target(name: "ClipVeilCore"),
        .testTarget(name: "ClipVeilCoreTests", dependencies: ["ClipVeilCore"]),
    ]
)

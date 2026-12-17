// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ClipVeilVault",
    platforms: [
        .macOS(.v26)
    ],
    products: [
        .library(name: "ClipVeilVault", targets: ["ClipVeilVault"])
    ],
    targets: [
        .target(name: "ClipVeilVault"),
        .testTarget(name: "ClipVeilVaultTests", dependencies: ["ClipVeilVault"]),
    ]
)

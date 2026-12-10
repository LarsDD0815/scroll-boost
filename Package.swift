// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ScrollBoost",
    platforms: [.macOS(.v13)],
    targets: [
        // Reine Logik ohne Oberfläche, vollständig testbar.
        .target(name: "ScrollBoostCore"),
        .executableTarget(name: "ScrollBoost", dependencies: ["ScrollBoostCore"]),
        .testTarget(name: "ScrollBoostCoreTests", dependencies: ["ScrollBoostCore"]),
    ]
)

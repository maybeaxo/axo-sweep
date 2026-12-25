// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AXOSweep",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "SweepCore"),
        .executableTarget(name: "Sweep", dependencies: ["SweepCore"]),
        .testTarget(name: "SweepCoreTests", dependencies: ["SweepCore"])
    ]
)

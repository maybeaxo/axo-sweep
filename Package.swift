// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AXOSweep",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "SweepCore"),
        .target(name: "SweepUI", dependencies: ["SweepCore"]),
        .executableTarget(name: "Sweep", dependencies: ["SweepUI"]),
        .executableTarget(name: "RenderDemo", dependencies: ["SweepUI"]),
        .testTarget(name: "SweepCoreTests", dependencies: ["SweepCore"])
    ]
)

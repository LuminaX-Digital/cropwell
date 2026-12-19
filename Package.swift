// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "Cropwell",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "CropwellCore"),
        .executableTarget(name: "Cropwell", dependencies: ["CropwellCore"]),
        .testTarget(name: "CropwellCoreTests", dependencies: ["CropwellCore"]),
    ]
)

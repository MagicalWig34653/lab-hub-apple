// swift-tools-version: 6.4
import PackageDescription

// Shared look of all Lab Hub module apps: color tokens (light and dark) and small building blocks.
let package = Package(
    name: "LabHubDesign",
    defaultLocalization: "de",
    platforms: [.macOS(.v27), .iOS(.v27), .watchOS(.v27), .visionOS(.v27), .tvOS(.v27)],
    products: [
        .library(name: "LabHubDesign", targets: ["LabHubDesign"]),
    ],
    targets: [
        .target(name: "LabHubDesign", resources: [.copy("Resources")]),
        .testTarget(name: "LabHubDesignTests", dependencies: ["LabHubDesign"]),
    ]
)

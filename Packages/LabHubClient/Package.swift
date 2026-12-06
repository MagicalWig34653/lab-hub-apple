// swift-tools-version: 6.4
import PackageDescription

// Shared by every Lab Hub module app (docs now, invoice later). No UI, no module-specific code.
// All five Apple platforms are declared so watchOS, visionOS and tvOS can join without re-cutting the package.
let package = Package(
    name: "LabHubClient",
    defaultLocalization: "de",
    platforms: [.macOS(.v27), .iOS(.v27), .watchOS(.v27), .visionOS(.v27), .tvOS(.v27)],
    products: [
        .library(name: "LabHubClient", targets: ["LabHubClient"]),
    ],
    targets: [
        .target(name: "LabHubClient"),
        .testTarget(name: "LabHubClientTests", dependencies: ["LabHubClient"]),
    ]
)

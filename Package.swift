// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "CleanupMac",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "CleanupMac", targets: ["CleanupMac"])
    ],
    targets: [
        .target(
            name: "CleanupMacCore",
            path: "Sources/CleanupMacCore"
        ),
        .executableTarget(
            name: "CleanupMac",
            dependencies: ["CleanupMacCore"],
            path: "Sources/CleanupMac"
        ),
        .testTarget(
            name: "CleanupMacCoreTests",
            dependencies: ["CleanupMacCore"],
            path: "Tests/CleanupMacCoreTests"
        )
    ]
)

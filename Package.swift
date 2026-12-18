// swift-tools-version:5.9
// Only for testing the timer rules with `swift test`. The app is built from project.yml.
import PackageDescription

let package = Package(
    name: "SessionCore",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "SessionCore", path: "App/Core"),
        .testTarget(name: "SessionCoreTests", dependencies: ["SessionCore"], path: "Tests"),
    ]
)

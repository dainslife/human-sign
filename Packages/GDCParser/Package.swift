// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "GDCParser",
    platforms: [.iOS(.v17), .macOS(.v13)],
    targets: [
        .target(name: "GDCParser"),
        .testTarget(name: "GDCParserTests", dependencies: ["GDCParser"]),
    ]
)

// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "cafeine",
    platforms: [.macOS(.v11)],
    targets: [
        .executableTarget(
            name: "cafeine"
        ),
    ]
)

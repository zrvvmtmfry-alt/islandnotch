// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "NotchIsland",
    platforms: [
        .macOS(.v11) // Big Sur
    ],
    targets: [
        .executableTarget(
            name: "NotchIsland",
            path: "Sources/NotchIsland"
        )
    ]
)

// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VoiceNineteen",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "VoiceNineteen",
            targets: ["VoiceNineteen"])
    ],
    targets: [
        .target(
            name: "VoiceNineteen",
            path: "VoiceNineteen")
    ]
)

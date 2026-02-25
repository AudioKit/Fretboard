// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Fretboard",
    platforms: [.macOS(.v12), .iOS(.v15), .visionOS(.v1)],
    products: [.library(name: "Fretboard", targets: ["Fretboard"])],
    dependencies: [.package(url: "https://github.com/AudioKit/Tonic.git", from: "1.0.6")],
    targets: [
        .target(name: "Fretboard", dependencies: ["Tonic"]),
        .testTarget(name: "FretboardTests", dependencies: ["Fretboard"]),
    ]
)

// swift-tools-version: 5.9
// Package.swift - Swift Package Manager configuration
// Note: This is for reference. The Makefile builds the app directly using swiftc.

import PackageDescription

let package = Package(
    name: "PlusEdit",
    platforms: [
        .macOS(.v13) // macOS 13.0+ (Ventura)
    ],
    products: [
        .executable(
            name: "PlusEdit",
            targets: ["PlusEdit"]
        )
    ],
    targets: [
        .executableTarget(
            name: "PlusEdit",
            dependencies: [],
            path: ".",
            sources: ["PlusEditApp.swift", "ContentView.swift"]
        )
    ]
)


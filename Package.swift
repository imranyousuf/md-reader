// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "MermaidMarkdown",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "MermaidMarkdown", targets: ["MermaidMarkdown"])
    ],
    targets: [
        .executableTarget(
            name: "MermaidMarkdown",
            resources: [
                .process("Resources")
            ]
        )
    ]
)

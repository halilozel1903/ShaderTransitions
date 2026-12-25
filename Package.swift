// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ShaderTransitions",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "ShaderTransitions", targets: ["ShaderTransitions"]),
    ],
    targets: [
        .target(name: "ShaderTransitions", resources: [.process("Transitions.metal")]),
        .testTarget(name: "ShaderTransitionsTests", dependencies: ["ShaderTransitions"]),
    ]
)

// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "DiskScope",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "DiskScopeCore", targets: ["Core"]),
        .library(name: "DiskScopeModels", targets: ["Models"]),
        .library(name: "DiskScopeUtilities", targets: ["Utilities"]),
        .library(name: "DiskScopeScanning", targets: ["Scanning"]),
        .library(name: "DiskScopePermissions", targets: ["Permissions"]),
        .library(name: "DiskScopeFileOperations", targets: ["FileOperations"]),
        .library(name: "DiskScopeVisualization", targets: ["Visualization"]),
        .library(name: "DiskScopeViewModels", targets: ["ViewModels"]),
        .library(name: "DiskScopeUI", targets: ["UI"]),
        .executable(name: "DiskScope", targets: ["DiskScopeApp"])
    ],
    targets: [
        .target(name: "Models"),
        .target(name: "Utilities"),
        .target(name: "Core", dependencies: ["Models", "Utilities"]),
        .target(name: "Permissions", dependencies: ["Core", "Utilities"]),
        .target(name: "FileOperations", dependencies: ["Core", "Models", "Permissions", "Utilities"]),
        .target(name: "Visualization", dependencies: ["Models", "Utilities"]),
        .target(name: "Scanning", dependencies: ["Core", "Models", "Utilities"]),
        .target(name: "ViewModels", dependencies: ["Core", "FileOperations", "Models", "Permissions", "Scanning", "Utilities", "Visualization"]),
        .target(name: "UI", dependencies: ["Models", "Utilities", "ViewModels", "Visualization"]),
        .executableTarget(
            name: "DiskScopeApp",
            dependencies: ["Core", "Models", "UI", "Utilities", "ViewModels"],
            exclude: ["Info.plist", "DiskScope.entitlements"],
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Sources/DiskScopeApp/Info.plist"
                ])
            ]
        ),
        .testTarget(name: "CoreTests", dependencies: ["Core", "Models"]),
        .testTarget(name: "ScanningTests", dependencies: ["Scanning", "Core", "Models"]),
        .testTarget(name: "VisualizationTests", dependencies: ["Visualization", "Models"]),
        .testTarget(name: "DiskScopeTests", dependencies: ["DiskScopeApp", "UI", "ViewModels"])
    ]
)
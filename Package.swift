// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OneTapCodesCore",
    targets: [
        .target(
            name: "OneTapCodesCore",
            path: "OneTapCodes",
            exclude: ["ContentView.swift", "OneTapCodesApp.swift", "DemoVoice.swift", "Assets.xcassets"],
            sources: ["DemoModel.swift"]
        ),
        .testTarget(
            name: "OneTapCodesCoreTests",
            dependencies: ["OneTapCodesCore"]
        )
    ]
)

// swift-tools-version: 6.0

import PackageDescription

#if canImport(AppleProductTypes)
import AppleProductTypes

let package = Package(
    name: "ChronaSense2",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .iOSApplication(
            name: "ChronaSense2",
            targets: ["AppModule"],
            bundleIdentifier: "neaz1975-yahoo.com.ChronaSense2",
            teamIdentifier: "FPGZ8GW4J6",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .box),
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "diabeties"
        )
    ],
    swiftLanguageVersions: [.v6]
)
#else
let package = Package(
    name: "ChronaSense2",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .executable(
            name: "ChronaSense2",
            targets: ["AppModule"]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "diabeties"
        )
    ],
    swiftLanguageVersions: [.v6]
)
#endif

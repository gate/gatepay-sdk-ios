// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "GateOpenPaySDK",
    platforms: [.iOS(.v13)],
    products: [
        .library(
            name: "GateOpenPaySDK",
            targets: ["GateOpenPaySDK"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "GateOpenPaySDK",
            url: "https://github.com/gate/gatepay-sdk-ios/releases/download/3.0.1/GateOpenPaySDK-3.0.1.xcframework.zip",
            checksum: "a591028440c786eaee70506372d38b95488c9173584d75da47c0f4f6307f11b2"
        )
    ]
)

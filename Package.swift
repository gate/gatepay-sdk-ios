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
            url: "https://github.com/gate/gatepay-sdk-ios/releases/download/2.0.0/GateOpenPaySDK-2.0.0.xcframework.zip",
            checksum: "53806338bcd6a2f0de71a45bfc49fc7a3efeb9c84d868cf2b9d250216a59bad8"
        )
    ]
)

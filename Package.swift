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
            url: "https://github.com/gate/gatepay-sdk-ios/releases/download/3.0.0/GateOpenPaySDK-3.0.0.xcframework.zip",
            checksum: "4dd73e14cff962f6e150b95da607891a186d762ae236be80d00195a43ee237f9"
        )
    ]
)

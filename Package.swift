// swift-tools-version: 5.9
import PackageDescription

// Closed binaries only. The Swift source stays in the private xulo-ios repository.
// Replace the checksums after Scripts/build-xcframework.sh publishes the zip files.
let package = Package(
    name: "Xulo",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "Xulo", targets: ["Xulo"]),
        .library(name: "XuloExtension", targets: ["XuloExtension"]),
    ],
    targets: [
        .binaryTarget(
            name: "Xulo",
            url: "https://github.com/XuloAI/xulo-ios-sdk/releases/download/0.2.1/Xulo.xcframework.zip",
            checksum: "4d55c1142a194bcae52746d07663935c31087c3c4bc60ad584ff1b4f3e030bea"
        ),
        .binaryTarget(
            name: "XuloExtension",
            url: "https://github.com/XuloAI/xulo-ios-sdk/releases/download/0.2.1/XuloExtension.xcframework.zip",
            checksum: "1c0ff8f9211aba637bf35ad6109ae7e1b4cfe86ad95db5af459bba982854f03a"
        ),
    ]
)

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
            url: "https://github.com/XuloAI/xulo-ios-sdk/releases/download/0.2.0/Xulo.xcframework.zip",
            checksum: "a28df0018331ee8d5515baf3ea448d1009ba939f346b184e3dfba2e9cb27b70e"
        ),
        .binaryTarget(
            name: "XuloExtension",
            url: "https://github.com/XuloAI/xulo-ios-sdk/releases/download/0.2.0/XuloExtension.xcframework.zip",
            checksum: "2e7a8a5e660ef6b4457af6d9568d78467144c955b3c9ad1175c8817d9b5621d9"
        ),
    ]
)

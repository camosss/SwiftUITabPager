// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "SwiftUITabPager",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(name: "SwiftUITabPager", targets: ["SwiftUITabPager"]),
    ],
    targets: [
        .target(name: "SwiftUITabPager"),
        .testTarget(name: "SwiftUITabPagerTests", dependencies: ["SwiftUITabPager"]),
    ],
    // Xcode 15 builds in Swift 5 mode, Xcode 16 and later in Swift 6 mode
    swiftLanguageVersions: [.v5, .version("6")]
)

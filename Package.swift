// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "bulgaria-edinen-grazhdanski-nomer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsBulgariaEdinenGrazhdanskiNomer", targets: ["PublicProjectsBulgariaEdinenGrazhdanskiNomer"]),
    ],
    targets: [
        .target(name: "PublicProjectsBulgariaEdinenGrazhdanskiNomer", path: "implementations/swift/Sources/PublicProjectsBulgariaEdinenGrazhdanskiNomer"),
        .testTarget(name: "PublicProjectsBulgariaEdinenGrazhdanskiNomerTests", dependencies: ["PublicProjectsBulgariaEdinenGrazhdanskiNomer"], path: "implementations/swift/Tests/PublicProjectsBulgariaEdinenGrazhdanskiNomerTests"),
    ]
)

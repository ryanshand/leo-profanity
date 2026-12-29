// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LeoProfanity",
    products: [.library(name: "LeoProfanity", targets: ["LeoProfanity"])],
    targets: [
        .target(name: "LeoProfanity"),
        .testTarget(name: "LeoProfanityTests", dependencies: ["LeoProfanity"])
    ]
)

// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WindowTamer",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "WindowTamer", targets: ["WindowTamer"]),
    ],
    dependencies: [
        .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", exact: "1.99.6"),
    ],
    targets: [
        .executableTarget(
            name: "WindowTamer",
            dependencies: [.product(name: "SwiftTerm", package: "SwiftTerm")],
            path: "Sources/WindowTamer",
            swiftSettings: [.unsafeFlags(["-parse-as-library"])]
        ),
    ]
)

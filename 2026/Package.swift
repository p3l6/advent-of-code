// swift-tools-version: 6.2

import PackageDescription

let config = Target.target(name: "Config", dependencies:[.product(name: "AocCore", package: "AocCore")], path: "config")

let days = (1...8).map { x in
    Target.executableTarget(name: "day\(x)", dependencies:["Config"], path: "day\(x)")
}

let package = Package(
    name: "AoC 2026",
    platforms: [.macOS(.v26)],
    dependencies: [.package(path: "./../AocCore")],
    targets: days + [config],
)

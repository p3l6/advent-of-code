// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "AocCore",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "AocCore", targets: ["AocCore"])
    ],
    targets: [
        .target(name: "AocCore", path: "sources"),
    ]
)

/* YEAR PACKAGE

 ...

*/

/* DAY TEMPLATE: /<YEAR>/dayX/main.swift

import Foundation
import Config
import AocCore
 
func day(_ input: Input) -> Answer {
    let lines = input.lines
    return .one(lines.count)
}

await aoc.run(day, X, [
    TestCase("""
""", .one(6)),
])

*/

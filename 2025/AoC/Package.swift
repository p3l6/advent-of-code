// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "AoC",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "Utility", path: "utility"),
        .executableTarget(name: "day1", dependencies:["Utility"], path: "day1"),
        .executableTarget(name: "day2", dependencies:["Utility"], path: "day2"),
        .executableTarget(name: "day3", dependencies:["Utility"], path: "day3"),
        .executableTarget(name: "day4", dependencies:["Utility"], path: "day4"),
        .executableTarget(name: "day5", dependencies:["Utility"], path: "day5"),
        .executableTarget(name: "day6", dependencies:["Utility"], path: "day6"),
        .executableTarget(name: "day7", dependencies:["Utility"], path: "day7"),
//        .executableTarget(name: "day8", dependencies:["Utility"], path: "day8"),
//        .executableTarget(name: "day9", dependencies:["Utility"], path: "day9"),
//        .executableTarget(name: "day10", dependencies:["Utility"], path: "day10"),
//        .executableTarget(name: "day11", dependencies:["Utility"], path: "day11"),
//        .executableTarget(name: "day12", dependencies:["Utility"], path: "day12"),
    ]
)

/* DAY TEMPLATE: ./dayX/main.swift

import Foundation
import Utility

func day(_ input: Input) -> Answer {
    let lines = input.lines
    return .one(lines.count)
}

await run(day, X, [
    TestCase("""
""", .one(6)),
])

*/

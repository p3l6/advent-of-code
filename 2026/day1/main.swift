import Foundation
import Config
import AocCore

func day(_ input: Input) -> Answer {
    let lines = input.lines
    return .one(lines.count)
}

await aoc.run(day, 1, [
    TestCase("""
""", .one(6)),
])

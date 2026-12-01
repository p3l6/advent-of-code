import Foundation
import Config
import AocCore

func day(_ input: Input) -> Answer {
    let ids = input.string.intsByLine
    var countedIds = [Int: Int]()
    for id in ids {
        countedIds[id] = (countedIds[id] ?? 0) + 1
    }
    let sortedIds = countedIds.sorted { $0.value > $1.value }.map(\.key)

    return .one(sortedIds[0] * sortedIds[1] * sortedIds[2])
        .two(sortedIds[sortedIds.count-1] * sortedIds[sortedIds.count-2] * sortedIds[sortedIds.count-3])
}

await aoc.run(day, 1, [
    TestCase("""
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
""", .one(186276).two(193050)),
])

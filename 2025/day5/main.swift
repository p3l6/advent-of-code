import Foundation
import Config
import AocCore

struct Id: Comparable, CustomStringConvertible {
    enum Kind: Comparable {
        case rangeStart
        case ingredient
        case rangeEnd
    }
    let kind: Kind
    let index: Int
    static func < (lhs: Self, rhs: Self) -> Bool {
        if lhs.index == rhs.index {
            return lhs.kind < rhs.kind
        }
        return lhs.index < rhs.index
    }
    var description: String {
        switch kind {
        case .rangeStart: return "(\(index)"
        case .rangeEnd: return "\(index))"
        case .ingredient: return "\(index)"
        }
    }
}

func day(_ input: Input) -> Answer {
    let sections = input.string.split(separator: "\n\n").map{ Input(string: String($0)) }
    let ranges = sections[0].ranges(separator: "\n")
    let ingredients = sections[1].lines.map{ Int($0)! }

    var ids = [Id]()
    ids += ranges.flatMap { [Id(kind: .rangeStart, index: $0.lowerBound), Id(kind: .rangeEnd, index: $0.upperBound)] }
    ids += ingredients.map{ Id(kind: .ingredient, index: $0) }
    ids.sort()
    debug("\(ids)")

    var freshLevel = 0
    var freshFood = 0
    var totalFreshIds = 0
    var freshnessStart = 0
    for id in ids {
        switch id.kind {
        case .rangeStart:
            if freshLevel == 0 {
                freshnessStart = id.index
            }
            freshLevel += 1
        case .rangeEnd:
            freshLevel -= 1
            if freshLevel == 0 {
                totalFreshIds += id.index - freshnessStart + 1
            }
        case .ingredient:
            if freshLevel > 0 {
                freshFood += 1
                debug("\(id.index) is fresh")
            }
        }
    }

    return .one(freshFood).two(totalFreshIds)
}

await aoc.run(day, 5, [
    TestCase("""
3-5
10-14
16-20
12-18

1
5
8
11
17
32
""", .one(3).two(14)),
])

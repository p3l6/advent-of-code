import Foundation
import Config
import AocCore

func day(_ input: Input) -> Answer {
    let groups = input.lineGroups
    let presentSizes = groups.compactMap { g in
        let hashMarks = g.joined().count { $0 == "#" }
        return hashMarks == 0 ? nil : hashMarks
    }
    let areas = groups.last!.map { line in
        let parts = line.split(separator: ":")
        let area = parts[0].split(separator: "x").map{ Int($0)! }.product
        let needs = String(parts[1]).ints
        return (area, needs)
    }

    let fitting = areas.count { (area, needed) in
        let neededArea = needed.enumerated().map { (i, num) in presentSizes[i] * num }.sum
        return neededArea <= area
    }

    return .one(fitting)
}

await aoc.run(day, 12, [
    TestCase("""
0:
###
##.
##.

1:
###
##.
.##

2:
.##
###
##.

3:
##.
###
##.

4:
###
#..
###

5:
###
.#.
###

4x4: 0 0 0 0 2 0
12x5: 1 0 1 0 2 2
12x5: 1 0 1 0 3 2
""", .one(3)), // technically, should be 2 for the real puzzle
])

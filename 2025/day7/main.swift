import Foundation
import Config
import AocCore

func day(_ input: Input) -> Answer {
    let manifold = input.grid
    var beams: [(loc: Loc, parent: Loc?, left: Bool)] = [(manifold.first("S"), manifold.first("S"), false)]
    var splitterTree = [Loc: (Loc?,Loc?)]()


    while !beams.isEmpty {
        let (beam, parent, left) = beams.popLast()!
        guard manifold.inBounds(beam.down) else { continue }
        switch manifold[beam.down] {
        case ".":
            beams.append((beam.down, parent, left))
        case "^":
            if splitterTree[beam.down] == nil { splitterTree[beam.down] = (nil,nil) }
            if let parent, left { splitterTree[parent] = (beam.down, splitterTree[parent]?.1) }
            if let parent, !left { splitterTree[parent] = (splitterTree[parent]?.0, beam.down) }

            if splitterTree[beam.down]?.0 == nil { beams.append((beam.down.left, beam.down, true)) }
            if splitterTree[beam.down]?.1 == nil { beams.append((beam.down.right, beam.down, false)) }
        default:
            print("!! Unexpected grid character: \(manifold[beam.down])")

        }
    }

    let start = manifold.first("S")
    var splittersToCalc = [start]
    var pathsBelow = [Loc: Int]()

    while !splittersToCalc.isEmpty {
        let splitter = splittersToCalc.last!
        let (left, right) = splitterTree[splitter]!
        var below = 2
        if let left {
            guard let belowLeft = pathsBelow[left] else {
                splittersToCalc.append(left)
                continue
            }
            below += belowLeft - 1
        }
        if let right {
            guard let belowRight = pathsBelow[right] else {
                splittersToCalc.append(right)
                continue
            }
            below += belowRight - 1
        }
        pathsBelow[splittersToCalc.popLast()!] = below
        debug("paths below \(splitter): \(below)")
    }

    return .one(splitterTree.keys.count - 1).two(pathsBelow[start]! - 1)
}

await aoc.run(day, 7, [
    TestCase("""
.......S.......
...............
.......^.......
...............
......^.^......
...............
.....^.^.^.....
...............
....^.^...^....
...............
...^.^...^.^...
...............
..^...^.....^..
...............
.^.^.^.^.^...^.
...............
""", .one(21).two(40)),
])

import Foundation
import Config
import AocCore


extension Grid<Character> {
    func isSquare(_ topPair: (Loc, Loc)) -> Bool {
        guard topPair.0.col != topPair.1.col else {
            print("Pair items have the same column!")
            return false
        }

        let topLeft = topPair.0.col < topPair.1.col ? topPair.0 : topPair.1
        let topRight = topPair.0.col < topPair.1.col ? topPair.1 : topPair.0

        let down = topRight.col - topLeft.col
        let back = topRight.row - topLeft.row

        guard topRight.row + down < boundary.row,
              0 <= topLeft.col - back else { return false }

        let allCorners = self[topLeft] == "#" &&
            self[topRight] == "#" &&
            self[Loc(row: topRight.row + down, col: topRight.col - back)] == "#" &&
            self[Loc(row: topLeft.row + down, col: topLeft.col - back)] == "#"

        if allCorners { debug("Square at [\(topLeft)] to [\(topRight)]") }
        return allCorners
    }
}

func topsidePairs(_ points: [Loc]) -> [(Loc, Loc)] {
    let byRow = points.sorted { $0.row < $1.row }
    var pairs = [(Loc, Loc)]()

    for (leftIdx, left) in byRow.enumerated() {
        guard leftIdx+1 < byRow.count else { continue }
        for rightIdx in leftIdx+1 ..< byRow.count {
            let right = byRow[rightIdx]
            if left.col < right.col {
                pairs.append((left, right))
            }
        }
    }
    return pairs
}

func day(_ input: Input) -> Answer {
    let forest = input.grid
    let treeSpots = forest.allLocations { $0 == "#" }

    var squares = 0
    var crookedSquares = 0
    for pair in topsidePairs(treeSpots) {
        if forest.isSquare(pair) {
            if pair.0.row == pair.1.row {
                squares += 1
                crookedSquares += 1
            } else {
                crookedSquares += 1
            }
        }
    }

    return .one(squares).two(crookedSquares)
}

await aoc.run(day, 3, [
    TestCase("""
#...#
.....
.....
.....
#...#
""", .one(1)),
    TestCase("""
.....
.....
.##..
.##..
.....
""", .one(1)),
    TestCase("""
#.###
.##.#
##.##
.#.#.
.##.#
""", .one(1)),
    TestCase("""
#..#
.##.
.##.
#..#
""", .one(2)),
    TestCase("""
.##..
.##.#
.....
#.##.
..##.
""", .one(2)),
    TestCase("""
#.#.#
.....
#.#.#
.....
#.#.#
""", .one(5)),
    TestCase("""
#####
#####
#####
#####
#####
""", .one(30)),
    TestCase("""
.#...
....#
.....
#....
...#.
""", .two(1)),
    TestCase("""
#.###
.##.#
##.##
.#.#.
.##.#
""", .two(5)),
])

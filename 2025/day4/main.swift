import Foundation
import Config
import AocCore

func movableRolls(in grid: Grid<Bool>) -> [Loc] {
    var locations = [Loc]()

    for (loc, isPaper) in grid.iterator() {
        if !isPaper { continue }
        let nearbyPaper = grid.neighbors8(of: loc).count(where: { grid[$0] })
        debug("\(nearbyPaper) rolls around \(loc)")
        if nearbyPaper < 4 {
            locations.append(loc)
        }
    }
    return locations
}

func day(_ input: Input) -> Answer {
    let papers = input.grid.map { $0 == "@" }
    var movableRollsByStep = [Int]()
    repeat {
        let movableRolls = movableRolls(in: papers)
        movableRollsByStep.append(movableRolls.count)
        movableRolls.forEach { papers[$0] = false }
    } while movableRollsByStep.last! != 0

    return .one(movableRollsByStep[0])
        .two(movableRollsByStep.sum)
}

await aoc.run(day, 4, [
    TestCase("""
..@@.@@@@.
@@@.@.@.@@
@@@@@.@.@@
@.@@@@..@.
@@.@@@@.@@
.@@@@@@@.@
.@.@.@.@@@
@.@@@.@@@@
.@@@@@@@@.
@.@.@@@.@.
""", .one(13).two(43)),
])


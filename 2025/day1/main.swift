import Foundation
import Config
import AocCore

func day(input: Input) -> Answer {
    let moves = input.lines.map {
        let direction = $0.prefix(1)
        let value = $0.dropFirst()
        return (direction == "L" ? -1 : 1) * Int(value)!
    }

    var dial = 50
    var stops = Array.init(repeating: 0, count: 100)
    var zeroPasses = 0

    for move in moves {
        let prev = dial
        dial += move % 100
        var zeroPassesThisMove = abs(move / 100)

        if dial == 0 && prev == 0 {
            zeroPassesThisMove -= 1
            debug ("correction for zero")
        }
        if dial < 0 && prev > 0 {
            zeroPassesThisMove += 1
            debug("manual underflow")
        } else if dial > 100 && prev < 100 {
            debug("manual overflow")
            zeroPassesThisMove += 1
        }

        dial = (dial + 100) % 100 // make it positive
        stops[dial] += 1
        zeroPasses += zeroPassesThisMove

        debug("The dial is rotated \(move) to point at \(dial), passing zero \(zeroPassesThisMove) times")
    }

    return .one(stops[0]).two(zeroPasses+stops[0])
}

await aoc.run(day, 1, [
    TestCase("""
L68
L30
R48
L5
R60
L55
L1
L99
R14
L82
""", .one(3).two(6)),
    TestCase("""
R1000
""", .two(10)),
    TestCase("""
L50
L100
""", .two(2)),
    TestCase("""
L50
R1
""", .two(1)),
    TestCase("""
R50
R200
""", .two(3))
])

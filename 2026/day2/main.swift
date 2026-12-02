import Foundation
import Config
import AocCore

enum Waypoint: Int {
    case r = 0
    case o, y, g, b, v

    static func fromChar(_ char: Character) -> Waypoint {
        switch char {
        case "r": .r
        case "o": .o
        case "y": .y
        case "g": .g
        case "b": .b
        case "v": .v
        default: exit(2)
        }
    }

    var farthest: [Waypoint] {
        switch self {
        case .r: [.r, .v, .b, .g, .y, .o]
        case .o: [.o, .r, .v, .b, .g, .y]
        case .y: [.y, .o, .r, .v, .b, .g]
        case .g: [.g, .y, .o, .r, .v, .b]
        case .b: [.b, .g, .y, .o, .r, .v]
        case .v: [.v, .b, .g, .y, .o, .r]
        }
    }
}

struct Destinations {
    var counts: [Waypoint: Int] = [
        .r: 0, .o: 0, .y: 0, .g: 0, .b: 0, .v: 0
    ]

    init(_ waypoints: [Waypoint]) {
        for wp in waypoints {
            counts[wp]! += 1
        }
    }

    var isEmpty: Bool { counts.allSatisfy { $1 == 0 } }

    mutating func takeFarthest(from start: Waypoint) -> Waypoint {
        for option in start.farthest {
            if counts[option]! > 0 {
                counts[option]! -= 1
                return option
            }
        }

        debug("Failed to match option")
        return .r
    }
}

struct Travel {
    var current =  Waypoint.r
    var position = 0

    mutating func move(to next: Waypoint) {
        if next == current {
            position += 6
        } else {
            let difference = (next.rawValue - current.rawValue + 6) % 6
            position += difference
        }

        current = next
    }
}

func day(_ input: Input) -> Answer {
    let program = input.string.trimmingCharacters(in: .whitespacesAndNewlines).map(Waypoint.fromChar)
    
    var travel = Travel()
    for step in program {
        travel.move(to: step)
    }

    var longTravel = Travel()
    var destinations = Destinations(program)
    while !destinations.isEmpty {
        longTravel.move(to: destinations.takeFarthest(from: longTravel.current))
    }

    return .one(travel.position).two(longTravel.position)
}

await aoc.run(day, 2, [
    TestCase("obbvb", .one(16)),
    TestCase("roygbv", .one(11)),
    TestCase("vbgyor", .one(30)),
    TestCase("vvvvvv", .one(35)),
    TestCase("rybryb", .two(32)),
    TestCase("vrvbvg", .two(33)),
    TestCase("groovyyoyo", .two(55)),
    TestCase("roygbvroygbvroygbv", .two(103)),
])

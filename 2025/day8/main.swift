import Foundation
import Config
import AocCore

struct Point: Equatable, Hashable {
    let x, y, z: Int
    func dist(_ other: Point) -> Double {
        sqrt(
            pow(Double(x - other.x), 2) +
            pow(Double(y - other.y), 2) +
            pow(Double(z - other.z), 2)
        )
    }
}

struct Pair: Comparable {
    let a, b: Point
    let dist: Double

    static func < (lhs: Pair, rhs: Pair) -> Bool {
        lhs.dist < rhs.dist
    }
}

func day(_ input: Input) -> Answer {
    let points = input.lines.map {
        let parts = $0.split(separator: ",").map{ Int($0)! }
        return Point(x: parts[0], y: parts[1], z: parts[2])
    }
    let connectionsToMake = points.count < 50 ? 10 : 1000


    var pairs = [Pair]()
    for (aIdx, a) in points.enumerated() {
        let bStart = aIdx + 1
        guard bStart < points.count else { continue }
        for b in points[bStart...] {
            pairs.append(Pair(a: a, b: b, dist: a.dist(b)))
        }
    }

    pairs.sort()

    // maps each connected point to the circuit "root"
    var circuits = [Point: Point]()
    var numCircuits = 0
    var partOne = 0
    var partTwo = 0
    for (connection, shortPair) in pairs.enumerated() {
        // check part one
        if connection == connectionsToMake {
            let sizes = circuits.values.reduce(into: [:]) { counts, root in
                counts[root, default: 0] += 1
            }.values.sorted(by: >)

            partOne = sizes[0] * sizes[1] * sizes[2]
        }

        let rootA = circuits[shortPair.a]
        let rootB = circuits[shortPair.b]
        if let rootA, let rootB {
            if rootA == rootB { continue }
            circuits.forEach { (key: Point, value: Point) in
                if value == rootB {
                    circuits[key] = rootA
                }
            }
            numCircuits -= 1
            debug("joining circuits, now \(numCircuits), using \(circuits.count) boxes")
        } else if let rootA {
            circuits[shortPair.b] = rootA
        } else if let rootB {
            circuits[shortPair.a] = rootB
        } else {
            circuits[shortPair.a] = shortPair.a
            circuits[shortPair.b] = shortPair.a
            numCircuits += 1
            debug("new circuit, now \(numCircuits), using \(circuits.count) boxes")
        }

        // check part two
        if circuits.count >= points.count && numCircuits == 1 {
            partTwo = shortPair.a.x * shortPair.b.x
            break
        }
    }

    return .one(partOne).two(partTwo)
}

await aoc.run(day, 8, [
    TestCase("""
162,817,812
57,618,57
906,360,560
592,479,940
352,342,300
466,668,158
542,29,236
431,825,988
739,650,466
52,470,668
216,146,977
819,987,18
117,168,530
805,96,715
346,949,466
970,615,88
941,993,340
862,61,35
984,92,344
425,690,689
""", .one(40).two(25272)),
])

import Foundation
import Config
import AocCore

func triangulateTaxi( x1: Int, y1: Int, d1: Int,
                      x2: Int, y2: Int, d2: Int,
                      x3: Int, y3: Int, d3: Int) -> (x: Int, y: Int)? {
    // Loop over all pts in d1 diamond, check them against others
    for d in -d1...d1 {
        let x = x1 + d
        let ya = y1 + (d1-abs(d))
        let yb = y1 - (d1-abs(d))

        if abs(x-x2) + abs(ya-y2) == d2 &&
            abs(x-x3) + abs(ya-y3) == d3 {
            return (x,ya)
        }
        if abs(x-x2) + abs(yb-y2) == d2 &&
            abs(x-x3) + abs(yb-y3) == d3 {
            return (x,yb)
        }
    }
    return nil
}

func day(_ input: Input) -> Answer {
    var nodes = [Int: Set<Int>]()
    for line in input.lines {
        let parts = line.split(separator: "-")
        let source = Int(parts[0])!
        let dests = parts[1].split(separator: ",").map{Int($0)!}
        for dest in dests {
            var sourceSet = nodes[source] ?? Set()
            sourceSet.insert(dest)
            nodes[source] = sourceSet
            var destSet = nodes[dest] ?? Set()
            destSet.insert(source)
            nodes[dest] = destSet
        }
    }

    let cornerNodes = nodes.filter { $0.value.count == 2 }
    let sideNodes = nodes.filter { $0.value.count == 3 }

    var possibleCenters = Set<Int>(nodes.keys)
    possibleCenters.subtract(cornerNodes.keys)
    possibleCenters.subtract(sideNodes.keys)

    var lastNodeRing = Set(sideNodes.keys)
    while possibleCenters.count > 1 {
        let nextNodeRing = possibleCenters.filter { !nodes[$0]!.intersection(lastNodeRing).isEmpty }
        possibleCenters.subtract(nextNodeRing)
        lastNodeRing = nextNodeRing
    }

    // special case the smaller testcase coord system
    let goal = (
        node:    nodes.count < 10 ? 7 : 2026,
        coord1x: nodes.count < 10 ? 11 : 47,
        coord1y: nodes.count < 10 ? 20 : 30,
        coord2x: nodes.count < 10 ? 10 : 29,
        coord2y: nodes.count < 10 ? 22 : 59,
        coord3x: nodes.count < 10 ? 12 : 56,
        coord3y: nodes.count < 10 ? 20 : 35,
    )

    func distance(a: Int, b: Int) -> Int {
        // Breadth-first graph distance between a-b
        var toExplore = [(key: a, dist: 0)]
        var explored = Set<Int>(arrayLiteral: a)
        while !toExplore.isEmpty {
            let (thisNode, dist) = toExplore.removeFirst()
            for nextNode in nodes[thisNode]! {
                guard !explored.contains(nextNode) else { continue }
                guard nextNode != b else { return dist + 1 }
                toExplore.append((nextNode, dist + 1))
                explored.insert(nextNode)
            }
        }

        print("Error: distance not found")
        return 0
    }

    let dist1 = distance(a: 1, b: goal.node)
    let dist2 = distance(a: 2, b: goal.node)
    let dist3 = distance(a: 3, b: goal.node)

    let coords = triangulateTaxi(x1: goal.coord1x, y1: goal.coord1y, d1: dist1,
                                 x2: goal.coord2x, y2: goal.coord2y, d2: dist2,
                                 x3: goal.coord3x, y3: goal.coord3y, d3: dist3)!

    // :TODO: Part 2 doesn't work:
    // The are multiple solutions here, since point 1 & 3 have parallel borders along the side of point 2.
    // So really, looking at ~14 options for this input, but there must be a better way. 

    return .one(possibleCenters.first!).two("\(coords.x),\(coords.y)")
}

await aoc.run(day, 6, [
    TestCase("""
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
""", .one(6).two("12,22")),
])

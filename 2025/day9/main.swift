import Foundation
import Config
import AocCore

struct Point: Equatable, Hashable {
    let x, y: Int
    func area(_ other: Point) -> Int {
        (abs(x - other.x) + 1) *
        (abs(y - other.y) + 1)
    }
}

struct Pair: Comparable {
    let a, b: Point
    let area: Int

    static func < (lhs: Pair, rhs: Pair) -> Bool {
        lhs.area < rhs.area
    }
    static func > (lhs: Pair, rhs: Pair) -> Bool {
        lhs.area > rhs.area
    }
}

struct Outline {
    struct Segment {
        enum Direction: Hashable {
            case up, down, left, right
            static func from(_ a: Point, to b: Point) -> Direction {
                if b.x > a.x { .right }
                else if b.x < a.x { .left }
                else if b.y > a.y { .down }
                else if b.y < a.y { .up }
                else { fatalError("Duplicate points") }
            }
        }
        let start: Point
        let end: Point
        let dir: Direction

        let low: Int
        let high: Int
        let along: Int
        let horiz: Bool
        init(start: Point, end: Point) {
            self.start = start
            self.end = end
            dir = .from(start, to: end)
            horiz = dir == .right || dir == .left
            low = horiz ? min(start.x, end.x) : min(start.y, end.y)
            high = horiz ? max(start.x, end.x) : max(start.y, end.y)
            along = horiz ? min(start.y, end.y) : min(start.x, end.x)

            if horiz && start.y != end.y { fatalError("diagonal segment") }
            if !horiz && start.x != end.x { fatalError("diagonal segment") }
        }

        static func perimeterOf(_ pair: Pair) -> [Segment] {
            [
                Segment(start: pair.a, end: Point(x: pair.a.x, y: pair.b.y)),
                Segment(start: pair.a, end: Point(x: pair.b.x, y: pair.a.y)),
                Segment(start: pair.b, end: Point(x: pair.a.x, y: pair.b.y)),
                Segment(start: pair.b, end: Point(x: pair.b.x, y: pair.a.y)),
            ]
        }
    }
    let segments: [Segment]
    let clockwise: Bool

    init(points: [Point]) {
        var clockwiseTurns = 0

        var prevSegment = Segment(start: points.last!, end: points.first!)
        var segments = [prevSegment]

        for point in points[1...] {
            let nextSegment = Segment(start: prevSegment.end, end: point)
            switch (prevSegment.dir, nextSegment.dir) {
            case (.up, .left), (.left, .down), (.down, .right), (.right, .up): clockwiseTurns -= 1
            case (.up, .right), (.right, .down), (.down, .left), (.left, .up): clockwiseTurns += 1
            default: fatalError("Did not turn")
            }
            segments.append(nextSegment)
            prevSegment = nextSegment
        }
        debug("clockwise turns: \(clockwiseTurns)")
        self.segments = segments
        clockwise = clockwiseTurns > 0
    }

    func isInterior(point: Point) -> Bool {
        var coveredUp = false
        var coveredDown = false
        var coveredRight = false
        var coveredLeft = false

        for segment in segments {
            if segment.start == point || segment.end == point {
                return true
            }
            if segment.dir == .up && segment.low <= point.y && point.y <= segment.high &&
                (clockwise && segment.along <= point.x) || (!clockwise && segment.along >= point.x) {
                coveredUp = true
            } else if segment.dir == .down && segment.low <= point.y && point.y <= segment.high &&
                (clockwise && segment.along >= point.x) || (!clockwise && segment.along <= point.x) {
                coveredDown = true
            } else if segment.dir == .left && segment.low <= point.x && point.x <= segment.high &&
                (clockwise && segment.along >= point.y) || (!clockwise && segment.along <= point.y) {
                coveredLeft = true
            } else if segment.dir == .right && segment.low <= point.x && point.x <= segment.high &&
                (clockwise && segment.along <= point.y) || (!clockwise && segment.along >= point.y) {
                coveredRight = true
            }

            if coveredUp && coveredDown && coveredLeft && coveredRight {
                return true
            }
        }
        return false
    }

    func intersects(_ checkSeg: Segment) -> Bool {
        for segment in segments {
            if segment.horiz == checkSeg.horiz { continue }

            if checkSeg.low < segment.along && segment.along < checkSeg.high &&
                segment.low < checkSeg.along && checkSeg.along < segment.high {
                return true
            }
        }
        return false
    }
}


func day(_ input: Input) -> Answer {
    let points = input.lines.map {
        let parts = $0.split(separator: ",").map{ Int($0)! }
        return Point(x: parts[0], y: parts[1])
    }

    var pairs = [Pair]()
    for (aIdx, a) in points.enumerated() {
        let bStart = aIdx + 1
        guard bStart < points.count else { continue }
        for b in points[bStart...] {
            pairs.append(Pair(a: a, b: b, area: a.area(b)))
        }
    }

    pairs.sort(by: >)

    let outline = Outline(points: points)
    let largestInterior = pairs.first() { pair in
//        print("checking size \(pair.area): ", terminator: "")

        // Complementing corners and center are interior
        if !outline.isInterior(point: Point(x: pair.a.x, y: pair.b.y)) ||
            !outline.isInterior(point: Point(x: pair.b.x, y: pair.a.y)) ||
            !outline.isInterior(point: Point(x: (pair.a.x+pair.b.x)/2, y: (pair.a.y+pair.b.y)/2)){
//            print("exterior corners")
            return false
        }

        // perimeter doesnt cross a segment
        let perimeter = Outline.Segment.perimeterOf(pair)

        if outline.intersects(perimeter[0]) ||
            outline.intersects(perimeter[1]) ||
            outline.intersects(perimeter[2]) ||
            outline.intersects(perimeter[3]) {
//            print("intersects a perimeter")
            return false
        }

        debug("largest pair is: \(pair)")
        return true
    }

    // Debug: print picture similar to explanation
//    let grid = Grid(repeating: Character("."), bounds: Loc(row: 9, col: 14))
//    for (loc, _) in grid.iterator() {
//        let point = Point(x: loc.col, y: loc.row)
//        if points.contains(point) { grid[loc] = "#" }
//        else if outline.isInterior(point: Point(x: loc.col, y: loc.row)) { grid[loc] = "X" }
//    }
//    grid.output()

    return .one(pairs.first!.area).two(largestInterior!.area)
}

await aoc.run(day, 9, [
    TestCase("""
7,1
11,1
11,7
9,7
9,5
2,5
2,3
7,3
""", .one(50).two(24)),
])


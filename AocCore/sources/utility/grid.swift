import Foundation

@DebugDescription
public struct Loc: Hashable, CustomDebugStringConvertible {
    public let row, col: Int
    public init(row: Int, col: Int) {
        self.row = row
        self.col = col
    }

    public var up: Loc { Loc(row: row-1, col: col) }
    public var down: Loc { Loc(row: row+1, col: col) }
    public var left: Loc { Loc(row: row, col: col-1) }
    public var right: Loc { Loc(row: row, col: col+1) }

    public var debugDescription: String { "r \(row) c \(col)"}
}

public protocol GridProtocol<Element> {
    associatedtype Element
    subscript (_ at: Loc) -> Element { get set }
    var boundary: Loc { get }
    func locInTopGrid(_ loc: Loc) -> Loc
}

public extension GridProtocol {
    func subgrid(from: Loc, to: Loc) -> SubGrid<Element> { SubGrid(inside: self, from: from, to: to) }
    
    func iterator() -> GridIterator<Element> {
        GridIterator(self)
    }
}

public struct GridIterator<GridElement>: IteratorProtocol, Sequence {
    let grid: any GridProtocol<GridElement>
    var currentLoc = Loc(row: 0, col: -1)

    init(_ grid: any GridProtocol<GridElement>) {
        self.grid = grid
    }

    mutating public func next() -> (Loc, GridElement)? {
        currentLoc = Loc(row: currentLoc.row, col: currentLoc.col+1)

        if currentLoc.col >= grid.boundary.col {
           currentLoc = Loc(row: currentLoc.row+1, col: 0)
        }

        guard currentLoc.row < grid.boundary.row else { return nil }

        return (currentLoc, grid[currentLoc])
    }
}

public class Grid<Element>: GridProtocol {
    var storage: [Element]
    let rowSize: Int
    let rows: Int

    public init(rows: [[Element]]) {
        self.storage = Array(rows.joined())
        self.rowSize = rows.first!.count
        self.rows = rows.count
    }

    public init(repeating: Element, bounds: Loc) {
        self.storage = Array(repeating: repeating, count: bounds.row * bounds.col)
        self.rowSize = bounds.col
        self.rows = bounds.row
    }

    private init(storage: [Element], rowSize: Int, rows: Int) {
        self.storage = storage
        self.rowSize = rowSize
        self.rows = rows
    }

    public subscript (_ at: Loc) -> Element {
        get { storage[at.row * rowSize + at.col] }
        set { storage[at.row * rowSize + at.col] = newValue }
    }

    /// Boundary is past the valid edge of the grid, for use with `..<`
    public var boundary: Loc {
        Loc(row: rows, col: rowSize)
    }

    public func inBounds(_ loc: Loc) -> Bool {
        loc.row >= 0 && loc.row < rows && loc.col >= 0 && loc.col < rowSize
    }

    public func locInTopGrid(_ loc: Loc) -> Loc { loc }

    public func map<newElement>(_ transform: (Element) -> newElement) -> Grid<newElement> {
        Grid<newElement>(storage: storage.map(transform), rowSize: rowSize, rows: rows)
    }

    public func count(where matching: (Element)->Bool) -> Int {
        storage.count(where: matching)
    }

    public func allLocations(where matching: (Element)->Bool) -> [Loc] {
        var locations = [Loc]()
        for (loc, element) in self.iterator() {
            if matching(element) {
                locations.append(loc)
            }
        }
        return locations
    }

    /// Only returns neighbors inside bounds
    public func neighbors4(of loc: Loc) -> [Loc] {
        var n = [Loc]()
        if (loc.row > 0) { n.append(Loc(row: loc.row-1, col: loc.col)) }
        if (loc.col > 0) { n.append(Loc(row: loc.row, col: loc.col-1)) }
        if (loc.row+1 < boundary.row) { n.append(Loc(row: loc.row+1, col: loc.col)) }
        if (loc.col+1 < boundary.col) { n.append(Loc(row: loc.row, col: loc.col+1)) }
        return n
    }

    /// Only returns neighbors inside bounds
    public func neighbors8(of loc: Loc) -> [Loc] {
        var n = neighbors4(of: loc)
        if (loc.row > 0 && loc.col > 0) { n.append(Loc(row: loc.row-1, col: loc.col-1)) }
        if (loc.row > 0 && loc.col+1 < boundary.col) { n.append(Loc(row: loc.row-1, col: loc.col+1)) }
        if (loc.row+1 < boundary.row && loc.col > 0) { n.append(Loc(row: loc.row+1, col: loc.col-1)) }
        if (loc.row+1 < boundary.row && loc.col+1 < boundary.col) { n.append(Loc(row: loc.row+1, col: loc.col+1)) }
        return n
    }
}

public extension Grid where Element == Character {
    func output() {
        for row in 0..<self.boundary.row {
            for col in 0..<self.boundary.col {
                print(self[Loc(row: row, col: col)], terminator: "")
            }
            print()
        }
    }
}

public extension Grid where Element: Equatable {
    func first(_ matching: Element) -> Loc {
        let absIndex = storage.firstIndex(where: { matching == $0 })!
        return Loc(row: absIndex / rowSize, col: absIndex % rowSize)
    }
}

public class SubGrid<Element>: GridProtocol {
    var parent: any GridProtocol<Element>
    let minRow, maxRow: Int
    let minCol, maxCol: Int

    /// Locations are inclusive
    init(inside parent: any GridProtocol<Element>, from: Loc, to: Loc) {
        self.parent = parent
        minRow = max(min(from.row, to.row), 0)
        minCol = max(min(from.col, to.col), 0)
        maxRow = min(max(from.row, to.row)+1, parent.boundary.row)
        maxCol = min(max(from.col, to.col)+1, parent.boundary.col)
    }

    public subscript (_ at: Loc) -> Element {
        get { parent[Loc(row: minRow+at.row, col: minCol+at.col)] }
        set { parent[Loc(row: minRow+at.row, col: minCol+at.col)] = newValue }
    }

    public var boundary: Loc { Loc(row: maxRow - minRow, col: maxCol - minCol) }

    public func locInTopGrid(_ loc: Loc) -> Loc {
        parent.locInTopGrid(Loc(row: minRow+loc.row, col: minCol+loc.col))
    }
}

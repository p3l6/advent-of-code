import Foundation
import Config
import AocCore

enum Location {
    case exact(x:Int, y:Int)
    case relative(to:String, dx:Int, dy:Int)
    case between(a:String, b:String)

    var isExact: Bool {
        if case .exact = self { return true }
        else { return false }
    }
}

struct Item {
    let name: String
    let location: Location
    var alternate: Location? = nil
    var alternate2: Location? = nil
}

struct Map {
    var itemsByName: [String: Item]
    var itemsToFind = [String]()

    func reqs(_ name: String) -> [String] {
        let baseReqs: [String] = switch itemsByName[name]!.location {
        case .exact: []
        case let .relative(other, _, _): [other]
        case let .between(a, b): [a,b]
        }
        return baseReqs.filter{ !itemsByName[$0]!.location.isExact }
    }

    mutating func updateLocation(_ name: String) {
        switch itemsByName[name]!.location {
        case .exact:
            return
        case let .relative(originName, dx, dy):
            let origin = itemsByName[originName]!
            guard case let .exact(x,y) = origin.location else {
                print("Relative origin isn't exact!")
                return
            }
            itemsByName[name] = Item(name: name, location: .exact(x: x+dx, y: y+dy))
        case let .between(aName, bName):
            let a = itemsByName[aName]!
            let b = itemsByName[bName]!
            guard case let .exact(ax,ay) = a.location,
                  case let .exact(bx,by) = b.location else {
                print("Relative origin isn't exact!")
                return
            }
            itemsByName[name] = Item(name: name, location: .exact(x: (ax+bx)/2, y: (ay+by)/2))
        }
    }

    mutating func locate(_ name: String) -> (x: Int, y: Int) {
        guard let item = itemsByName[name] else {
            print("Bad item name!")
            return (0,0)
        }

        if case let .exact(x,y) = item.location {
            return (x,y)
        }
        
        itemsToFind.append(name)

        while !itemsToFind.isEmpty {
            let toFind = itemsToFind.last!
            let reqs = reqs(toFind)
            if reqs.isEmpty {
                updateLocation(toFind)
                itemsToFind.removeLast()
            } else {
                itemsToFind.append(contentsOf: reqs)
            }
        }

        if case let .exact(x,y) = itemsByName[name]?.location {
            return (x,y)
        }

        print("Failed to locate!")
        return (0,0)
    }
}

func day(_ input: Input) -> Answer {
    let items: [Item] = input.lines.map { line in
        if let match = line.wholeMatch(of: /([A-Z]+) is at ([0-9]+),([0-9]+)/) {
            return Item(name: String(match.1),
                        location: .exact(x: Int(match.2)!,
                                         y: Int(match.3)!))
        } else if let match = line.wholeMatch(of: /([A-Z]+) is ([0-9+-]+),([0-9+-]+) from ([A-Z]+)/) {
            return Item(name: String(match.1),
                        location: .relative(to: String(match.4),
                                            dx: Int(match.2)!,
                                            dy: Int(match.3)!))
        } else if let match = line.wholeMatch(of: /([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
            return Item(name: String(match.1),
                        location: .between(a: String(match.2),
                                           b: String(match.3)))
        }

        print("Failed to match line pattern!")
        return Item(name: "foo", location: .exact(x: 0, y: 0))
    }

    var itemsByName = [String: Item]()
    for item in items {
        if let prev =  itemsByName[item.name] {
            // duplicate entries
            var updated = prev
            if prev.alternate == nil {
                updated.alternate = item.location
            } else {
                updated.alternate2 = item.location
            }
            itemsByName[item.name] = updated
        } else {
            // standard case
            itemsByName[item.name] = item
        }
    }

    var map = Map(itemsByName: itemsByName)
    let shovel = map.locate("SHOVEL")


    // :TODO: Part two requries looking up reverse operations,
    // ie, the only hint for B:   A is between B and C
    // and also likely requires examining the location alternates, ie overspecified nodes
//    let x = map.locate("X")

    return .one("\(shovel.x),\(shovel.y)")
//        .two("\(x.x),\(x.y)")
}

await aoc.run(day, 7, [
    TestCase("""
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
X is at 0,0
""", .one("10185,13797")),
])

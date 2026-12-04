import Foundation
import Config
import AocCore

enum Color: Character {
    case r = "r"
    case o = "o"
    case y = "y"
    case g = "g"
    case b = "b"
    case v = "v"
    case any = "?"
}

struct Printer: CustomDebugStringConvertible {
    var debugDescription: String { String(barcode.map(\.rawValue)) }

    let barcode: [Color]

    func program(length: Int) -> [Color]? {
        var program = Array(repeating: Color.any, count: length)

        for i in 0..<barcode.count {
            guard barcode[i] != .any else { continue }
            if program[i % length] == .any {
                program[i % length] = barcode[i]
                continue
            } else if barcode[i] != program[i % length] {
                return nil
            }
        }
        return program
    }

    var cost: Int {
        for x in 1..<barcode.count {
            if let p = program(length: x) {
                return p.count
            }
        }

        return barcode.count
    }
}


func day(_ input: Input) -> Answer {
    let barcodes = input.lines
    let printers = barcodes.map {
        Printer(barcode: Array($0).map{Color(rawValue: $0)!})
    }

    let bigBarcode = input.lines.joined()
    let bigPrinter = Printer(barcode: Array(bigBarcode).map{Color(rawValue: $0)!})
    return .one(printers.map(\.cost).sum).two(bigPrinter.cost)
}

await aoc.run(day, 4, [
    TestCase("""
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
""", .one(16)),
    TestCase("""
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
""", .two(16)),
])

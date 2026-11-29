import Foundation
import Config
import AocCore

func hasEqualSubstrings(_ str: String, splitInto: Int) -> Bool {
    guard str.count % splitInto == 0 else { return false }
    let substringSize = str.count / splitInto

    var index = str.index(str.startIndex, offsetBy: substringSize)
    let target = str[str.startIndex..<index]

    while index < str.endIndex {
        let nextIndex = str.index(index, offsetBy: substringSize)
        let subString = str[index..<nextIndex]
        if subString != target {
            return false
        }
        index = nextIndex
    }
    return true
}

func isInvalid(_ id: Int) -> Bool {
    let idStr = String(id)
    if hasEqualSubstrings(idStr, splitInto: 2) {
        debug("found invalid id \(id)")
        return true
    }
    return false
}

func isExpandedInvalid(_ id: Int) -> Bool {
    guard id > 10 else { return false }
    let idStr = String(id)
    for parts in 2...idStr.count {
        if hasEqualSubstrings(idStr, splitInto: parts) {
            debug("found expanded invalid id \(id), split \(parts) times")
            return true
        }
    }
    return false
}

func day(_ input: Input) -> Answer {
    let ranges = input.ranges()
    var sumInvalids = 0
    var sumExpandedInvalids = 0

    for range in ranges {
        for x in range {
            if isInvalid(x) {
                sumInvalids += x
            }
            if isExpandedInvalid(x) {
                sumExpandedInvalids += x
            }
        }
    }

    return .one(sumInvalids).two(sumExpandedInvalids)
}

await aoc.run(day, 2, [
    TestCase("""
11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124
""", .one(1227775554).two(4174379265)),
])

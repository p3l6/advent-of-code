import Foundation
import Config
import AocCore

func activatedIndexes(in bank: [Int], activating count: Int) -> Set<Int> {
    var indexes = [Int]()

    for reserved in (0..<count).reversed() {
        let safeEndIndex = bank.endIndex - reserved
        let safeStartIndex = (indexes.last ?? -1) + 1

        if safeStartIndex+1 == safeEndIndex {
            indexes.append(safeStartIndex)
        } else {
            indexes.append(bank.indexOfMax(from:safeStartIndex, to: safeEndIndex))
        }
    }
    return indexes.set
}

func day(_ input: Input) -> Answer {
    let banks = input.lines.map(\.digits)
    let jolts = banks.map { bank in
        let indexes = activatedIndexes(in: bank, activating: 2)
        let jolt = bank
            .enumerated()
            .filter { i, x in indexes.contains(i) }
            .map {String($0.1)}
            .joined()
        debug("Using jolt value \(jolt) for \(bank.enumerated().map{ indexes.contains($0.0) ? "[\(String($0.1))]" : String($0.1) }.joined())")
        return Int(jolt)!
    }

    let bigJolts = banks.map { bank in
        let indexes = activatedIndexes(in: bank, activating: 12)
        let jolt = bank
            .enumerated()
            .filter { i, x in indexes.contains(i) }
            .map {String($0.1)}
            .joined()
        debug("Using jolt value \(jolt) for \(bank.enumerated().map{ indexes.contains($0.0) ? "[\(String($0.1))]" : String($0.1) }.joined())")
        return Int(jolt)!
    }

    return .one(jolts.sum).two(bigJolts.sum)
}

await aoc.run(day, 3, [
    TestCase("""
987654321111111
811111111111119
234234234234278
818181911112111
""", .one(357).two(3121910778619)),
    TestCase("""
1282232212122212223323232326225322523212721122222221222221242322313222722222222122322222232221232222
""", .one(87))
])

// 17498 too high

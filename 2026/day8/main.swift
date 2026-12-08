import Foundation
import Config
import AocCore


struct PasswordGen {
    let seed: String
    let targetIdx: Int
    let size: Int

    /// First implementation, builds the whole string
    func findNaive() -> String {
        var text = seed
        var iteration = 0
        while text.count < targetIdx + size {
            let prefix = text[iteration ..< iteration + iteration + 1]
            text.append(contentsOf: prefix.reversed())
            iteration += 1
        }

        return text[targetIdx ..< targetIdx + size]
    }

    /// recursively work "backwards" from each required index to determine it's seed index
    func find() -> String {
        String(
            (targetIdx ..< targetIdx + size)
            .map { determineChar(at: $0) }
            )
    }

    func step(for index: Int) -> (step: Int, offsetFromEnd: Int) {
        var length = seed.count
        var step = 0
        while length <= index {
            step += 1
            length += step
        }
        return (step, length - index - 1)
    }

    func determineChar(at index: Int) -> Character {
        guard index >= seed.count else {
            return seed[index].first!
        }

        var index = index
        var step = -1
        var offsetFromEnd = -1

        repeat {
            (step, offsetFromEnd) = self.step(for: index)
            index = (step - 1) + offsetFromEnd
        } while index >= seed.count

        return seed[index].first!
    }
}

func day(_ input: Input) -> Answer {
    let lines = input.lines.map { $0.split(separator: ": ") }
    let seed = String(lines[0][1])
    let start = Int(lines[1][1])! - 1
    let len = Int(lines[2][1])!

    let passGen = PasswordGen(seed: seed, targetIdx: start, size: len)

    // one hundred trillion!
    let passGen2 = PasswordGen(seed: seed, targetIdx: 100_000_000_000_000 + start, size: len)

    return .one(passGen.find())
        .two(passGen2.find())
}

await aoc.run(day, 8, [
    TestCase("""
Seed: abcde
Password start: 60
Password length: 8
""", .one("dceacbed").two("edebcaac")),
])

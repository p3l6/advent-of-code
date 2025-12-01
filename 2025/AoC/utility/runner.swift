import Foundation

nonisolated(unsafe) private var debugPrints = [String]()

/// Like `print()`, but only written for failing test cases
public func debug(_ string: String) { debugPrints.append(string) }

public func run(_ day: AnsweringFunc, _ number: Int, _ tests: [TestCase]) async {
    var testsPassing = true

    for (index, test) in tests.enumerated() {
        debugPrints.removeAll()
        let answer = day(test.input)
        if answer != test.answer {
            testsPassing = false
            if !debugPrints.isEmpty {
                print(debugPrints.joined(separator: "\n"))
            }
            print("Test Case \(index):\n Expected \(test.answer)\n But Got  \(answer)")
        }
    }

    if testsPassing {
        print("All tests passed!")
        let input = await fetchInput(num: number)
        let answer = day(input)
        print("Answer: \(answer)")
    }
}

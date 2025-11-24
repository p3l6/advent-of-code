import Foundation

func fetchInput(num: Int) async -> String {
    let archiveFile = URL(fileURLWithPath: FileManager().currentDirectoryPath).appendingPathComponent("input").appendingPathComponent("input_\(num).txt")
    if let contents = try? String(contentsOf: archiveFile, encoding: .utf8) {
        return contents
    }

    let url = URL(string: "https://adventofcode.com/\(YEAR)/day/\(num)/input")!
    print("Fetching input: \(url)")

    var request = URLRequest(url: url)
    request.addValue("github.com/p3l6/advent-of-code via swift and URLSession", forHTTPHeaderField: "User-Agent")
    request.addValue("session=\(TOKEN)", forHTTPHeaderField: "cookie")
    let (data, _) = try! await URLSession.shared.data(for: request)
    let contents = String(data: data, encoding: .utf8)!

    try! FileManager.default.createDirectory(at: archiveFile.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: archiveFile)
    return contents
}

public func run(_ day: AnsweringFunc, _ number: Int, _ tests: [TestCase]) async {
    let failingTests = tests
        .enumerated()
        .map { (i, t) in (i, t, day(Input(string: t.input))) }
        .filter { (i, t, a) in a != t.answer }

    failingTests.forEach { (i, t, a) in print("Test Case \(i):\n Expected \(t.answer)\n But Got  \(a)") }

    if failingTests.isEmpty {
        print("All tests passed!")
        let input = await fetchInput(num: number)
        let answer = day(Input(string: input))
        print("Answer: \(answer)")
    }
}

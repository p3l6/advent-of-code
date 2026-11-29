import Foundation

public struct Input: Sendable {
    public let string: String

    public init(string: String) {
        self.string = string
    }

    public var lines: [String] {
        string.split(separator: "\n").map{ String($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
    }

    /// Sets of lines grouped by blank lines
    public var lineGroups: [[String]] {
        string.split(separator: "\n\n")
            .map { group in
                group
                    .split(separator: "\n")
                    .map{ String($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
            }
    }

    public var grid: Grid<Character> {
        Grid(rows: lines.map(Array.init))
    }

    /// Comma (or specified) separated integer ranges
    public func ranges(separator: Character = ",") -> [ClosedRange<Int>] {
        string
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: separator)
            .map {
                let parts = $0.split(separator: "-")
                return Int(parts.first!)!...Int(parts.last!)!
            }
    }
}

func fetchInput(year: Int, num: Int, token: String) async -> Input {
    let archiveFile = URL(fileURLWithPath: FileManager().currentDirectoryPath).appendingPathComponent("input").appendingPathComponent("input_\(num).txt")
    if let contents = try? String(contentsOf: archiveFile, encoding: .utf8) {
        return Input(string: contents)
    }

    let url = URL(string: "https://adventofcode.com/\(year)/day/\(num)/input")!
    print("Fetching input: \(url)")

    var request = URLRequest(url: url)
    request.addValue("github.com/p3l6/advent-of-code via swift and URLSession", forHTTPHeaderField: "User-Agent")
    request.addValue("session=\(token)", forHTTPHeaderField: "cookie")
    let (data, _) = try! await URLSession.shared.data(for: request)
    let contents = String(data: data, encoding: .utf8)!

    try! FileManager.default.createDirectory(at: archiveFile.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: archiveFile)
    return Input(string: contents)
}

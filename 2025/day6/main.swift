import Foundation
import Config
import AocCore

func day(_ input: Input) -> Answer {
    let rows = input.lines.dropLast().map(\.ints)
    let ops = input.lines.last!.split(separator: " ", omittingEmptySubsequences: true)

    var overallSum = 0
    for (idx, op) in ops.enumerated() {
        overallSum += rows.reduce((op == "*" ? 1 : 0)) { partialResult, row in
            if op == "*" { partialResult * row[idx] }
            else { partialResult + row[idx] }
        }
    }

    let lines = input.string.split(separator: "\n").dropLast().map{ $0.trimmingCharacters(in: .newlines) }
    var pivot = [String](repeating: "", count: lines.first!.count)
    for l in lines {
        for (i,c) in l.enumerated() {
            pivot[i].append(c)
        }
    }
    pivot = pivot
        .map{$0.trimmingCharacters(in: .whitespaces)}
        .joined(separator: "|")
        .replacingOccurrences(of: "||", with: "\n")
        .replacingOccurrences(of: "|", with: " ")
        .split(separator: "\n")
        .map(String.init)

    var overallSum2 = 0
    for (idx, op) in ops.enumerated() {
        if op == "*" {
            overallSum2 += pivot[idx].ints.product
        } else {
            overallSum2 += pivot[idx].ints.sum
        }
    }

    return .one(overallSum).two(overallSum2)
}

await aoc.run(day, 6, [
    TestCase("""
123 328  51 64 
 45 64  387 23 
  6 98  215 314
*   +   *   +  
""", .one(4277556).two(3263827)),
])

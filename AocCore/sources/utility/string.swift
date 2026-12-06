
public extension String {
    var ints: [Int] { split(separator: " ", omittingEmptySubsequences: true).map{Int($0)!} }
    var intsByComma: [Int] { split(separator: ",", omittingEmptySubsequences: true).map{Int($0)!} }
    var intsByLine: [Int] { split(separator: "\n", omittingEmptySubsequences: true).map{Int($0)!} }
    var digits: [Int] { map { Int(String($0))! }}

    // MARK: Integer subscripting

    subscript (i: Int) -> String { return self[i ..< i + 1] }
    subscript (r: Range<Int>) -> String {
        let range = Range(uncheckedBounds: (lower: max(0, min(count, r.lowerBound)),
                                            upper: min(count, max(0, r.upperBound))))
        let start = index(startIndex, offsetBy: range.lowerBound)
        let end = index(start, offsetBy: range.upperBound - range.lowerBound)
        return String(self[start ..< end])
    }
}

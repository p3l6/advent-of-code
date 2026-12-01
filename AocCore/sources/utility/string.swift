
public extension String {
    var ints: [Int] { split(separator: " ", omittingEmptySubsequences: true).map{Int($0)!} }
    var intsByComma: [Int] { split(separator: ",", omittingEmptySubsequences: true).map{Int($0)!} }
    var intsByLine: [Int] { split(separator: "\n", omittingEmptySubsequences: true).map{Int($0)!} }
    var digits: [Int] { map { Int(String($0))! }}
}

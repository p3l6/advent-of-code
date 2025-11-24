
public extension String {
    var ints: [Int] { split(separator: " ", omittingEmptySubsequences: true).map{Int($0)!} }
}

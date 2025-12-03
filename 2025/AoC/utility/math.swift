
public extension [Int] {
    var sum: Int     { reduce(0) { (acc, x) in acc + x } }
    var product: Int { reduce(1) { (acc, x) in acc * x } }
    var set: Set<Int> { Set(self) }

    /// Returns the index of the first max, when multiple
    func indexOfMax(from start: Int = 0, to end: Int? = nil) -> Int {
        var maxIndex = start
        for i in start..<(end ?? self.endIndex) {
            if self[i] > self[maxIndex] { maxIndex = i }
        }
        return maxIndex
    }
}

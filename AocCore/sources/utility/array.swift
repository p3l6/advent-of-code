import Foundation

public extension Array {
    func pairs() -> [(Element, Element)] {
        guard count >= 2 else { return [] }

        var pairs = [(Element, Element)]()
        for x in 0 ..< count-1 {
            for y in x+1 ..< count {
                pairs.append((self[x],self[y]))
            }
        }
        
        return pairs
    }
}

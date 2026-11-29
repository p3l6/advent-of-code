import Foundation

public typealias AnsweringFunc = (@Sendable (Input) -> Answer)

public struct Answer: Equatable, CustomStringConvertible, Sendable {
    public enum Part: CustomStringConvertible, Sendable {
        case skipped
        case string(String)
        case int(Int)

        public static func ~= (lhs: Part, rhs: Part) -> Bool {
            switch (lhs, rhs) {
            case (.skipped, _), (_, .skipped): true
            case let (.string(a), .string(b)): a == b
            case let (.int(a), .int(b)): a == b
            case let (.string(a), .int(b)): a == String(b)
            case let (.int(a), .string(b)): String(a) == b
            }
        }

        public var description: String {
            switch self {
            case .skipped: "<-?->"
            case let .int(x): String(x)
            case let .string(s): s
            }
        }
    }

    public let one: Part
    public let two: Part

    private init(_ one: Part, _ two: Part) { self.one = one; self.two = two }

    public static func one(_ one: String) -> Answer { Answer(.string(one), .skipped) }
    public static func one(_ one: Int)    -> Answer { Answer(.int(one),    .skipped) }
    public static func two(_ two: String) -> Answer { Answer(.skipped,     .string(two)) }
    public static func two(_ two: Int)    -> Answer { Answer(.skipped,     .int(two)) }

    public func one(_ one: String) -> Answer { Answer(.string(one), two) }
    public func one(_ one: Int)    -> Answer { Answer(.int(one),    two) }
    public func two(_ two: String) -> Answer { Answer(one,          .string(two)) }
    public func two(_ two: Int)    -> Answer { Answer(one,          .int(two)) }

    public var description: String {
        return "| \(one) | \(two) |"
    }

    public static func == (lhs: Answer, rhs: Answer) -> Bool {
        lhs.one ~= rhs.one && lhs.two ~= rhs.two
    }
}

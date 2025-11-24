
public struct TestCase: Sendable {
    public let input: String
    public let answer: Answer

    public init(_ input: String, _ answer: Answer) {
        self.input = input
        self.answer = answer
    }
}

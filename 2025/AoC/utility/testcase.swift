
public struct TestCase: Sendable {
    public let input: Input
    public let answer: Answer

    public init(_ input: String, _ answer: Answer) {
        self.input = Input(string: input)
        self.answer = answer
    }
}

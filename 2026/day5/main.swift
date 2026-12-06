import Foundation
import Config
import AocCore


enum Button {
    case append(Int) // [A]
    case mult(Int) // [*A]
    case div(Int) // [/A]
    case replace(String, String) // [A->B]
    case oct // [oct]
    case bksp // [bksp]

    func perform(on state: MicrowaveState) -> MicrowaveState {
        switch self {
        case let .append(val):
            return MicrowaveState(value: state.value * 10 + val)
        case let .mult(val):
            return MicrowaveState(value: state.value * val)
        case let .div(val):
            return MicrowaveState(value: state.value / val)
        case let .replace(prev, next):
            let newValue = state.string.replacingOccurrences(of: prev, with: next)
            return MicrowaveState(value: Int(newValue)!)
        case .oct:
            return MicrowaveState(value: Int(String(state.value, radix: 8))!)
        case .bksp:
            return MicrowaveState(value: state.value / 10)
        }
    }
}


class Microwave {
    let buttons: [Button]
    init(buttons: [Button]) {
        self.buttons = buttons
    }

    func nextStates(from state: MicrowaveState) -> Set<MicrowaveState> {
        // states cannot exceed 9999 (works for part 1 too)
        Set(buttons
            .map{ $0.perform(on: state) }
            .filter{ $0.value < 10_000 }
        )
    }
}

struct MicrowaveState: Hashable {
    let value: Int
    var string: String { String(value) }
}

func day(_ input: Input) -> Answer {
    let buttons: [Button] = input.string
        .split(separator: " ")
        .map { String($0) }
        .map { str in
            // The parameters are all single digits

            if str == "[oct]" {
                return .oct
            } else if str == "[bksp]" {
                return .bksp
            } else if str.contains("*") {
                return .mult(Int(str[2])!)
            } else if str.contains("/") {
                return .div(Int(str[2])!)
            } else if str.contains("->") {
                return .replace(str[1], str[4])
            } else if str[0] == "[" && str[2] == "]" {
                return .append(Int(str[1])!)
            }

            print("Error: Un-parsable button: \(str)")
            return  .oct
        }

    let microwave = Microwave(buttons: buttons)
    var states = Set([MicrowaveState(value: 0)])

    for _ in 0..<3 {
        // do it for all in states, then union
        var newStates = Set<MicrowaveState>()
        for state in states {
            newStates.formUnion(microwave.nextStates(from: state))
        }
        states = newStates
    }

    var statesToExplore = states
    var allPossibleStates = states

    while !statesToExplore.isEmpty {
        let state = statesToExplore.popFirst()!
        let newStates = microwave
            .nextStates(from: state)
            .subtracting(allPossibleStates)

        if !newStates.isEmpty {
            statesToExplore.formUnion(newStates)
            allPossibleStates.formUnion(newStates)
        }
    }

    return .one(states.map(\.value).sum)
        .two(allPossibleStates.map(\.value).sum)
}

await aoc.run(day, 5, [
    TestCase("""
[9] [*9] [/2] [1->9] [oct] [bksp]
""", .one(4268).two(35332647)),
])

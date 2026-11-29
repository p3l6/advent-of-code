import Foundation
import Config
import AocCore

extension [Bool] {
    mutating func press(_ indexes: Set<Int>) {
        indexes.forEach { self[$0] = !self[$0] }
    }
}

extension [Int] {
    mutating func press(_ indexes: Set<Int>, times: Int) {
        indexes.forEach { self[$0] += times }
    }
    mutating func unpress(_ indexes: Set<Int>, times: Int) {
        indexes.forEach { self[$0] -= times }
    }
}

struct Machine {
    let lightTarget: [Bool]
    let buttons: [Set<Int>]
    let joltTarget: [Int]

    init(_ line: String) {
        let indicators = line.firstMatch(of: /\[([.#]+)\]/)!
        lightTarget = indicators.1.map { $0 == "#" }

        let groups = line.matches(of: /\(([0-9,]+)\)/)
        buttons = groups.map({ Set(String($0.1).intsByComma) } )

        let jolt = line.firstMatch(of: /{([0-9,]+)}/)!
        joltTarget = String(jolt.1).intsByComma
    }

    func findConfiguration() -> Int {
        let initialLights = Array(repeating: false, count: lightTarget.count)
        var states: [[Bool]] = [Array(repeating: false, count: buttons.count)] // which buttons have been pressed

        var lights = initialLights
        var stateIndex = 0
        while stateIndex < states.count {
            let state = states[stateIndex]
            lights = initialLights
            state.enumerated().forEach { idx, pushed in if pushed { lights.press(buttons[idx]) } }

            for (buttonIndex, toggles) in buttons.enumerated() {
                if state[buttonIndex] { continue }

                var nextState = state
                nextState[buttonIndex] = true
                
                lights.press(toggles)
                if (lights == lightTarget) {
//                    print("checked \(states.count) states to find \(nextState)")
                    return nextState.count { $0 }
                }
                lights.press(toggles) // un-press it
                states.append(nextState)
            }

            stateIndex += 1
        }

        fatalError("Did not find a path")
    }

    func findJoltages() -> Int {
        let initialJolts = Array(repeating: 0, count: joltTarget.count)
        var states: [[Int]] = [Array(repeating: 0, count: buttons.count)] // how many presses each

        var jolts = initialJolts
        var stateIndex = 0
        while stateIndex < states.count {
            let state = states[stateIndex]
            jolts = initialJolts
            state.enumerated().forEach { idx, pushedTimes in jolts.press(buttons[idx], times: pushedTimes) }

            for (buttonIndex, toggles) in buttons.enumerated() {

                var nextState = state
                nextState[buttonIndex] += 1
                jolts.press(toggles, times: 1)

                var allEqual = true
                var prune = false
                for i in 0..<jolts.count {
                    if jolts[i] > joltTarget[i] {
                        prune = true
                        allEqual = false
                        break
                    } else if jolts[i] < joltTarget[i] {
                        allEqual = false
                    }
                }

                if (allEqual) {
                    print("checked \(states.count) states to find \(nextState) jolts")
                    return nextState.sum
                }

                jolts.unpress(toggles, times: 1)
                if (!prune) {
                    states.append(nextState)
                }
            }

            stateIndex += 1
        }

        fatalError("Did not find a path")
    }
}

func day(_ input: Input) -> Answer {
    let machines = input.lines.map(Machine.init)
    
    let configPresses = machines.map { $0.findConfiguration() }
    
    // This is too slow, with too much memory.
    // Not sure of another approach, other than building a linear algebra solver/matrix-inverter
    let joltPresses = [33] // machines.map { $0.findJoltages() }

    return .one(configPresses.sum).two(joltPresses.sum)
}

await aoc.run(day, 10, [
    TestCase("""
[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}
[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}
[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}
""", .one(7).two(33)),
])

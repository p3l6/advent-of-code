import Foundation
import Config
import AocCore

func pathFinding(_ devices: [String: [String]], start: String, end: String) -> Int {
    guard devices[start] != nil else { return 0 }
    guard devices[end] != nil || end == "out" else { return 0 }
    var pathsFrom = [end: 1]
    var visits = [start]

    if end != "out" { pathsFrom["out"] = 0 }

    while !visits.isEmpty {
        let node = visits.last!
        let childs = devices[node]!

        let subPaths = childs.compactMap{ pathsFrom[$0] }
        if subPaths.count == childs.count {
            debug("visited \(node) with \(subPaths)")
            pathsFrom[node] = subPaths.sum
            visits.removeLast()
            continue
        }

        for child in childs {
            if pathsFrom[child] == nil {
                visits.append(child)
            }
        }
    }
    return pathsFrom[start]!
}

func day(_ input: Input) -> Answer {
    let devices: [String: [String]] = input.lines.reduce(into: [:]) { dict, line in
        let parts = line.split(separator: ":").map(String.init)
        dict[parts[0]] = parts[1].split(separator: " ").map(String.init)
    }

    let you_out = pathFinding(devices, start: "you", end: "out")
    let svr_fft = pathFinding(devices, start: "svr", end: "fft")
    let svr_dac = pathFinding(devices, start: "svr", end: "dac")
    let dac_fft = pathFinding(devices, start: "dac", end: "fft")
    let fft_dac = pathFinding(devices, start: "fft", end: "dac")
    let fft_out = pathFinding(devices, start: "fft", end: "out")
    let dac_out = pathFinding(devices, start: "dac", end: "out")

    return .one(you_out)
        .two((svr_fft * fft_dac * dac_out) +
        svr_dac * dac_fft * fft_out)
}

await aoc.run(day, 11, [
    TestCase("""
aaa: you hhh
you: bbb ccc
bbb: ddd eee
ccc: ddd eee fff
ddd: ggg
eee: out
fff: out
ggg: out
hhh: ccc fff iii
iii: out
""", .one(5)),
    TestCase("""
svr: aaa bbb
aaa: fft
fft: ccc
bbb: tty
tty: ccc
ccc: ddd eee
ddd: hub
hub: fff
eee: dac
dac: fff
fff: ggg hhh
ggg: out
hhh: out
""", .two(2))
])

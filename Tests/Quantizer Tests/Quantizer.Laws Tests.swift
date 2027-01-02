import Quantizer
import Quantizer_Test_Support
import Testing

private enum Cent: Quantizable {
    static var quantum: Double { 0.01 }
}

private enum Nothing: Quantizable {
    static var quantum: Double { 0 }
}

@Suite
struct `Quantizer.Laws Tests` {
    @Test
    func `a positive quantum makes a grid`() {
        #expect(Quantizer.Laws.grid(Cent.self, over: [0, 0.005, -1.234, 99.999, 1_000_000.015]))
    }

    @Test
    func `a quantum of zero makes no grid`() {
        #expect(!Quantizer.Laws.grid(Nothing.self, over: [1]))
    }

    @Test(arguments: [0.01, 0.1, 0.25, 1, 3])
    func `a value on the grid is a fixed point under every rounding`(quantum: Double) {
        let samples = (-2_000...2_000).flatMap { tick in
            let value = Double(tick) * quantum
            return [value.nextDown, value, value.nextUp, value + quantum / 3]
        }
        #expect(Quantizer<Double>.Laws.fixed(quantum: quantum, over: samples))
    }

    @Test(arguments: [0.01, 0.1, 0.25, 1, 3])
    func `the value at a tick gives that tick back under every rounding`(quantum: Double) {
        #expect(Quantizer<Double>.Laws.ticks(quantum: quantum, over: -2_000...2_000))
    }
}

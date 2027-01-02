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
}

import Quantizer
import Testing

enum `Quantizer Tests` {}

extension `Quantizer Tests` {
    @Suite struct `Quantizer maps values onto a uniform grid` {
        @Test func `Grid rounding follows its policy and storage is explicit`() throws {
            let grid = try Quantizer<Double>(quantum: 0.25)
            #expect(try grid(0.375) == 0.5)
            #expect(try grid(-0.375) == -0.5)
            #expect(try grid(-0.0).sign == .minus)
            #expect(try grid.ticks(for: 1, as: Int8.self) == 4)
            #expect(try grid.value(at: 4) == 1)
            #expect(try Quantizer<Double>(quantum: 1, rounding: .even)(2.5) == 2)
        }

        @Test func `A value on the grid stays on its tick under every directed rounding`() throws {
            for rounding in [Rounding.down, .up, .zero, .away, .odd, .exact] {
                let grid = try Quantizer<Double>(quantum: 0.01, rounding: rounding)
                for tick in -100_000...100_000 {
                    let value = try grid.value(at: tick)
                    #expect(try grid(value) == value)
                    #expect(try grid.ticks(for: value, as: Int.self) == tick)
                }
            }
        }

        @Test func `A value beside the grid rounds to the tick on its side`() throws {
            let down = try Quantizer<Double>(quantum: 0.01, rounding: .down)
            let up = try Quantizer<Double>(quantum: 0.01, rounding: .up)
            for tick in 1...10_000 {
                let value = try down.value(at: tick)
                #expect(try down.ticks(for: value.nextDown, as: Int.self) == tick - 1)
                #expect(try up.ticks(for: value.nextUp, as: Int.self) == tick + 1)
            }
            #expect(try down.coordinate(for: -0.001) == -1)
            #expect(try up.coordinate(for: -0.001).sign == .minus)
        }

        @Test func `A tick whose value cannot give it back is inexact`() throws {
            let unit = try Quantizer<Double>(quantum: 1)
            #expect(throws: Quantizer<Double>.Error.inexact) { try unit.value(at: (1 << 53) + 1) }
            #expect(try unit.value(at: 1 << 60) == 0x1p60)
            let odd = try Quantizer<Double>(quantum: 1.5)
            var collapsed = 0
            for tick in ((1 << 53) - 100)...(1 << 53) {
                do throws(Quantizer<Double>.Error) {
                    let value = try odd.value(at: tick)
                    #expect(try odd.ticks(for: value, as: Int.self) == tick)
                } catch {
                    #expect(error == .inexact)
                    collapsed += 1
                }
            }
            #expect(collapsed > 0)
        }

        @Test func `Quantization has no implicit Int64 boundary`() throws {
            let grid = try Quantizer<Double>(quantum: 1)
            #expect(try grid(0x1p80) == 0x1p80)
            #expect(throws: Quantizer<Double>.Error.outOfRange) { try grid.ticks(for: 0x1p80, as: Int64.self) }
            #expect(try grid.ticks(for: 0x1p80, as: UInt128.self) == UInt128(1) << 80)
        }

        @Test func `Invalid inputs and unrepresentable results report errors`() throws {
            for quantum in [0.0, -1.0, .nan, .infinity] {
                #expect(throws: Quantizer<Double>.Error.invalidQuantum) { try Quantizer(quantum: quantum) }
            }
            let grid = try Quantizer<Double>(quantum: 0.25, rounding: .exact)
            #expect(throws: Quantizer<Double>.Error.inexact) { try grid(0.3) }
            #expect(throws: Quantizer<Double>.Error.nonfinite) { try grid(.nan) }
            #expect(throws: Quantizer<Double>.Error.outOfRange) { try grid(.greatestFiniteMagnitude) }
            let coarse = try Quantizer<Double>(quantum: .greatestFiniteMagnitude, rounding: .up)
            #expect(throws: Quantizer<Double>.Error.outOfRange) { try coarse.value(at: 2) }
        }

        @Test func `Any FloatingPoint scalar quantizes, not only binary ones`() throws {
            func snap<Scalar: FloatingPoint>(_ value: Scalar, to quantum: Scalar, rounding: Rounding) throws -> Scalar {
                try Quantizer(quantum: quantum, rounding: rounding)(value)
            }
            #expect(try snap(1_555.33, to: 1, rounding: .up) == 1_556)
            #expect(try snap(Float(9_237.64), to: 1, rounding: .down) == 9_237)
        }
    }
}

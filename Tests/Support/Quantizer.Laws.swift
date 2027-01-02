public import Quantizer

extension Quantizer where Scalar: BinaryFloatingPoint {
    public enum Laws {}
}

extension Quantizer.Laws {
    public static func grid<Value: Quantizable>(_: Value.Type, over samples: [Scalar]) -> Bool where Value.Scalar == Scalar {
        let quantum = Value.quantum
        guard quantum.isFinite, quantum > 0 else { return false }
        return samples.allSatisfy { sample in
            do throws(Quantizer<Scalar>.Error) {
                let nearest = try Value.quantize(sample)
                guard (nearest - sample).magnitude <= quantum / 2 + sample.ulp * 2 else { return false }
                return try Value.quantize(nearest) == nearest
            } catch {
                return false
            }
        }
    }
}

extension Quantizer.Laws {
    public static func fixed(quantum: Scalar, over samples: [Scalar]) -> Bool {
        roundings.allSatisfy { rounding in
            do throws(Quantizer<Scalar>.Error) {
                let grid = try Quantizer(quantum: quantum, rounding: rounding)
                for sample in samples {
                    do throws(Quantizer<Scalar>.Error) {
                        let once = try grid(sample)
                        guard try grid(once) == once else { return false }
                    } catch .inexact where rounding == .exact {
                        continue
                    }
                }
                return true
            } catch {
                return false
            }
        }
    }

    public static func ticks(quantum: Scalar, over ticks: some Swift.Sequence<Int64>) -> Bool {
        roundings.allSatisfy { rounding in
            do throws(Quantizer<Scalar>.Error) {
                let grid = try Quantizer(quantum: quantum, rounding: rounding)
                for tick in ticks {
                    let value = try grid.value(at: tick)
                    guard try grid(value) == value, try grid.ticks(for: value, as: Int64.self) == tick else { return false }
                }
                return true
            } catch {
                return false
            }
        }
    }

    private static var roundings: [Rounding] {
        Rounding.Direction.allCases.map(Rounding.direction)
            + Rounding.Nearest.allCases.map(Rounding.nearest)
            + [.odd, .exact]
    }
}

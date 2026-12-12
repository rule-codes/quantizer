#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Quantizer
    import Testing

    enum Millimeter: Quantizable {
        static var quantum: Double { 0.001 }
    }

    extension Allocations {
        static let quantizer = try! Quantizer<Double>(quantum: 0.25)

        @Test
        func `Quantizable quantize by hand`() {
            Self.record("Quantizable.quantize(_:)", expected: 0) {
                Benchmark.consume(try? Millimeter.quantize(1.2345))
            }
        }

        @Test
        func `Quantizable quantum by hand`() {
            Self.record("Quantizable.quantum(as:)", expected: 0) {
                Benchmark.consume(Millimeter.quantum(as: Float.self))
            }
        }

        @Test
        func `Quantizer callAsFunction by hand`() {
            Self.record("Quantizer.callAsFunction(_:)", expected: 0) {
                Benchmark.consume(try? Self.quantizer(1.3))
            }
        }

        @Test
        func `Quantizer coordinate by hand`() {
            Self.record("Quantizer.coordinate(for:)", expected: 0) {
                Benchmark.consume(try? Self.quantizer.coordinate(for: 1.3))
            }
        }

        @Test
        func `Quantizer ticks by hand`() {
            Self.record("Quantizer.ticks(for:as:)", expected: 0) {
                Benchmark.consume(try? Self.quantizer.ticks(for: 1.3, as: Int.self))
            }
        }

        @Test
        func `Quantizer value by hand`() {
            Self.record("Quantizer.value(at:)", expected: 0) {
                Benchmark.consume(try? Self.quantizer.value(at: 5))
            }
        }
    }
#endif

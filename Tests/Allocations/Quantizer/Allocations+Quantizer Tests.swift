#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Quantizer
    import Testing

    enum Millimeter: Quantizable {
        static var quantum: Double { 0.001 }
    }

    extension Allocations {
        static let quantizer: Quantizer<Double> = {
            do { return try Quantizer<Double>(quantum: 0.25) } catch { preconditionFailure("a quantum of 0.25 is valid") }
        }()

        @Test
        func `Quantizable quantize by hand`() {
            Self.record("Quantizable.quantize(_:)", expected: 0) {
                do { Benchmark.consume(try Millimeter.quantize(1.2345)) } catch {}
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
                do { Benchmark.consume(try Self.quantizer(1.3)) } catch {}
            }
        }

        @Test
        func `Quantizer coordinate by hand`() {
            Self.record("Quantizer.coordinate(for:)", expected: 0) {
                do { Benchmark.consume(try Self.quantizer.coordinate(for: 1.3)) } catch {}
            }
        }

        @Test
        func `Quantizer ticks by hand`() {
            Self.record("Quantizer.ticks(for:as:)", expected: 0) {
                do { Benchmark.consume(try Self.quantizer.ticks(for: 1.3, as: Int.self)) } catch {}
            }
        }

        @Test
        func `Quantizer value by hand`() {
            Self.record("Quantizer.value(at:)", expected: 0) {
                do { Benchmark.consume(try Self.quantizer.value(at: 5)) } catch {}
            }
        }
    }
#endif

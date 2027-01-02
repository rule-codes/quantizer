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

public import Rounding

public struct Quantizer<Scalar: FloatingPoint> {
    public let quantum: Scalar
    public let rounding: Rounding

    public init(quantum: Scalar, rounding: Rounding = .nearest(.away)) throws(Error) {
        guard quantum.isFinite, quantum > 0 else { throw .invalidQuantum }
        self.quantum = quantum
        self.rounding = rounding
    }
}

extension Quantizer {
    public func coordinate(for value: Scalar) throws(Error) -> Scalar {
        guard value.isFinite else { throw .nonfinite }
        let quotient = value / quantum
        guard quotient.isFinite else { throw .outOfRange }
        if let tick = tick(at: value, near: quotient) { return tick }
        do {
            switch rounding {
            case .exact:
                throw Error.inexact

            case .nearest:
                return try rounding(quotient)

            case .direction, .odd:
                return try coordinate(for: value, between: quotient)
            }
        } catch { throw .inexact }
    }

    public func callAsFunction(_ value: Scalar) throws(Error) -> Scalar {
        let result = try coordinate(for: value) * quantum
        guard result.isFinite else { throw .outOfRange }
        return result
    }

    public func value<T: BinaryInteger>(at ticks: T) throws(Error) -> Scalar {
        guard Scalar(ticks).isFinite else { throw .outOfRange }
        guard let coordinate = Scalar(exactly: ticks) else { throw .inexact }
        let value = coordinate * quantum
        guard value.isFinite else { throw .outOfRange }
        guard tick(at: value, near: value / quantum) == coordinate else { throw .inexact }
        return value
    }
}

extension Quantizer {
    private func tick(at value: Scalar, near quotient: Scalar) -> Scalar? {
        let candidate = quotient.rounded()
        if candidate * quantum == value { return candidate }
        let lower = tick(before: candidate)
        if lower * quantum == value { return lower }
        let upper = tick(after: candidate)
        if upper * quantum == value { return upper }
        return nil
    }

    private func coordinate(for value: Scalar, between quotient: Scalar) throws(Rounding.Error) -> Scalar {
        var lower = quotient.rounded(.down)
        if lower * quantum > value {
            lower = tick(before: lower)
        } else if tick(after: lower) * quantum <= value {
            lower = tick(after: lower)
        }
        let upper = tick(after: lower)
        let (inner, outer) = value.sign == .minus ? (upper, lower) : (lower, upper)
        let increments = try rounding.increments(
            sign: value.sign,
            parity: inner.truncatingRemainder(dividingBy: 2) == 0 ? .even : .odd,
            fraction: .less
        )
        let result = increments ? outer : inner
        return result == 0 ? Scalar(signOf: value, magnitudeOf: 0) : result
    }

    private func tick(before tick: Scalar) -> Scalar { Swift.min(tick - 1, tick.nextDown) }

    private func tick(after tick: Scalar) -> Scalar { Swift.max(tick + 1, tick.nextUp) }
}

extension Quantizer where Scalar: BinaryFloatingPoint {
    public func ticks<T: FixedWidthInteger>(for value: Scalar, as: T.Type) throws(Error) -> T {
        guard let ticks = T(exactly: try coordinate(for: value)) else { throw .outOfRange }
        return ticks
    }
}

extension Quantizer: Swift::Sendable where Scalar: Swift::Sendable {}

extension Quantizer: Swift::Equatable {}

extension Quantizer: Swift.Hashable where Scalar: Swift.Hashable {}

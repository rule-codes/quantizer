extension Quantizer {

    public enum Error: Swift::Error, Equatable {
        case invalidQuantum
        case nonfinite
        case outOfRange
        case inexact
    }
}

# quantizer

Use this package when a floating-point value must snap to a uniform grid of step quantum (prices in cents, coordinates on a pixel grid, durations in ticks), or be stored as an integer count of grid steps and recovered from it.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/quantizer", branch: "main")`
- `.product(name: "Quantizer", package: "quantizer")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Quantizer` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Quantizer

- `Quantizable` (protocol)
- `Quantizer` (struct)
- `Quantizer.Error` (enum)

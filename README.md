# random

Use this package when you need to name a source of random bytes without depending on any particular platform: accept or conform to Random.Generator, and report its failures as Random.Error.

Class: atom.

## Products

- `Random` (library)
- `Random Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Random

- `Random` (enum)
- `Random.Error` (enum)
- `Random.Generator` (protocol)

## Laws

- `Random.Laws.code(_:)`
- `Random.Laws.equality(_:_:)`
- `Random.Laws.fresh(_:)`
- `Random.Laws.stream(_:)`

# random

Use this package when you need to name a source of random bytes without depending on any particular platform: accept or conform to Random.Generator, and report its failures as Random.Error.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/random", branch: "main")`
- `.product(name: "Random", package: "random")`
- `.product(name: "Random Dependency", package: "random")`, which needs `traits: ["Dependency"]` on the `.package` line
- `.product(name: "Random Sample", package: "random")`, which needs `traits: ["Sample"]` on the `.package` line
- `.product(name: "Random Test Support", package: "random")`

## Products

- `Random` (library)
- `Random Dependency` (library)
- `Random Sample` (library)
- `Random Test Support` (library)

## Traits

- `Dependency`
- `Sample`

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

### Random_Dependency

- `Random.Shared` (class)
- `Random.Shared.Seeded` (struct)
- `Random.Shared.System` (struct)

### Random_Sample

- `Random.Arrangement` (enum)

### Random_Test_Support

- `Random.Laws` (enum)
- `Random.Laws.Mixer` (struct)

## Laws

- `Random.Laws.code(_:)`
- `Random.Laws.equality(_:_:)`
- `Random.Laws.fresh(_:)`
- `Random.Laws.stream(_:)`

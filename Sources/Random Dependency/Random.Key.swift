#if Dependency
    import Dependency
    import Random

    extension Random {
        internal enum Key: Dependency.Key {
        }
    }

    extension Random.Key {
        typealias Value = Random.Shared

        static var liveValue: Random.Shared { Random.Shared.live }

        static var testValue: Random.Shared { Random.Shared(Random.Shared.Seeded(seed: 0)) }

        static var previewValue: Random.Shared { Random.Shared(Random.Shared.Seeded(seed: 0)) }
    }

    extension Random.Shared {
        fileprivate static let live = Random.Shared(Random.Shared.System())
    }
#endif

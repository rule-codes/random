#if Dependency
    import Lock
    public import Random

    extension Random {

        public final class Shared: Sendable {
            // swift-linter:disable:next lock without reason
            // REASON: the generator is mutable state that every task shares; a generator's `fill` mutates it, so each call needs exclusive access, and no actor can serve a synchronous `fill`.
            let storage: Lock<any Random.Generator>

            public init(_ generator: some Random.Generator) {
                storage = Lock(generator)
            }
        }
    }

    extension Random.Shared: Random.Generator {

        public func fill(_ bytes: inout MutableRawSpan) throws(Random.Error) {
            try storage.withLock { (generator: inout any Random.Generator) throws(Random.Error) in
                try generator.fill(&bytes)
            }
        }
    }
#endif

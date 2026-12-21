#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Dependency
    import Random
    import Random_Dependency
    import Testing

    extension Allocations {
        @Test
        func `Random.Shared.System fills bytes`() {
            var source = Random.Shared.System()
            var storage = [UInt8](repeating: 0, count: 16)
            var failure: Random.Error?
            Self.record("Random.Shared.System.fill(_:)", expected: 0) {
                var span = storage.mutableSpan
                var bytes = span.mutableBytes
                do throws(Random.Error) { try source.fill(&bytes) } catch { failure = error }
            }
            #expect(failure == nil)
            Benchmark.consume(storage)
        }

        @Test
        func `Random.Shared.Seeded fills bytes`() {
            var source = Random.Shared.Seeded(seed: 7)
            var storage = [UInt8](repeating: 0, count: 16)
            var failure: Random.Error?
            Self.record("Random.Shared.Seeded.fill(_:)", expected: 0) {
                var span = storage.mutableSpan
                var bytes = span.mutableBytes
                do throws(Random.Error) { try source.fill(&bytes) } catch { failure = error }
            }
            #expect(failure == nil)
            Benchmark.consume(storage)
        }

        @Test
        func `Random.Shared fills bytes from its generator`() {
            let shared = Random.Shared(Random.Shared.Seeded(seed: 7))
            var storage = [UInt8](repeating: 0, count: 16)
            var failure: Random.Error?
            Self.record("Random.Shared.fill(_:)", expected: 0) {
                var span = storage.mutableSpan
                var bytes = span.mutableBytes
                do throws(Random.Error) { try shared.fill(&bytes) } catch { failure = error }
            }
            #expect(failure == nil)
            Benchmark.consume(storage)
        }

        @Test
        func `Random.Shared.init(_:) makes one instance`() {
            Self.record("Random.Shared.init(_:)", expected: 1) {
                Benchmark.consume(Random.Shared(Random.Shared.Seeded(seed: 7)))
            }
        }

        @Test
        func `Dependency.Values.random keeps a set generator`() {
            var values = __Dependency.Values()
            let shared = Random.Shared(Random.Shared.Seeded(seed: 7))
            // CEILING: the values keep a key's value in a box, as Dependency.Values.subscript(_: K.Type) does.
            Self.record("Dependency.Values.random", expected: 1) {
                values.random = shared
                Benchmark.consume(values.random)
            }
        }
    }
#endif

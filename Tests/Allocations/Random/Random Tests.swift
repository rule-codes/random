#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Random
    import Testing

    extension Allocations {
        @Test
        func `Random.System fills bytes`() {
            var source = Random.System()
            var storage = [UInt8](repeating: 0, count: 16)
            Self.record("Random.System.fill(_:)", expected: 0) {
                var span = storage.mutableSpan
                var bytes = span.mutableBytes
                source.fill(&bytes)
            }
            Benchmark.consume(storage)
        }
    }
#endif

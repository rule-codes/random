#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Random
    import Random_Sample
    import Testing

    private struct Counter: Random.Generator {
        var state: UInt8 = 0

        mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error) {
            for offset in bytes.byteOffsets {
                state &+= 97
                bytes.storeBytes(of: state, toByteOffset: offset, as: UInt8.self)
            }
        }
    }

    extension Allocations {
        @Test
        func `Collection.sample draws from a collection`() {
            var generator = Counter()
            let numbers = 0..<100
            var drawn = 0
            // CEILING: the set of drawn offsets, its sorted copy and the returned array each need storage.
            Self.record("Swift.Collection.sample(_:_:using:)", expected: 3) {
                do throws(Random.Error) {
                    let sample = try numbers.sample(10, using: &generator)
                    drawn = sample.count
                    Benchmark.consume(sample)
                } catch {}
            }
            #expect(drawn == 10)
        }

        @Test
        func `Sequence.sample draws from a sequence that is no collection`() {
            var generator = Counter()
            let numbers = stride(from: 0, to: 100, by: 1)
            var drawn = 0
            // CEILING: the reservoir holds each element with its position, and the returned array holds the elements.
            Self.record("Swift.Sequence.sample(_:_:using:)", expected: 2) {
                do throws(Random.Error) {
                    let sample = try numbers.sample(10, using: &generator)
                    drawn = sample.count
                    Benchmark.consume(sample)
                } catch {}
            }
            #expect(drawn == 10)
        }
    }
#endif

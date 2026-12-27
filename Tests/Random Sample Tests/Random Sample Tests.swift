#if Sample
    import Random_Sample
    import Random_Test_Support
    import Testing

    extension Random {
        @Suite
        struct `Sample Tests` {}
    }

    extension Random.`Sample Tests` {

        struct Failing: Random.Generator {
            mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error) {
                throw .entropyNotReady
            }
        }

        struct Scripted: Random.Generator {
            var words: [UInt64]

            mutating func fill(_ bytes: inout MutableRawSpan) {
                let word = words.removeFirst()
                for offset in bytes.byteOffsets {
                    bytes.storeBytes(of: UInt8(truncatingIfNeeded: word >> (8 * offset)), toByteOffset: offset, as: UInt8.self)
                }
            }
        }

        static func single(_ count: Int) -> AnyIterator<Int> {
            var next = 0
            return AnyIterator {
                guard next < count else { return nil }
                defer { next += 1 }
                return next
            }
        }

        @Test(arguments: [0, 1, 7, 99, 100, 101] as [UInt])
        func `A collection gives exactly the asked number of its elements`(count: UInt) throws {
            var generator = Random.Seeded(seed: 1)
            let sample = try (0..<100).sample(Cardinal(count), using: &generator)
            #expect(sample.count == Swift.min(Int(count), 100))
            #expect(Set(sample).count == sample.count)
            #expect(sample.allSatisfy { (0..<100).contains($0) })
        }

        @Test(arguments: [0, 1, 7, 99, 100, 101] as [UInt])
        func `A sequence gives exactly the asked number of its elements`(count: UInt) throws {
            var generator = Random.Seeded(seed: 1)
            let sample = try Self.single(100).sample(Cardinal(count), using: &generator)
            #expect(sample.count == Swift.min(Int(count), 100))
            #expect(Set(sample).count == sample.count)
            #expect(sample.allSatisfy { (0..<100).contains($0) })
        }

        @Test
        func `A count above the elements gives every element`() throws {
            var generator = Random.Seeded(seed: 2)
            #expect(try [3, 1, 2].sample(.max, using: &generator) == [3, 1, 2])
            #expect(try Self.single(4).sample(.max, using: &generator) == [0, 1, 2, 3])
        }

        @Test
        func `A gap longer than any sequence keeps what was drawn before it`() throws {
            var generator = Scripted(words: [0, .max, 0, 0, 0])
            let sample = try Self.single(1_000).sample(1, using: &generator)
            #expect(generator.words.isEmpty)
            #expect(sample.count == 1)
            #expect(sample.allSatisfy { (1...2).contains($0) })
        }

        @Test
        func `Taking none or all of a collection draws nothing`() throws {
            var generator = Failing()
            #expect(try [3, 1, 2].sample(0, using: &generator) == [])
            #expect(try [3, 1, 2].sample(3, using: &generator) == [3, 1, 2])
            #expect(try [Int]().sample(1, using: &generator) == [])
        }

        @Test(arguments: [0, 3, 42] as [UInt64])
        func `The preserved arrangement keeps the original order`(seed: UInt64) throws {
            var generator = Random.Seeded(seed: seed)
            let letters = "abcdefghijklmnopqrstuvwxyz"
            let chosen = try letters.sample(9, .preserved, using: &generator)
            #expect(chosen.count == 9)
            #expect(chosen == chosen.sorted())
            let streamed = try Self.single(1_000).sample(20, .preserved, using: &generator)
            #expect(streamed.count == 20)
            #expect(streamed == streamed.sorted())
        }

        @Test
        func `The same seed gives the same sample`() throws {
            var first = Random.Seeded(seed: 5)
            var second = Random.Seeded(seed: 5)
            #expect(try (0..<500).sample(10, using: &first) == (0..<500).sample(10, using: &second))
            #expect(
                try Self.single(500).sample(10, using: &first)
                    == Self.single(500).sample(10, using: &second)
            )
        }

        @Test
        func `A failing generator throws its error`() {
            var generator = Failing()
            #expect(throws: Random.Error.entropyNotReady) {
                try [1, 2, 3].sample(1, using: &generator)
            }
            #expect(throws: Random.Error.entropyNotReady) {
                try Self.single(3).sample(1, using: &generator)
            }
        }

        @Test
        func `Each pair of five is drawn within 150 of 1000 times in 10000`() throws {
            var generator = Random.Seeded(seed: 11)
            var indexed: [Set<Int>: Int] = [:]
            var streamed: [Set<Int>: Int] = [:]
            for _ in 0..<10_000 {
                indexed[Set(try (0..<5).sample(2, using: &generator)), default: 0] += 1
                streamed[Set(try Self.single(5).sample(2, using: &generator)), default: 0] += 1
            }
            for counts in [indexed, streamed] {
                #expect(counts.count == 10)
                #expect(counts.values.allSatisfy { abs($0 - 1_000) <= 150 })
            }
        }

        @Test
        func `Each of 200 streamed elements is kept within 150 of 1000 times in 20000`() throws {
            var generator = Random.Seeded(seed: 13)
            var counts = [Int](repeating: 0, count: 200)
            for _ in 0..<20_000 {
                for element in try Self.single(200).sample(10, using: &generator) {
                    counts[element] += 1
                }
            }
            #expect(counts.allSatisfy { abs($0 - 1_000) <= 150 })
        }
    }
#endif

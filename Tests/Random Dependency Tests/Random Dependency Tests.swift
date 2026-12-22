#if Dependency
    import Dependency_Test_Support
    import Random_Dependency
    import Random_Test_Support
    import Testing

    extension Random {
        @Suite(.dependencies)
        struct `Dependency Tests` {}
    }

    extension Random.`Dependency Tests` {

        @Test
        func `The test value is deterministic`() throws {
            @Dependency(\.random) var random
            var seeded = Random.Shared.Seeded(seed: 0)
            let expected = try Self.bytes(16, from: &seeded)
            var shared = random
            #expect(try Self.bytes(16, from: &shared) == expected)
        }

        static func bytes(
            _ count: Int,
            from generator: inout some Random.Generator
        ) throws(Random
            .Error) -> [UInt8]
        {
            var result = [UInt8](repeating: 0, count: count)
            var failure: Random.Error?
            result.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) in
                var span = unsafe MutableRawSpan(_unsafeBytes: buffer)
                do throws(Random.Error) { try generator.fill(&span) } catch { failure = error }
            }
            if let failure { throw failure }
            return result
        }

        @Test
        func `A value set for the key is the one read`() throws {
            var seeded = Random.Shared.Seeded(seed: 7)
            let expected = try Self.bytes(16, from: &seeded)
            var shared = withDependencies {
                $0.random = Random.Shared(Random.Shared.Seeded(seed: 7))
            } operation: {
                Dependency(\.random).wrappedValue
            }
            #expect(try Self.bytes(16, from: &shared) == expected)
        }

        @Test
        func `The preview value is deterministic`() throws {
            var seeded = Random.Shared.Seeded(seed: 0)
            let expected = try Self.bytes(16, from: &seeded)
            var shared = withDependencies {
                $0.context = .preview
            } operation: {
                Dependency(\.random).wrappedValue
            }
            #expect(try Self.bytes(16, from: &shared) == expected)
        }

        @Test
        func `The live value is not the seeded sequence`() throws {
            var seeded = Random.Shared.Seeded(seed: 0)
            let fixed = try Self.bytes(16, from: &seeded)
            var shared = withDependencies {
                $0.context = .live
            } operation: {
                Dependency(\.random).wrappedValue
            }
            #expect(try Self.bytes(16, from: &shared) != fixed)
        }

        @Test
        func `The system source keeps the laws of a generator`() throws {
            #expect(try Random.Laws.fresh(Random.Shared.System()))
        }

        @Test
        func `A seeded source keeps the laws of a generator`() throws {
            #expect(try Random.Laws.stream(Random.Shared.Seeded(seed: 7)))
            #expect(try Random.Laws.fresh(Random.Shared.Seeded(seed: 7)))
        }
    }
#endif

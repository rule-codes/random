#if Dependency
    import Dependency_Test_Support
    @testable import Random_Dependency
    import Random_Test_Support
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #endif

    extension Random {
        @Suite(.dependencies)
        struct `Dependency Tests` {}
    }

    extension Random.`Dependency Tests` {

        @Test
        func `The test value is deterministic`() throws {
            @Dependency(\.random) var random
            var seeded = Random.Seeded(seed: 0)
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
            var seeded = Random.Seeded(seed: 7)
            let expected = try Self.bytes(16, from: &seeded)
            var shared = withDependencies {
                $0.random = Random.Shared(Random.Seeded(seed: 7))
            } operation: {
                Dependency(\.random).wrappedValue
            }
            #expect(try Self.bytes(16, from: &shared) == expected)
        }

        @Test
        func `The preview value is deterministic`() throws {
            var seeded = Random.Seeded(seed: 0)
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
            var seeded = Random.Seeded(seed: 0)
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
            #expect(try Random.Laws.stream(Random.Seeded(seed: 7)))
            #expect(try Random.Laws.fresh(Random.Seeded(seed: 7)))
        }

        @Test
        func `The system source fills no bytes and any number of them`() throws {
            var source = Random.Shared.System()
            #expect(try Self.bytes(0, from: &source) == [])
            let many = try Self.bytes(100_000, from: &source)
            #expect(Set(many).count == 256)
            #expect(many.suffix(1_000).contains { $0 != 0 })
        }

        #if !os(Windows)
            @Test
            func `A short answer is asked again until the bytes are filled`() {
                var storage = [UInt8](repeating: 0, count: 8)
                var calls = 0
                storage.withUnsafeMutableBytes { buffer in
                    unsafe Random.Shared.System.fill(buffer) { rest in
                        calls += 1
                        let count = Swift.min(3, rest.count)
                        for offset in 0..<count {
                            unsafe rest[offset] = 1
                        }
                        return count
                    }
                }
                #expect(calls == 3)
                #expect(storage == [UInt8](repeating: 1, count: 8))
            }

            @Test
            func `An interrupted call is asked again`() {
                var storage = [UInt8](repeating: 0, count: 4)
                var calls = 0
                storage.withUnsafeMutableBytes { buffer in
                    unsafe Random.Shared.System.fill(buffer) { rest in
                        calls += 1
                        if calls == 1 { return -Int(EINTR) }
                        return rest.count
                    }
                }
                #expect(calls == 2)
            }

            @Test(.timeLimit(.minutes(1)), arguments: [-Int(ENOSYS), -Int(EFAULT), 0, 5])
            func `A failing call ends the process`(answer: Int) async {
                await #expect(processExitsWith: .failure) { [answer] in
                    var storage = [UInt8](repeating: 0, count: 4)
                    storage.withUnsafeMutableBytes { buffer in
                        unsafe Random.Shared.System.fill(buffer) { _ in answer }
                    }
                }
            }
        #endif
    }
#endif

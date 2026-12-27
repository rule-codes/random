#if Dependency
    import Dependency_Test_Support
    import Random_Dependency
    import Random_Test_Support
    import Testing

    #if os(Linux)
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

        #if os(Linux)
            @Test
            func `Memory that cannot be written gives the error of the system`() {
                guard let missing = unsafe UnsafeMutableRawPointer(bitPattern: 1) else { return }
                var span = unsafe MutableRawSpan(_unsafeStart: missing, byteCount: 1)
                var source = Random.Shared.System()
                var caught: Random.Error?
                do throws(Random.Error) { try source.fill(&span) } catch { caught = error }
                #expect(caught == .systemError(EFAULT))
            }

            @Test(.timeLimit(.minutes(1)))
            func `A process that may open no file gets the error of the system`() async {
                await #expect(processExitsWith: .success) {
                    let files = __rlimit_resource_t(RLIMIT_NOFILE.rawValue)
                    var before = rlimit()
                    guard unsafe getrlimit(files, &before) == 0 else { exit(2) }
                    var none = rlimit(rlim_cur: 0, rlim_max: before.rlim_max)
                    guard unsafe setrlimit(files, &none) == 0 else { exit(3) }
                    var source = Random.Shared.System()
                    var caught: Random.Error?
                    do throws(Random.Error) { _ = try Self.bytes(1, from: &source) } catch { caught = error }
                    guard unsafe setrlimit(files, &before) == 0 else { exit(4) }
                    exit(caught == .systemError(EMFILE) ? 0 : 1)
                }
            }
        #endif
    }
#endif

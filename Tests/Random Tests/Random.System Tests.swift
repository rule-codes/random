import Random_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@testable import Random

#if canImport(Glibc)
    import Glibc
#elseif canImport(Musl)
    import Musl
#elseif canImport(Android)
    import Android
#endif

extension Random {
    @Suite
    struct `System Tests` {}
}

extension Random.`System Tests` {

    static func bytes(_ count: Int) -> [UInt8] {
        var source = Random.System()
        var result = [UInt8](repeating: 0, count: count)
        var span = result.mutableSpan
        var bytes = span.mutableBytes
        source.fill(&bytes)
        return result
    }

    @Test
    func `The system source keeps the laws of a generator`() throws {
        #expect(try Random.Laws.fresh(Random.System()))
    }

    @Test
    func `The system source fills no bytes and any number of them`() {
        #expect(Self.bytes(0) == [])
        let many = Self.bytes(100_000)
        #expect(Set(many).count == 256)
        #expect(many.suffix(1_000).contains { $0 != 0 })
    }

    #if os(Linux) || os(Android)
        @Test
        func `A short answer is asked again until the bytes are filled`() {
            var storage = [UInt8](repeating: 0, count: 8)
            var calls = 0
            storage.withUnsafeMutableBytes { buffer in
                unsafe Random.System.fill(buffer) { rest in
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
                unsafe Random.System.fill(buffer) { rest in
                    calls += 1
                    if calls == 1 { return -Int(EINTR) }
                    return rest.count
                }
            }
            #expect(calls == 2)
        }

        @Test(.hang, arguments: [-38, -14, 0, 5])
        func `A failing call ends the process`(answer: Int) async {
            await #expect(processExitsWith: .failure) { [answer] in
                var storage = [UInt8](repeating: 0, count: 4)
                var calls = 0
                storage.withUnsafeMutableBytes { buffer in
                    unsafe Random.System.fill(buffer) { rest in
                        calls += 1
                        return calls == 1 ? answer : rest.count
                    }
                }
            }
        }
    #endif
}

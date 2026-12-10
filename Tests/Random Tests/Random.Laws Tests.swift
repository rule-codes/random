import Random_Test_Support
import Testing

enum `Random.Laws Tests` {}

extension `Random.Laws Tests` {

    struct Mixer: Random.Generator {
        var state: UInt64

        mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error) {
            for offset in 0..<bytes.byteCount {
                state &+= 0x9E37_79B9_7F4A_7C15
                var z = state
                z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
                z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
                bytes.storeBytes(of: UInt8(truncatingIfNeeded: z ^ (z >> 31)), toByteOffset: offset, as: UInt8.self)
            }
        }
    }

    struct Failing: Random.Generator {
        var error: Random.Error

        mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error) {
            throw error
        }
    }

    @Suite
    struct `Every generator keeps the laws of Random.Generator` {}

    @Suite
    struct `Every error keeps the laws of Random.Error` {}
}

extension `Random.Laws Tests`.`Every generator keeps the laws of Random.Generator` {
    typealias Mixer = `Random.Laws Tests`.Mixer
    typealias Failing = `Random.Laws Tests`.Failing

    @Test(arguments: [0, 1, 42, .max])
    func `successive fills give new bytes`(seed: UInt64) throws {
        #expect(try Random.Laws.fresh(Mixer(state: seed)))
    }

    @Test(arguments: [0, 7, .max])
    func `two fills give the bytes of one fill of both`(seed: UInt64) throws {
        #expect(try Random.Laws.stream(Mixer(state: seed)))
    }

    @Test
    func `a failing generator throws its error`() {
        #expect(throws: Random.Error.systemError(123)) {
            try Random.Laws.stream(Failing(error: .systemError(123)))
        }
        #expect(throws: Random.Error.entropyNotReady) {
            try Random.Laws.fresh(Failing(error: .entropyNotReady))
        }
    }
}

extension `Random.Laws Tests`.`Every error keeps the laws of Random.Error` {

    @Test(arguments: [Int32.min, -1, 0, 1, 42, Int32.max])
    func `a system error keeps its code`(value: Int32) {
        #expect(Random.Laws.code(value))
    }

    @Test(arguments: [
        (Random.Error.entropyNotReady, Random.Error.entropyNotReady),
        (.entropyNotReady, .systemError(0)),
        (.systemError(0), .entropyNotReady),
        (.systemError(1), .systemError(1)),
        (.systemError(1), .systemError(2)),
    ])
    func `errors are equal exactly when case and code are`(lhs: Random.Error, rhs: Random.Error) {
        #expect(Random.Laws.equality(lhs, rhs))
    }
}

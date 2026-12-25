extension Random {

    @frozen
    public struct Seeded: Hashable {
        @usableFromInline
        var state: UInt64

        @inlinable
        public init(seed: UInt64) {
            state = seed
        }
    }
}

extension Random.Seeded {

    @inlinable
    mutating func byte() -> UInt8 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return UInt8(truncatingIfNeeded: mixed ^ (mixed >> 31))
    }
}

extension Random.Seeded: Random.Generator {

    @inlinable
    public mutating func fill(_ bytes: inout MutableRawSpan) {
        for offset in bytes.byteOffsets {
            bytes.storeBytes(of: byte(), toByteOffset: offset, as: UInt8.self)
        }
    }
}

extension Random.Seeded: Swift::RandomNumberGenerator {

    @inlinable
    public mutating func next() -> UInt64 {
        var word: UInt64 = 0
        for shift in stride(from: 0, to: UInt64.bitWidth, by: UInt8.bitWidth) {
            word |= UInt64(byte()) << shift
        }
        return word
    }
}

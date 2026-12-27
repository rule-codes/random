extension Random {

    @frozen
    public struct Seeded: Hashable {
        @usableFromInline
        var source: Random.Splitmix64

        @inlinable
        public init(seed: UInt64) {
            source = Random.Splitmix64(seed: seed)
        }
    }
}

extension Random.Seeded {

    @inlinable
    mutating func byte() -> UInt8 {
        UInt8(truncatingIfNeeded: source.next())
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
        for shift in stride(from: 0, to: UInt64.bitWidth, by: 8) {
            word |= UInt64(byte()) << shift
        }
        return word
    }
}

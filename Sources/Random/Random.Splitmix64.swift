extension Random {

    @frozen
    public struct Splitmix64: Hashable {
        @usableFromInline
        var state: UInt64

        @inlinable
        public init(seed: UInt64) {
            state = seed
        }
    }
}

extension Random.Splitmix64 {

    @inlinable
    public static var increment: UInt64 { 0x9E37_79B9_7F4A_7C15 }
}

extension Random.Splitmix64: Swift::RandomNumberGenerator {

    @inlinable
    public mutating func next() -> UInt64 {
        state &+= Self.increment
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}

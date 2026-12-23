#if Dependency
    public import Random

    extension Random.Shared {

        public struct Seeded {
            var state: UInt64

            public init(seed: UInt64) {
                state = seed
            }
        }
    }

    extension Random.Shared.Seeded: Random.Generator {

        public mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error) {
            for offset in 0..<bytes.byteCount {
                state &+= 0x9E37_79B9_7F4A_7C15
                var mixed = state
                mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
                mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
                bytes.storeBytes(
                    of: UInt8(truncatingIfNeeded: mixed ^ (mixed >> 31)),
                    toByteOffset: offset,
                    as: UInt8.self
                )
            }
        }
    }

    extension Random.Shared.Seeded: Swift::Hashable {}
#endif

#if Sample
    public import Random

    extension Random.Generator {
        @inlinable
        mutating func word() throws(Random.Error) -> UInt64 {
            var storage = InlineArray<8, UInt8>(repeating: 0)
            do {
                var span = storage.mutableSpan
                var bytes = span.mutableBytes
                try fill(&bytes)
            }
            var word: UInt64 = 0
            for offset in storage.indices {
                word |= UInt64(storage[offset]) << (8 * offset)
            }
            return word
        }

        @inlinable
        mutating func below(_ bound: Int) throws(Random.Error) -> Int {
            let range = UInt64(bound)
            var product = try word().multipliedFullWidth(by: range)
            if product.low < range {
                let rejected = (0 &- range) % range
                while product.low < rejected {
                    product = try word().multipliedFullWidth(by: range)
                }
            }
            return Int(product.high)
        }

        @inlinable
        mutating func fraction() throws(Random.Error) -> Double {
            (Double(try word() >> 12) + 0.5) * 0x1p-52
        }
    }
#endif

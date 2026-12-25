extension Random {

    public protocol Generator: Sendable {

        mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error)
    }
}

extension Random.Generator {

    @inlinable
    public mutating func word() throws(Random.Error) -> UInt64 {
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
    public mutating func fraction() throws(Random.Error) -> Double {
        (Double(try word() >> 12) + 0.5) * 0x1p-52
    }

    @inlinable
    public mutating func integer<Integer: FixedWidthInteger>(
        in range: ClosedRange<Integer>
    ) throws(Random.Error) -> Integer {
        let span = Integer.Magnitude(truncatingIfNeeded: range.upperBound &- range.lowerBound)
        guard let narrow = UInt64(exactly: span) else {
            return range.lowerBound &+ Integer(truncatingIfNeeded: try wide(span))
        }
        let drawn = narrow == .max ? try word() : try below(narrow + 1)
        return range.lowerBound &+ Integer(truncatingIfNeeded: drawn)
    }

    @inlinable
    mutating func below(_ bound: UInt64) throws(Random.Error) -> UInt64 {
        var product = try word().multipliedFullWidth(by: bound)
        if product.low < bound {
            let rejected = (0 &- bound) % bound
            while product.low < rejected {
                product = try word().multipliedFullWidth(by: bound)
            }
        }
        return product.high
    }

    @inlinable
    mutating func wide<Magnitude: FixedWidthInteger>(
        _ most: Magnitude
    ) throws(Random.Error) -> Magnitude {
        let mask = Magnitude.max >> most.leadingZeroBitCount
        while true {
            var drawn: Magnitude = 0
            for shift in stride(from: 0, to: Magnitude.bitWidth, by: UInt64.bitWidth) {
                drawn |= Magnitude(truncatingIfNeeded: try word()) << shift
            }
            drawn &= mask
            if drawn <= most { return drawn }
        }
    }
}

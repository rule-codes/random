public import Random

extension Random {

    @frozen
    public enum Laws {}
}

extension Random.Laws {

    @inlinable
    public static func stream<Generator: Random.Generator>(
        _ generator: Generator
    ) throws(Random.Error) -> Bool {
        let cuts = [(0, 0), (1, 0), (1, 1), (9, 3), (16, 8), (17, 7), (64, 1), (1024, 511)]
        for (count, split) in cuts {
            var whole = generator
            var parts = generator
            let once = try bytes(count, from: &whole)
            let head = try bytes(split, from: &parts)
            let tail = try bytes(count - split, from: &parts)
            guard once == head + tail else { return false }
        }
        return true
    }

    @inlinable
    public static func fresh<Generator: Random.Generator>(
        _ generator: Generator
    ) throws(Random.Error) -> Bool {
        var generator = generator
        let first = try bytes(16, from: &generator)
        let second = try bytes(16, from: &generator)
        return first != second
    }

    @inlinable
    public static func code(_ value: Int32) -> Bool {
        guard case .systemError(let code) = Random.Error.systemError(value) else { return false }
        return code == value && Random.Error.systemError(value) != .entropyNotReady
    }

    @inlinable
    public static func equality(_ lhs: Random.Error, _ rhs: Random.Error) -> Bool {
        let same: Bool
        switch (lhs, rhs) {
        case (.entropyNotReady, .entropyNotReady):
            same = true

        case (.systemError(let left), .systemError(let right)):
            same = left == right

        default:
            same = false
        }
        return (lhs == rhs) == same && (!same || lhs.hashValue == rhs.hashValue)
    }

    @inlinable
    static func bytes<Generator: Random.Generator>(
        _ count: Int,
        from generator: inout Generator
    ) throws(Random.Error) -> [UInt8] {
        var storage = [UInt8](repeating: 0, count: count)
        var span = storage.mutableSpan
        var bytes = span.mutableBytes
        try generator.fill(&bytes)
        return storage
    }
}

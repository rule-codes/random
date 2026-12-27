#if Sample
    public import Cardinal
    public import Random

    extension Swift.Collection {

        @inlinable
        public func sample(
            _ count: Cardinal,
            _: Random.Arrangement = .unspecified,
            using generator: inout some Random.Generator
        ) throws(Random.Error) -> [Element] {
            let total = self.count
            let size = Int(clamping: count)
            guard size > 0 else { return [] }
            guard size < total else { return Array(self) }
            var chosen = Set<Int>()
            chosen.reserveCapacity(size)
            for rank in 0..<size {
                let top = total &- size &+ rank
                let drawn = try generator.integer(in: 0...top)
                if !chosen.insert(drawn).inserted { chosen.insert(top) }
            }
            var sample: [Element] = []
            sample.reserveCapacity(size)
            var index = startIndex
            var reached = 0
            for offset in chosen.sorted() {
                formIndex(&index, offsetBy: offset &- reached)
                reached = offset
                sample.append(self[index])
            }
            return sample
        }
    }
#endif

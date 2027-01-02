#if Sample
    public import Cardinal
    public import Exponential
    public import Random

    extension Swift.Sequence {

        @inlinable
        public func sample(
            _ count: Cardinal,
            _ arrangement: Random.Arrangement = .unspecified,
            using generator: inout some Random.Generator
        ) throws(Random.Error) -> [Element] {
            let size = Int(clamping: count)
            guard size > 0 else { return [] }
            var reservoir: [(position: Int, element: Element)] = []
            reservoir.reserveCapacity(Swift.min(size, underestimatedCount))
            var iterator = makeIterator()
            var position = 0
            while reservoir.count < size, let element = iterator.next() {
                reservoir.append((position, element))
                position += 1
            }
            var weight = 1.0
            while reservoir.count == size {
                weight *= Double.exp(Double.log(try generator.fraction()) / Double(size))
                let gap = Double.log(try generator.fraction()) / Double.log1p(-weight)
                var remaining = Int(exactly: gap.rounded(.towardZero)) ?? .max
                while remaining > 0, iterator.next() != nil {
                    remaining -= 1
                    position += 1
                }
                guard remaining == 0, let element = iterator.next() else { break }
                reservoir[try generator.integer(in: 0...(size - 1))] = (position, element)
                position += 1
            }
            if arrangement == .preserved {
                reservoir.sort { $0.position < $1.position }
            }
            return reservoir.map { $0.element }
        }
    }
#endif

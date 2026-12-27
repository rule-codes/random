import Random_Test_Support
import Testing

@Suite
struct `Random.Generator Tests` {

    struct Repeating: Random.Generator {
        var byte: UInt8

        mutating func fill(_ bytes: inout MutableRawSpan) {
            for offset in bytes.byteOffsets {
                bytes.storeBytes(of: byte, toByteOffset: offset, as: UInt8.self)
            }
        }
    }

    @Test
    func `a fraction lies strictly between zero and one`() throws {
        var lowest = Repeating(byte: 0)
        var highest = Repeating(byte: .max)
        #expect(try lowest.fraction() == 0x1p-53)
        #expect(try highest.fraction() == 1 - 0x1p-53)
    }

    @Test
    func `an integer reaches both ends of its range and nothing outside`() throws {
        var generator = Random.Seeded(seed: 3)
        var drawn: Set<Int8> = []
        for _ in 0..<200 { drawn.insert(try generator.integer(in: -2...3)) }
        #expect(drawn == [-2, -1, 0, 1, 2, 3])
    }

    @Test
    func `a range of one integer gives that integer`() throws {
        var generator = Random.Seeded(seed: 3)
        #expect(try generator.integer(in: Int.min...Int.min) == .min)
        #expect(try generator.integer(in: UInt128.max...UInt128.max) == .max)
    }

    @Test
    func `the whole range of a type is one word, or as many as it needs`() throws {
        var generator = Random.Seeded(seed: 0)
        #expect(try generator.integer(in: UInt64.min...UInt64.max) == 0x3CE1_EA9B_EC4F_F4AF)
        var highest = Repeating(byte: .max)
        #expect(try highest.integer(in: Int64.min...Int64.max) == .max)
        #expect(try highest.integer(in: UInt128.min...UInt128.max) == .max)
    }

    @Test
    func `a range wider than a word stays inside its ends`() throws {
        var generator = Random.Seeded(seed: 9)
        let range = -(Int128(1) << 65)...(Int128(1) << 65)
        var signs: Set<Int128> = []
        for _ in 0..<100 {
            let drawn = try generator.integer(in: range)
            #expect(range.contains(drawn))
            signs.insert(drawn.signum())
        }
        #expect(signs == [-1, 1])
    }

    struct Scripted: Random.Generator {
        var words: [UInt64]

        mutating func fill(_ bytes: inout MutableRawSpan) {
            let word = words.removeFirst()
            for offset in bytes.byteOffsets {
                bytes.storeBytes(of: UInt8(truncatingIfNeeded: word >> (8 * offset)), toByteOffset: offset, as: UInt8.self)
            }
        }
    }

    @Test
    func `a word that would favour some integers is drawn again, and no other is`() throws {
        let range = 0...(UInt64(3) << 62 - 1)
        var refused = Scripted(words: [0, 3, 7])
        #expect(try refused.integer(in: range) == 2)
        #expect(refused.words == [7])
        var kept = Scripted(words: [3, 7])
        #expect(try kept.integer(in: range) == 2)
        #expect(kept.words == [7])
    }

    @Test
    func `each remainder of a range of three quarters of a word is as likely`() throws {
        var generator = Random.Seeded(seed: 5)
        var counts = [0, 0, 0]
        for _ in 0..<6_000 {
            counts[Int(try generator.integer(in: 0...(UInt64(3) << 62 - 1)) % 3)] += 1
        }
        #expect(counts.allSatisfy { abs($0 - 2_000) <= 200 })
    }
}

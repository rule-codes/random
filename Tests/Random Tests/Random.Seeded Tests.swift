import Random_Test_Support
import Testing

@Suite
struct `Random.Seeded Tests` {

    @Test
    func `seed zero gives the low bytes of the published SplitMix64 outputs`() throws {
        var numbers = Random.Seeded(seed: 0)
        var words = Random.Seeded(seed: 0)
        #expect(numbers.next() == 0x3CE1_EA9B_EC4F_F4AF)
        #expect(try words.word() == 0x3CE1_EA9B_EC4F_F4AF)
        #expect(numbers == words)
    }

    @Test(arguments: [0, 7, .max] as [UInt64])
    func `a seeded source keeps the laws of a generator`(seed: UInt64) throws {
        #expect(try Random.Laws.stream(Random.Seeded(seed: seed)))
        #expect(try Random.Laws.fresh(Random.Seeded(seed: seed)))
    }
}

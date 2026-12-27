import Random_Test_Support
import Testing

@Suite
struct `Random.Splitmix64 Tests` {

    @Test
    func `seed zero gives the published outputs`() {
        var source = Random.Splitmix64(seed: 0)
        #expect((0..<3).map { _ in source.next() } == [0xE220_A839_7B1D_CDAF, 0x6E78_9E6A_A1B9_65F4, 0x06C4_5D18_8009_454F])
    }

    @Test
    func `seed 1234567 gives the published outputs`() {
        var source = Random.Splitmix64(seed: 1_234_567)
        let outputs = (0..<5).map { _ in source.next() }
        #expect(
            outputs == [
                6_457_827_717_110_365_317, 3_203_168_211_198_807_973, 9_817_491_932_198_370_423,
                4_593_380_528_125_082_431, 16_408_922_859_458_223_821,
            ]
        )
    }
}

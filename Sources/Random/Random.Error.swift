extension Random {

    @frozen
    public enum Error: Swift.Error, Hashable {

        case entropyNotReady

        case systemError(Int32)
    }
}

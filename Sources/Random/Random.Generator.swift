extension Random {

    public protocol Generator: Sendable {

        mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error)
    }
}

#if canImport(Darwin)
    internal import Darwin
#elseif os(Linux) || os(Android)
    internal import Random_Shims
#elseif os(Windows)
    internal import WinSDK
#endif

extension Random {

    public struct System {

        public init() {}
    }
}

extension Random.System: Random.Generator {

    public mutating func fill(_ bytes: inout MutableRawSpan) {
        bytes.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) in
            guard let base = buffer.baseAddress, buffer.count > 0 else { return }
            #if canImport(Darwin)
                unsafe arc4random_buf(base, buffer.count)
            #elseif os(Linux) || os(Android)
                unsafe Self.fill(buffer) { rest in
                    unsafe Int(swift_random_system_v1(rest.baseAddress, rest.count))
                }
            #elseif os(Windows)
                var done = 0
                while done < buffer.count {
                    let count = ULONG(clamping: buffer.count &- done)
                    let status = unsafe BCryptGenRandom(
                        nil,
                        (base + done).assumingMemoryBound(to: UInt8.self),
                        count,
                        ULONG(BCRYPT_USE_SYSTEM_PREFERRED_RNG)
                    )
                    precondition(status == 0, "the system gave no random bytes")
                    done &+= Int(count)
                }
            #else
                preconditionFailure("this platform has no source of random bytes")
            #endif
        }
    }
}

#if os(Linux) || os(Android)
    extension Random.System {

        static var interrupted: Int { -Int(swift_random_interrupted_v1) }

        @unsafe
        static func fill(
            _ buffer: UnsafeMutableRawBufferPointer,
            from source: (UnsafeMutableRawBufferPointer) -> Int
        ) {
            var rest = unsafe buffer
            while unsafe !rest.isEmpty {
                let written = unsafe source(rest)
                if written == Self.interrupted { continue }
                precondition(written > 0 && written <= rest.count, "the system gave no random bytes")
                unsafe rest = UnsafeMutableRawBufferPointer(rebasing: rest.dropFirst(written))
            }
        }
    }
#endif

extension Random.System: Swift::Hashable {}

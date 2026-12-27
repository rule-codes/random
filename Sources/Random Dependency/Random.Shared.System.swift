#if Dependency
    public import Random

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #elseif canImport(Android)
        internal import Android
    #elseif canImport(WinSDK)
        internal import WinSDK
    #endif

    #if os(Linux) || os(Android)
        internal import Random_Shims
    #endif

    extension Random.Shared {

        public struct System {

            public init() {}
        }
    }

    extension Random.Shared.System: Random.Generator {

        public mutating func fill(_ bytes: inout MutableRawSpan) {
            bytes.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) in
                guard let base = buffer.baseAddress, buffer.count > 0 else { return }
                #if canImport(Darwin)
                    unsafe arc4random_buf(base, buffer.count)
                #elseif canImport(Glibc) || canImport(Musl) || canImport(Android)
                    unsafe Self.fill(buffer) { rest in
                        unsafe Int(swift_random_system_v1(rest.baseAddress, rest.count))
                    }
                #elseif canImport(WinSDK)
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

    #if !os(Windows)
        extension Random.Shared.System {

            @unsafe
            static func fill(
                _ buffer: UnsafeMutableRawBufferPointer,
                from source: (UnsafeMutableRawBufferPointer) -> Int
            ) {
                var rest = unsafe buffer
                while unsafe !rest.isEmpty {
                    let written = unsafe source(rest)
                    if written == -Int(EINTR) { continue }
                    precondition(written > 0 && written <= rest.count, "the system gave no random bytes")
                    unsafe rest = UnsafeMutableRawBufferPointer(rebasing: rest.dropFirst(written))
                }
            }
        }
    #endif

    extension Random.Shared.System: Swift::Hashable {}
#endif

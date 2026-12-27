#if Dependency
    public import Random

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #elseif canImport(WinSDK)
        internal import WinSDK
    #endif

    extension Random.Shared {

        public struct System {

            public init() {}
        }
    }

    extension Random.Shared.System: Random.Generator {

        public mutating func fill(_ bytes: inout MutableRawSpan) throws(Random.Error) {
            try bytes.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Random.Error) in
                guard let base = buffer.baseAddress, buffer.count > 0 else { return }
                #if canImport(Darwin)
                    unsafe arc4random_buf(base, buffer.count)
                #elseif canImport(Glibc) || canImport(Musl)
                    let descriptor = unsafe open("/dev/urandom", O_RDONLY | O_CLOEXEC)
                    if descriptor < 0 { throw .systemError(errno) }
                    defer { _ = close(descriptor) }
                    var done = 0
                    while done < buffer.count {
                        let count = unsafe read(descriptor, base + done, buffer.count &- done)
                        if count < 0 {
                            if errno == EINTR { continue }
                            throw .systemError(errno)
                        }
                        if count == 0 { throw .entropyNotReady }
                        done &+= count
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
                        if status != 0 { throw .systemError(Int32(truncatingIfNeeded: status)) }
                        done &+= Int(count)
                    }
                #else
                    throw .entropyNotReady
                #endif
            }
        }
    }

    extension Random.Shared.System: Swift::Hashable {}
#endif

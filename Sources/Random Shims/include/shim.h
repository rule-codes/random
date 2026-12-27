#ifndef SWIFT_RANDOM_SHIM_H
#define SWIFT_RANDOM_SHIM_H

#if defined(__linux__)

#include <errno.h>
#include <stddef.h>
#include <sys/random.h>

/* The number of an interrupted call, which the caller asks again. */
static const int swift_random_interrupted_v1 = EINTR;

/* The bytes written, or the negated error number. */
static inline long swift_random_system_v1(void* bytes, size_t count) {
    ssize_t written = getrandom(bytes, count, 0);
    return written < 0 ? -(long)errno : (long)written;
}

#endif

#endif

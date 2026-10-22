/*
 * LD_PRELOAD shim for vendor.xiaomi.hardware.vibratorfeature.service.
 *
 * The HAL creates a DynamicEffectThread with plain new and then calls
 * Thread::run(). TWRP's libutils implements Thread::run() with
 * RefBase::incStrongRequireStrong(), which aborts because the object has no
 * strong reference yet. Give it one before calling the original run().
 *
 * Build (aarch64):
 *   clang --target=aarch64-linux-android26 --sysroot=$SYSROOT \
 *       -shared -fPIC -O2 -o libthreadfix.so libthreadfix.c -ldl
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stddef.h>
#include <stdint.h>

extern void refbase_incStrong(const void *self, const void *id) __asm__("_ZNK7android7RefBase9incStrongEPKv");

typedef int (*run_fn)(void *, const char *, int, size_t);
int thread_run(void *self, const char *name, int prio, size_t stack) __asm__("_ZN7android6Thread3runEPKcim");

int thread_run(void *self, const char *name, int prio, size_t stack) {
    /* The virtual RefBase base offset lives at vtable[-3] (Itanium ABI). */
    void **vt = *(void ***)self;
    ptrdiff_t off = *(ptrdiff_t *)((char *)vt - 0x18);
    refbase_incStrong((char *)self + off, self);

    static run_fn orig;
    if (!orig)
        orig = (run_fn)dlsym(RTLD_NEXT, "_ZN7android6Thread3runEPKcim");
    return orig(self, name, prio, stack);
}

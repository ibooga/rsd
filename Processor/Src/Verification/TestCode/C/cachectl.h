// Shared helpers for the HybDCache mode-switching tests: the mcachectl
// CSR (0x7C0) accessors and a FENCE.I wrapper. Include AFTER lib.c
// (which provides SERIAL_ADDRESS and the serial_out_* / print_str
// routines):
//     #include "../lib.c"
//     #include "../cachectl.h"
//
// mcachectl bit 0 selects the DCache mode at runtime: 0 = set-associative,
// 1 = fully-associative. Writing it triggers a DCache flush + mode switch
// (a no-op in the pure-SA/pure-FA builds, where the bit reads back as
// written but no controller acts on it).

#ifndef RSD_TESTCODE_CACHECTL_H
#define RSD_TESTCODE_CACHECTL_H

#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

static inline unsigned int read_mcachectl(void) {
    unsigned int v;
    asm volatile ("csrr %0, %1" : "=r"(v) : "i"(CSR_MCACHECTL));
    return v;
}

static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

static inline void clear_fa_mode(void) {
    asm volatile ("csrc %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

// FENCE.I via its raw encoding (0x0000100F): the -march string used for
// these tests lacks the zifencei extension, so the mnemonic won't assemble.
static inline void fence_i(void) {
    asm volatile (".word 0x0000100F" ::: "memory");
}

#endif // RSD_TESTCODE_CACHECTL_H

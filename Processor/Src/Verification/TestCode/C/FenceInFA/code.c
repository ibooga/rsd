#include "../lib.c"

// FENCE.I-in-FA directed test (HybDCache_TwoRegion_Design.md §5.5 test d).
// A FENCE.I executed in FA mode must run the FULL writeback+invalidate
// walk and complete only on its own FENCE.I-triggered flush (kind-aware
// completion, §5.2). The kernel dirties lines in FA mode, executes
// FENCE.I, then re-reads and modifies them — dirty writebacks and
// post-fence refills must all be value-correct. A second FENCE.I in SA
// mode (after switching back) exercises the TO_SA short walk followed by
// a FULL walk.

#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)
#define WORDS             256   // 1 KB > FA capacity (512B): forces evictions

static inline unsigned int read_mcachectl(void) {
    unsigned int val;
    asm volatile ("csrr %0, %1" : "=r"(val) : "i"(CSR_MCACHECTL));
    return val;
}

static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

static inline void clear_fa_mode(void) {
    asm volatile ("csrc %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

static inline void fence_i(void) {
    // fence.i encoding (0x0000100F): the toolchain march lacks zifencei
    asm volatile (".word 0x0000100F" ::: "memory");
}

void print_str(const char* str) {
    volatile char* outputAddr = (char*)SERIAL_ADDRESS;
    while (*str) {
        *outputAddr = *str++;
    }
}

static volatile unsigned int buf[WORDS];

int main(void) {
    unsigned int sum = 0, ref = 0;

    // FA mode: dirty a working set larger than the FA cache.
    set_fa_mode();
    for (int i = 0; i < WORDS; i++)
        buf[i] = (unsigned int)(i * 7 + 3);

    // FULL walk in FA mode: every dirty line written back + invalidated.
    fence_i();

    // Re-read (refills from memory) and modify again.
    for (int i = 0; i < WORDS; i++) {
        sum += buf[i];
        buf[i] = buf[i] ^ 0xA5A5A5A5u;
    }

    // Second FENCE.I in FA mode with the new dirty set.
    fence_i();

    // Switch back to SA (TO_SA short walk over the FA rows), then a
    // FENCE.I in SA mode (FULL walk).
    clear_fa_mode();
    fence_i();

    for (int i = 0; i < WORDS; i++)
        sum += buf[i];

    // Software reference.
    for (int i = 0; i < WORDS; i++) {
        unsigned int v = (unsigned int)(i * 7 + 3);
        ref += v;
        ref += v ^ 0xA5A5A5A5u;
    }

    // Return to FA so bit0 checks mode retention through the sequence.
    set_fa_mode();

    print_str("sum: "); serial_out_hex(sum); print_str("\n");
    print_str("ref: "); serial_out_hex(ref); print_str("\n");

    return ((sum == ref) ? 2 : 0) |
           ((read_mcachectl() & CACHECTL_FA_MODE) ? 1 : 0);
}

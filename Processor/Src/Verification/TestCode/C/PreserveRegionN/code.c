#include "../lib.c"

// Region-N preservation directed test
// (HybDCache_TwoRegion_Design.md §5.5 tests a/b/c).
//
// SA lines in region N (sets >= 8) must survive an SA->FA->SA round
// trip: the SA->FA switch writes back dirty region-N lines but keeps
// them VALID; during FA mode every fill probes region N and invalidates
// a matching preserved copy; the FA->SA switch flushes only region W.
//
//   tags 0..5 x sets 16..23 (48 region-N lines, 6/8 ways per set):
//     tag 0        : aliased by FA LOADS  (probe-invalidate, values must
//                    be the written-back SA data)                 [b][c]
//     tag 1 (half) : aliased by FA STORES (probe-invalidate + FA dirty;
//                    SA re-read must see the FA-written values)   [b]
//     tags 2..5    : untouched by FA — must survive VALID; their SA
//                    re-read is timed and must be far cheaper than the
//                    cold-miss baseline                            [a]
//
// All values checksum-verified against a software mirror.

#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

#define SET_STRIDE   8
#define TAG_STRIDE   512
#define SET_LO       16
#define SET_N        8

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
static inline unsigned int rdmcycle(void) {
    unsigned int val;
    asm volatile ("csrr %0, 0xB00" : "=r"(val));
    return val;
}

void print_str(const char* str) {
    volatile char* outputAddr = (char*)SERIAL_ADDRESS;
    while (*str) {
        *outputAddr = *str++;
    }
}

static volatile unsigned int buf[6 * TAG_STRIDE / 4]
    __attribute__((aligned(512)));

static inline volatile unsigned int* line(int tag, int set) {
    return &buf[(tag * TAG_STRIDE + (SET_LO + set) * SET_STRIDE) / 4];
}

int main(void) {
    unsigned int sum = 0, ref = 0;
    unsigned int c0, c1, c2, c3;
    unsigned int missBase, warmTime;

    // --- SA phase: dirty tags 0..5 at sets 16..23 (48 region-N lines),
    // then time 16 COLD reads at sets 24..31 (untouched bss, value 0) as
    // the miss baseline.
    for (int t = 0; t < 6; t++)
        for (int s = 0; s < SET_N; s++)
            *line(t, s) = (unsigned int)(t * 977 + s * 31 + 5);

    // (timed later, against the warm re-read, with identical loop shape)

    // --- Switch to FA: keep-valid pass writes back tags 0..3, keeps
    // all 48 lines valid.
    set_fa_mode();

    // [b][c] FA loads alias tag 0: written-back SA values, probes
    // invalidate those 8 region-N copies.
    for (int s = 0; s < SET_N; s++)
        sum += *line(0, s);

    // [b] FA stores alias tag 1, sets 0..3: probe-invalidate + FA-dirty.
    for (int s = 0; s < 4; s++)
        *line(1, s) = (unsigned int)(0xF000 + s);

    // --- Back to SA (region W flushed, region N untouched).
    clear_fa_mode();
    // Absorb the asynchronous switch flush before timing anything: the
    // CSR write completes immediately; loads issued now stall behind the
    // TO_SA walk and would pollute the measurement.
    { volatile unsigned int absorb = buf[0]; (void)absorb; }
    for (volatile int d = 0; d < 64; d++) ;

    // [a] Timed warm re-read of the 32 untouched preserved lines
    // (tags 2..5), then a same-shape timed COLD read of 32 never-touched
    // lines (sets 24..31, bss zeros). Unrolled inner reads keep loop
    // overhead from burying the hit/miss difference.
    c2 = rdmcycle();
    for (int t = 2; t < 6; t++) {
        volatile unsigned int* b = line(t, 0);
        sum += b[0*2] + b[1*2] + b[2*2] + b[3*2]
             + b[4*2] + b[5*2] + b[6*2] + b[7*2];
    }
    c3 = rdmcycle();
    warmTime = c3 - c2;                    // 32 preserved hits

    c0 = rdmcycle();
    for (int t = 2; t < 6; t++) {
        volatile unsigned int* b = &buf[(t * TAG_STRIDE + 24 * SET_STRIDE) / 4];
        sum += b[0*2] + b[1*2] + b[2*2] + b[3*2]
             + b[4*2] + b[5*2] + b[6*2] + b[7*2];
    }
    c1 = rdmcycle();
    missBase = c1 - c0;                    // 32 cold misses (bss zeros)

    // Full correctness sweep (all tags, incl. invalidated/refetched and
    // FA-modified lines).
    for (int t = 0; t < 6; t++)
        for (int s = 0; s < SET_N; s++)
            sum += *line(t, s);

    // Software mirror. (Cold reads are untouched bss: value 0.)
    for (int s = 0; s < SET_N; s++)                    // FA alias loads
        ref += (unsigned int)(0 * 977 + s * 31 + 5);
    for (int t = 2; t < 6; t++)                        // warm re-read
        for (int s = 0; s < SET_N; s++) ref += (unsigned int)(t * 977 + s * 31 + 5);
    for (int t = 0; t < 6; t++)                        // final sweep
        for (int s = 0; s < SET_N; s++) {
            if (t == 1 && s < 4) ref += (unsigned int)(0xF000 + s);
            else                 ref += (unsigned int)(t * 977 + s * 31 + 5);
        }

    print_str("cold read (32 lines): "); serial_out_dec(missBase); print_str("\n");
    print_str("warm read (32 kept):  "); serial_out_dec(warmTime); print_str("\n");
    print_str("sum: "); serial_out_hex(sum); print_str("\n");
    print_str("ref: "); serial_out_hex(ref); print_str("\n");

    // Bit1: values correct AND preserved hits ~1.5x cheaper than the
    // same-shape cold read. If preservation regresses, warm == cold and
    // this fails unambiguously; real hits pass with margin (measured
    // 341 vs 565 at the default config; the load->add dependency chain
    // keeps per-hit cost ~10 cycles). Bit0: SA mode.
    return (((sum == ref) && (warmTime * 3 < missBase * 2)) ? 2 : 0) |
           (((read_mcachectl() & CACHECTL_FA_MODE) == 0) ? 1 : 0);
}

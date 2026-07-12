#include "../lib.c"

// RegionRoundTrip: fill region W AND region N in SA mode, switch to FA
// and fill the FA cache, switch back — then observe the split:
//   region-W lines (sets 0..7)  MUST MISS  (flushed at SA->FA; region W
//                                           is FA territory, then flushed
//                                           again at FA->SA);
//   region-N lines (preserved)  MUST HIT   (keep-valid carried them);
//   FA-aliased N lines          MUST MISS  (probe-invalidated at FA fill).
// Verified three ways: checksums against a software mirror, timing of
// the W vs N classes through the IDENTICAL noinline reader, and (with
// RSD_HYB_DCACHE_TRACE) per-address event streams.
//
// Address classes (set = addr[8:3]; tag stride = 512B):
//   W-class     : tag 0, sets  0..7   (8 lines, region W as SA sets)
//   N-class     : tag 0, sets 32..39  (8 lines, preserved untouched)
//   alias-class : tag 1, sets 32..35  (4 lines, loaded by FA -> probed)
//   FA-fill     : tags 2..5, sets 40..55 (64 lines = FA capacity)

#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)
#define SET_STRIDE   8
#define TAG_STRIDE   512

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
static inline void absorb_switch(volatile unsigned int* p) {
    volatile unsigned int a = *p; (void)a;
    for (volatile int d = 0; d < 64; d++) ;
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
    return &buf[(tag * TAG_STRIDE + set * SET_STRIDE) / 4];
}

// Reads 8 lines (stride one 8B line) from base. Both timed classes run
// this exact code; an untimed call trains branches and the I-cache.
__attribute__((noinline))
static unsigned int Read8(volatile unsigned int* base) {
    return base[0*2] + base[1*2] + base[2*2] + base[3*2]
         + base[4*2] + base[5*2] + base[6*2] + base[7*2];
}

int main(void) {
    unsigned int sum = 0, ref = 0;
    unsigned int c0, c1, v;
    unsigned int readW, readN;

    // --- SA phase: fill both regions with known values.
    for (int s = 0; s < 8; s++)  *line(0, s)      = 0x57000000u + (unsigned int)s;  // W-class
    for (int s = 0; s < 8; s++)  *line(0, 32 + s) = 0x4E000000u + (unsigned int)s;  // N-class
    for (int s = 0; s < 4; s++)  *line(1, 32 + s) = 0xA1000000u + (unsigned int)s;  // alias-class

    // Presence check while still in SA (all hits).
    sum += Read8(line(0, 0));                  // W-class      (Wsum x1)
    sum += Read8(line(0, 32));                 // N-class      (Nsum x1)

    // --- FA phase.
    set_fa_mode();
    absorb_switch(line(1, 60));   // neutral line, not in any checked class

    // Deliberate aliases: their probes consume the preserved copies.
    for (int s = 0; s < 4; s++) sum += *line(1, 32 + s);   //   (Asum x1)

    // Fill FA to capacity with non-aliasing lines (bss zeros).
    for (int t = 2; t < 6; t++)
        for (int s = 40; s < 56; s++)
            sum += *line(t, s);                            //   (+0)

    // --- Back to SA.
    clear_fa_mode();
    absorb_switch(line(1, 61));   // neutral line, not in any checked class

    // Timed observation through identical code. N first: W second gets
    // the trained-predictor advantage, biasing AGAINST the predicate.
    sum += Read8(line(0, 32));                 // train        (Nsum x2)
    c0 = rdmcycle();
    v = Read8(line(0, 32));                    // 8 preserved hits
    c1 = rdmcycle();
    sum += v; readN = c1 - c0;                 //              (Nsum x3)

    c0 = rdmcycle();
    v = Read8(line(0, 0));                     // 8 flushed misses
    c1 = rdmcycle();
    sum += v; readW = c1 - c0;                 //              (Wsum x2)

    // Alias lines: consumed by the probes -> miss + refetch of the
    // SA-written values.
    for (int s = 0; s < 4; s++) sum += *line(1, 32 + s);   //   (Asum x2)

    // --- Software mirror: Wsum x2 + Nsum x3 + Asum x2.
    for (int k = 0; k < 2; k++)
        for (int s = 0; s < 8; s++) ref += 0x57000000u + (unsigned int)s;
    for (int k = 0; k < 3; k++)
        for (int s = 0; s < 8; s++) ref += 0x4E000000u + (unsigned int)s;
    for (int k = 0; k < 2; k++)
        for (int s = 0; s < 4; s++) ref += 0xA1000000u + (unsigned int)s;

    print_str("read W (8 flushed):   "); serial_out_dec(readW); print_str("\n");
    print_str("read N (8 preserved): "); serial_out_dec(readN); print_str("\n");
    print_str("sum: "); serial_out_hex(sum); print_str("\n");
    print_str("ref: "); serial_out_hex(ref); print_str("\n");

    // Bit1: values correct AND preserved N hits decisively cheaper than
    // flushed W misses through identical code. Threshold readN*3 < readW*2
    // (N < ~0.67 W) is robust across MSHR counts: more MSHRs parallelize
    // the W cold-miss stream and shrink the absolute margin, but preserved
    // hits stay far cheaper. Fails clearly if preservation breaks (N
    // becomes a cold-miss stream -> readN ~= readW -> 3W < 2W false) or if
    // region-W flushing breaks (W hits -> readW collapses). Bit0: SA mode.
    return (((sum == ref) && (readN * 3 < readW * 2)) ? 2 : 0) |
           (((read_mcachectl() & CACHECTL_FA_MODE) == 0) ? 1 : 0);
}

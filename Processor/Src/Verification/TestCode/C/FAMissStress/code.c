#include "../lib.c"

// Custom Machine Cache Control CSR (see CacheModeToggle)
#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

// Miss-heavy kernel: walks a buffer 4x the FA cache capacity (64 lines
// x 8B = 512B) so nearly every access misses. This is the acceptance
// instrument for eviction reservation (B5): with misses serialized
// (GENUINE MISS requires no other active MSHR), miss-level parallelism
// is 1; with per-MSHR victim reservations, both MSHRs overlap.
#define BUF_BYTES   2048
#define BUF_WORDS   (BUF_BYTES / 4)
#define PASSES      4

static inline unsigned int read_mcachectl(void) {
    unsigned int val;
    asm volatile ("csrr %0, %1" : "=r"(val) : "i"(CSR_MCACHECTL));
    return val;
}

static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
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

volatile unsigned int buf[BUF_WORDS];

// Strided walk touching one word per cache line (8B lines -> stride 2
// words), independent accesses so both MSHRs can be busy at once.
unsigned int Walk(unsigned int seed) {
    unsigned int sum = seed;
    for (int pass = 0; pass < PASSES; pass++) {
        for (int i = 0; i < BUF_WORDS; i += 2) {
            sum += buf[i];
        }
    }
    return sum;
}

int main(void) {
    unsigned int r_sa, r_fa;
    unsigned int c0, c1, c2, c3;
    int dummy;

    // Initialize the buffer (also warms nothing: 4x capacity)
    for (int i = 0; i < BUF_WORDS; i++)
        buf[i] = i * 3 + 1;

    c0 = rdmcycle();
    r_sa = Walk(0);                       // SA-mode misses
    c1 = rdmcycle();

    set_fa_mode();
    dummy = buf[0];                       // absorb the switch flush
    c2 = rdmcycle();

    r_fa = Walk(0);                       // FA-mode misses
    c3 = rdmcycle();

    print_str("SA walk cycles:   "); serial_out_dec(c1 - c0); print_str("\n");
    print_str("Switch cycles:    "); serial_out_dec(c2 - c1); print_str("\n");
    print_str("FA walk cycles:   "); serial_out_dec(c3 - c2); print_str("\n");
    print_str("r_sa: "); serial_out_hex(r_sa); print_str("\n");
    print_str("r_fa: "); serial_out_hex(r_fa); print_str("\n");

    // Bit1: walks agree; bit0: still in FA mode. 3 = pass.
    return ((r_sa == r_fa) ? 2 : 0) |
           ((read_mcachectl() & CACHECTL_FA_MODE) ? 1 : 0);
}

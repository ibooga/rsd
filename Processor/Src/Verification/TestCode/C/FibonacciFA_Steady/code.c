#include "../lib.c"

// Custom Machine Cache Control CSR (see CacheModeToggle)
#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

// Iterations per kernel. State is memory-resident (volatile), so each
// iteration issues real loads/stores through the data cache — this
// measures FA-mode steady-state access cost, not just compute.
#define LOOP_COUNT        2000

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

// Fibonacci with memory-resident state: volatile forces x/y/z/i onto
// the stack, so every iteration loads and stores through the DCache.
unsigned int FibonacciMem(int loop) {
    volatile unsigned int x, y, z;
    volatile int i;
    x = y = 1;
    for (i = 0; i < loop; i++) {
        z = x + y;
        y = x;
        x = z;
    }
    return z;
}

volatile int loopCount = LOOP_COUNT;

int main(void) {
    unsigned int r_sa, r_fa;
    unsigned int c0, c1, c2, c3;
    int dummy;

    c0 = rdmcycle();
    r_sa = FibonacciMem(loopCount);      // kernel in SA mode
    c1 = rdmcycle();

    set_fa_mode();
    // The flush/swap runs in the background; this load stalls until the
    // DCache accepts requests again, so the switch cost is attributed
    // here and not to the FA kernel below.
    dummy = loopCount;
    c2 = rdmcycle();

    r_fa = FibonacciMem(dummy);          // kernel in FA mode
    c3 = rdmcycle();

    print_str("SA kernel cycles:   "); serial_out_dec(c1 - c0); print_str("\n");
    print_str("Mode switch cycles: "); serial_out_dec(c2 - c1); print_str("\n");
    print_str("FA kernel cycles:   "); serial_out_dec(c3 - c2); print_str("\n");
    print_str("r_sa: "); serial_out_hex(r_sa); print_str("\n");
    print_str("r_fa: "); serial_out_hex(r_fa); print_str("\n");

    // Bit 1: kernels agree; bit 0: still in FA mode. 3 = all good.
    return ((r_sa == r_fa) ? 2 : 0) |
           ((read_mcachectl() & CACHECTL_FA_MODE) ? 1 : 0);
}

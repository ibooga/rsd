#include "../lib.c"

// Custom Machine Cache Control CSR (see CacheModeToggle)
#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

// Read mcachectl CSR
static inline unsigned int read_mcachectl(void) {
    unsigned int val;
    asm volatile ("csrr %0, %1" : "=r"(val) : "i"(CSR_MCACHECTL));
    return val;
}

// Switch the hybrid DCache to FA mode (triggers flush + controller swap)
static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

int Fibonacci ( int loop );

int Fibonacci ( int loop ) {
	int i, x, y, z;
	x = y = 1;
	for ( i = 0; i < loop; i++) {
		z = x + y;
		y = x;
		x = z;
	}
	return z;
}

// The loop count lives in memory (volatile) so the computation really
// executes at runtime and generates data-cache traffic in FA mode,
// rather than being constant-folded by the compiler.
volatile int loopCount = 20;

int main() {
	int ret;
	set_fa_mode();
	ret = Fibonacci(loopCount);
	// Return the Fibonacci result only if the cache is still in FA mode;
	// a wrong mode returns 0 so the register check fails loudly.
	return (read_mcachectl() & CACHECTL_FA_MODE) ? ret + 1 : 0;
}

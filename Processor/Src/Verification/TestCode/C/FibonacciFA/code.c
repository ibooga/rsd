#include "../lib.c"
#include "../cachectl.h"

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

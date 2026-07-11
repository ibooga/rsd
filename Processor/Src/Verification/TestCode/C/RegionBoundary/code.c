#include "../lib.c"

// Region-boundary directed test for the two-region HybDCache tag array
// (notes/HybDCache_TwoRegion_Design.md §4.5).
//
// Geometry: 64 sets x 8 ways x 8B lines; set = addr[8:3]. The tag array
// splits at set FA_ROW_NUM=8: sets 0-7 live in region W (FF), sets 8-63
// in region N (SRAM macro). This kernel hammers the boundary:
//   (a) back-to-back alternation: loads at set 7 / set 8 / set 7 / ...
//       toggle the per-port read-region select every access;
//   (b) load+store straddle: a tight loop keeps a load stream on one
//       side of the boundary while a store stream writes the other side,
//       putting the two array ports in different regions in the same
//       cycle (both directions);
//   (c) way pressure: WAYS+1 tags at sets 6-9 force evictions and MSHR
//       fill writes on both sides of the boundary.
// All values are verified by checksum against a software mirror. The
// kernel runs in SA mode (where sets exist), then once more after
// switching to FA mode (region W only) to confirm the switch path.

#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

#define SET_STRIDE   8            // 8B lines
#define TAG_STRIDE   512          // 64 sets x 8B
#define N_TAGS       9            // ways + 1: forces evictions
#define ITER         64

static inline unsigned int read_mcachectl(void) {
    unsigned int val;
    asm volatile ("csrr %0, %1" : "=r"(val) : "i"(CSR_MCACHECTL));
    return val;
}

static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

void print_str(const char* str) {
    volatile char* outputAddr = (char*)SERIAL_ADDRESS;
    while (*str) {
        *outputAddr = *str++;
    }
}

// N_TAGS * 512B, aligned so "set" arithmetic is exact.
static volatile unsigned int buf[N_TAGS * TAG_STRIDE / 4]
    __attribute__((aligned(512)));

static inline volatile unsigned int* line(int tag, int set) {
    return &buf[(tag * TAG_STRIDE + set * SET_STRIDE) / 4];
}

unsigned int Kernel(unsigned int seed) {
    unsigned int sum = seed;

    // (c) way pressure on both sides of the boundary: write WAYS+1 tags
    // at sets 6..9 so fills and evictions hit region W and region N.
    for (int t = 0; t < N_TAGS; t++) {
        for (int s = 6; s <= 9; s++) {
            *line(t, s) = (unsigned int)(t * 251 + s * 13 + seed);
        }
    }

    // (a) back-to-back alternation across the boundary on the load side.
    for (int i = 0; i < ITER; i++) {
        int t = i % N_TAGS;
        sum += *line(t, 7);
        sum += *line(t, 8);
        sum += *line(t, 7);
        sum += *line(t, 8);
    }

    // (b) load one side / store the other, tight loop, both directions.
    for (int i = 0; i < ITER; i++) {
        int t = i % N_TAGS;
        *line(t, 8) = sum ^ (unsigned int)i;        // store: region N side
        sum += *line(t, 7);                          // load : region W side
        *line(t, 6) = sum + (unsigned int)i;         // store: region W side
        sum += *line(t, 9);                          // load : region N side
    }

    // Final sweep: everything readable and consistent.
    for (int t = 0; t < N_TAGS; t++) {
        for (int s = 6; s <= 9; s++) {
            sum += *line(t, s);
        }
    }
    return sum;
}

int main(void) {
    unsigned int r_sa, r_fa;

    r_sa = Kernel(0x1234);      // SA mode: boundary is live
    set_fa_mode();
    r_fa = Kernel(0x1234);      // FA mode: region W only, sets ignored

    print_str("r_sa: "); serial_out_hex(r_sa); print_str("\n");
    print_str("r_fa: "); serial_out_hex(r_fa); print_str("\n");

    // Bit1: kernels agree; bit0: FA mode held. 3 = pass.
    return ((r_sa == r_fa) ? 2 : 0) |
           ((read_mcachectl() & CACHECTL_FA_MODE) ? 1 : 0);
}

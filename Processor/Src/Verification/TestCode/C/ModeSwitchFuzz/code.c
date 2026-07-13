#include "../lib.c"

// ModeSwitchFuzz: LFSR-randomized interleaving of loads, stores, mode
// switches, FENCE.I, and back-to-back mcachectl toggles, each load
// verified against a software mirror.
//
// !!! INVESTIGATION ARTIFACT — CURRENTLY REPRODUCES AN OPEN BUG !!!
// At OPS=3000, HOTN=72 this HANGS on the default HYB build: the fuzzer
// found a real FA store-miss pipeline deadlock -- a store misses in FA
// mode and stalls in StoreCommitter watching the WRONG (idle) MSHR, so
// its writeback never completes; cache + pipeline freeze. Deliberately
// NOT wired into HYB_TESTS/FA_TESTS until fixed (it would hang the
// suite). Reduce OPS/HOTN for a passing run in other experiments.
//
// ROOT CAUSE + FIX STATUS: notes/FA_StoreMiss_Deadlock.md. In short:
// StoreCommitter's storeMSHRID / headStoreHasAllocatedMSHRPipeReg
// tracking desyncs, and the completion test is a one-cycle edge. TWO
// fix attempts were measured and REJECTED (see the notes' table):
//   - atomic MSHR-id latch alone: clean at OPS=1500 but STILL hangs at
//     3000 (residual desync);
//   - + release-the-store-on-INVALID: removes the hang but SILENTLY
//     CORRUPTS DATA (0 -> 6 fails at OPS=1500) because it releases a
//     store watching a wrong idle MSHR, dropping its real writeback.
// No RTL was committed: turning a detectable hang into silent data
// corruption is a regression. The real fix must make storeMSHRID
// robustly identify the head store's live MSHR (atomic latch is a
// start but insufficient) -- a focused effort, start from a Kanata log
// at the freeze. DO NOT "fix" this by releasing the store on INVALID.
//
// If this test starts PASSING at OPS=3000/HOTN=72, the deadlock is
// fixed AND no data mismatches remain -- wire it into HYB_TESTS/
// FA_TESTS as a gating regression at that point.
//
// The interleaving-specific bugs this campaign has found (fence-park
// deadlock, store-drain mode crossing, lost mode-change, FA
// store-vs-fill loss, and this store-miss deadlock) all lived in
// orderings no directed test constructed; a deterministic random walk
// sweeps that space. Working set ~2x FA capacity (FA evicts), spans
// both tag regions. The always-on duplicate-copy invariant (validation
// 2) runs underneath. Geometry-portable: switches are inert in pure-FA/
// SA builds but the data-integrity check still holds.

#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)
#define NLINES            128          // 1 KB = 2x FA capacity (64)
#define HOTLO             28           // hot window [HOTLO, HOTLO+HOTN):
#define HOTN              72           // 72 lines, just over FA capacity
                                       // (64) -> constant FA eviction, so
                                       // stores race with fills (the
                                       // store-vs-fill interleaving).
#define OPS               3000

static unsigned int rng_state = 0xACE12345u;
static unsigned int rng(void) {        // xorshift32, deterministic
    unsigned int x = rng_state;
    x ^= x << 13; x ^= x >> 17; x ^= x << 5;
    rng_state = x;
    return x;
}

static inline unsigned int read_mcachectl(void) {
    unsigned int v; asm volatile ("csrr %0, %1" : "=r"(v) : "i"(CSR_MCACHECTL)); return v;
}
static inline void set_fa_mode(void)   { asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE)); }
static inline void clear_fa_mode(void) { asm volatile ("csrc %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE)); }
static inline void fence_i(void)       { asm volatile (".word 0x0000100F" ::: "memory"); }  // march lacks zifencei

void print_str(const char* s) {
    volatile char* o = (char*)SERIAL_ADDRESS;
    while (*s) *o = *s++;
}

// buf: one word per line (stride 2 words = 8B lines). mirror is a
// SEPARATE array (different addresses), so a store lost in buf but not
// in mirror -- the fa4-class bug -- shows as a load mismatch.
static volatile unsigned int buf[NLINES * 2];
static unsigned int mirror[NLINES];

static inline unsigned int mkval(int idx, unsigned int seq) {
    return ((unsigned int)idx << 20) ^ (seq * 2654435761u);
}

int main(void) {
    unsigned int fails = 0;
    int firstFailIdx = -1;
    unsigned int firstGot = 0, firstExp = 0;
    unsigned int seq = 1;

    // Prime every line; sync the mirror.
    for (int i = 0; i < NLINES; i++) {
        unsigned int v = mkval(i, seq++);
        buf[i * 2] = v;
        mirror[i] = v;
    }

    for (int op = 0; op < OPS; op++) {
        unsigned int r = rng();
        unsigned int kind = r & 0xF;
        // 3/4 of accesses fall in the hot window (temporal locality +
        // near-capacity thrash); 1/4 span the full buffer.
        int idx = (r & 0x30) != 0
                    ? HOTLO + (int)((r >> 6) % HOTN)
                    : (int)((r >> 6) % NLINES);

        if (kind < 5) {                    // LOAD + verify (5/16)
            unsigned int got = buf[idx * 2];
            if (got != mirror[idx] && firstFailIdx < 0) {
                firstFailIdx = idx; firstGot = got; firstExp = mirror[idx];
            }
            if (got != mirror[idx]) fails++;
        }
        else if (kind < 12) {              // STORE (7/16, store-heavy)
            unsigned int v = mkval(idx, seq++);
            buf[idx * 2] = v;
            mirror[idx] = v;
        }
        else if (kind < 14) {              // MODE TOGGLE (2/16)
            if (read_mcachectl() & CACHECTL_FA_MODE) clear_fa_mode();
            else                                     set_fa_mode();
        }
        else if (kind == 14) {             // FENCE.I (1/16)
            fence_i();
        }
        else {                             // BACK-TO-BACK toggle (1/16)
            set_fa_mode(); clear_fa_mode();   // lost-mode-change stress
        }
    }

    // Settle to a known mode, then full verification sweep.
    clear_fa_mode();
    fence_i();
    for (int i = 0; i < NLINES; i++) {
        unsigned int got = buf[i * 2];
        if (got != mirror[i]) {
            if (firstFailIdx < 0) { firstFailIdx = i; firstGot = got; firstExp = mirror[i]; }
            fails++;
        }
    }

    print_str("ops: "); serial_out_dec(OPS); print_str("\n");
    print_str("fails: "); serial_out_dec(fails); print_str("\n");
    if (firstFailIdx >= 0) {
        print_str("first fail idx "); serial_out_dec((unsigned)firstFailIdx);
        print_str(" got "); serial_out_hex(firstGot);
        print_str(" exp "); serial_out_hex(firstExp); print_str("\n");
    }

    // Bit1: no mismatches. Bit0: ended in SA mode (settle worked).
    return ((fails == 0) ? 2 : 0) |
           (((read_mcachectl() & CACHECTL_FA_MODE) == 0) ? 1 : 0);
}

#include "../lib.c"

//
// HybDCache FA-mode stress test
//
// Exercises: cache capacity overflow, LRU evictions, dirty writeback,
// MSHR contention, search FSM, and store-after-eviction.
//
// FA cache geometry: 8 ways x 8 rows = 64 entries, 8-byte lines
// Total capacity: 512 bytes
//

#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

#define LINE_SIZE   8     // bytes per cache line
#define FA_ENTRIES  64    // 8 ways x 8 rows
#define FA_CAPACITY (FA_ENTRIES * LINE_SIZE)  // 512 bytes

void print_str(const char* str) {
    volatile char* outputAddr = (char*)SERIAL_ADDRESS;
    while (*str) {
        *outputAddr = *str++;
    }
}

static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

static inline void set_sa_mode(void) {
    asm volatile ("csrc %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

// Large array: 3x FA capacity to trigger many evictions.
// Aligned to cache line size. Each cache line holds one uint64_t (8 bytes).
// Using uint32_t pairs at LINE_SIZE stride to ensure each access
// targets a distinct cache line.
#define TOTAL_LINES 192  // 3x FA capacity
volatile uint32_t big_array[TOTAL_LINES * (LINE_SIZE / sizeof(uint32_t))]
    __attribute__ ((aligned (LINE_SIZE)));

// Helper: write a known value to cache line 'line_idx'
static inline void write_line(int line_idx, uint32_t val) {
    big_array[line_idx * (LINE_SIZE / sizeof(uint32_t))] = val;
}

// Helper: read value from cache line 'line_idx'
static inline uint32_t read_line(int line_idx) {
    return big_array[line_idx * (LINE_SIZE / sizeof(uint32_t))];
}

int errors = 0;

void check_line(int phase, int line_idx, uint32_t expected) {
    uint32_t actual = read_line(line_idx);
    if (actual != expected) {
        print_str("  ERR P");
        serial_out_dec(phase);
        print_str(" L");
        serial_out_dec(line_idx);
        print_str(" exp=");
        serial_out_hex(expected);
        print_str(" got=");
        serial_out_hex(actual);
        print_str("\n");
        errors++;
    }
}

int main(void) {

    // =============================================
    // Phase 1: Switch to FA mode
    // =============================================
    print_str("P1:SA->FA\n");
    set_fa_mode();

    // =============================================
    // Phase 2: Fill entire FA cache (64 lines)
    // Write a unique value to each of the first 64 cache lines.
    // These should all fit in the FA cache without evictions.
    // =============================================
    print_str("P2:fill-64\n");
    for (int i = 0; i < FA_ENTRIES; i++)
        write_line(i, 0xFA00 + i);

    // Read back all 64 — should all hit
    for (int i = 0; i < FA_ENTRIES; i++)
        check_line(2, i, 0xFA00 + i);

    // =============================================
    // Phase 3: Overflow — write 8 more lines (lines 64-71)
    // These MUST evict 8 LRU entries from the FA cache.
    // The evicted entries' dirty data must be written back to memory.
    // =============================================
    print_str("P3:overflow\n");
    for (int i = FA_ENTRIES; i < FA_ENTRIES + 8; i++)
        write_line(i, 0xFB00 + i);

    // Read the new lines — should hit
    for (int i = FA_ENTRIES; i < FA_ENTRIES + 8; i++)
        check_line(3, i, 0xFB00 + i);

    // =============================================
    // Phase 4: Read evicted lines
    // Lines 0-7 were the LRU entries (written first, never touched since).
    // They were evicted by Phase 3. Reading them now should:
    //   - Miss in the FA cache
    //   - Fetch from memory (where dirty writeback placed them)
    //   - Return the correct values (0xFA00 + i)
    // This tests that the LRU eviction correctly wrote dirty data to memory.
    // =============================================
    print_str("P4:evicted\n");
    for (int i = 0; i < 8; i++)
        check_line(4, i, 0xFA00 + i);

    // =============================================
    // Phase 5: Large sequential scan (3x capacity)
    // Write all 192 lines. This causes ~128 evictions.
    // Then read everything back — each read misses and fetches from memory.
    // =============================================
    print_str("P5:scan-wr\n");
    for (int i = 0; i < TOTAL_LINES; i++)
        write_line(i, 0xCC00 + i);

    // Now read back everything. Only the last 64 lines are in cache.
    // Lines 0-127 must come from memory (dirty writeback during eviction).
    print_str("P5:scan-rd\n");
    for (int i = 0; i < TOTAL_LINES; i++)
        check_line(5, i, 0xCC00 + i);

    // =============================================
    // Phase 6: Store-after-eviction pattern
    // Write to lines that were just evicted, verify they're re-fetched
    // and merged correctly.
    // =============================================
    print_str("P6:store-evict\n");
    // Fill cache with lines 0-63
    for (int i = 0; i < FA_ENTRIES; i++)
        write_line(i, 0xDD00 + i);
    // Access lines 64-127 to evict 0-63
    for (int i = FA_ENTRIES; i < FA_ENTRIES * 2; i++)
        write_line(i, 0xEE00 + i);
    // Now WRITE to evicted lines 0-63 again (store-after-eviction)
    for (int i = 0; i < FA_ENTRIES; i++)
        write_line(i, 0xFF00 + i);
    // Read back lines 0-63 — should have the latest values
    for (int i = 0; i < FA_ENTRIES; i++)
        check_line(6, i, 0xFF00 + i);
    // Also verify lines 64-127 were evicted correctly
    for (int i = FA_ENTRIES; i < FA_ENTRIES * 2; i++)
        check_line(6, i, 0xEE00 + i);

    // =============================================
    // Phase 7: Interleaved load/store (MSHR contention)
    // Alternating reads and writes to different lines to stress
    // the 2-MSHR pipeline.
    // =============================================
    print_str("P7:interleave\n");
    // First, fill with known data
    for (int i = 0; i < FA_ENTRIES; i++)
        write_line(i, 0xA100 + i);
    // Evict all by touching lines 64+
    for (int i = FA_ENTRIES; i < FA_ENTRIES * 2; i++)
        (void)read_line(i);  // just load to fill cache, evicting 0-63
    // Now interleave: read line i, write line i+1, across evicted range
    for (int i = 0; i < 32; i += 2) {
        check_line(7, i, 0xA100 + i);         // load miss → MSHR
        write_line(i + 1, 0xB100 + i + 1);    // store miss → MSHR
    }
    // Verify the stores landed correctly
    for (int i = 1; i < 32; i += 2)
        check_line(7, i, 0xB100 + i);

    // =============================================
    // Phase 8: Switch back to SA mode and verify data
    // Tests that FA dirty data is flushed correctly on FA->SA switch.
    // =============================================
    print_str("P8:FA->SA\n");
    // Write fresh data in FA mode
    for (int i = 0; i < 32; i++)
        write_line(i, 0x8800 + i);
    // Switch to SA
    set_sa_mode();
    // Read back in SA mode — data should come from memory (post-flush)
    print_str("P8:SA-verify\n");
    for (int i = 0; i < 32; i++)
        check_line(8, i, 0x8800 + i);

    // Report
    if (errors == 0) {
        print_str("PASS\n");
    } else {
        print_str("FAIL:");
        serial_out_dec(errors);
        print_str("\n");
    }

    asm volatile ("addi x11, %0, 0" : : "r" (errors));
    return 0;
}

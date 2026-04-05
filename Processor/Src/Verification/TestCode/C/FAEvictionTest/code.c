#include "../lib.c"

// FA eviction stress test — runs in whatever cache mode is compiled.
// Tests store-after-eviction pattern that triggers eviction target collision.

#define LINE_SIZE   8
#define FA_ENTRIES  64   // 8 ways x 8 rows
#define TOTAL_LINES 192

void print_str(const char* str) {
    volatile char* outputAddr = (char*)SERIAL_ADDRESS;
    while (*str) {
        *outputAddr = *str++;
    }
}

volatile uint32_t big_array[TOTAL_LINES * (LINE_SIZE / sizeof(uint32_t))]
    __attribute__ ((aligned (LINE_SIZE)));

static inline void write_line(int line_idx, uint32_t val) {
    big_array[line_idx * (LINE_SIZE / sizeof(uint32_t))] = val;
}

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
    // Store-after-eviction: fill, evict, re-store, verify both sets
    print_str("T1:fill\n");
    for (int i = 0; i < FA_ENTRIES; i++)
        write_line(i, 0xDD00 + i);

    print_str("T2:evict\n");
    for (int i = FA_ENTRIES; i < FA_ENTRIES * 2; i++)
        write_line(i, 0xEE00 + i);

    print_str("T3:re-store\n");
    for (int i = 0; i < FA_ENTRIES; i++)
        write_line(i, 0xFF00 + i);

    print_str("T4:verify-new\n");
    for (int i = 0; i < FA_ENTRIES; i++)
        check_line(4, i, 0xFF00 + i);

    print_str("T5:verify-evicted\n");
    for (int i = FA_ENTRIES; i < FA_ENTRIES * 2; i++)
        check_line(5, i, 0xEE00 + i);

    if (errors == 0) print_str("PASS\n");
    else { print_str("FAIL:"); serial_out_dec(errors); print_str("\n"); }

    asm volatile ("addi x11, %0, 0" : : "r" (errors));
    return 0;
}

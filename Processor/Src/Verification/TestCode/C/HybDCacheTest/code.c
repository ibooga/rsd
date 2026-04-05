#include "../lib.c"

// Custom Machine Cache Control CSR
#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

#define DCACHE_LINE_BYTE_NUM 8
#define ALIGNED_SIZE         (DCACHE_LINE_BYTE_NUM * 64)  // 64 sets
#define NUM_ENTRIES          32  // test entries

void print_str(const char* str) {
    volatile char* outputAddr = (char*)SERIAL_ADDRESS;
    while (*str) {
        *outputAddr = *str++;
    }
}

static inline unsigned int read_mcachectl(void) {
    unsigned int val;
    asm volatile ("csrr %0, %1" : "=r"(val) : "i"(CSR_MCACHECTL));
    return val;
}

static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

static inline void set_sa_mode(void) {
    asm volatile ("csrc %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

// Test array - aligned to cache line boundaries
volatile uint32_t test_data[NUM_ENTRIES] __attribute__ ((aligned (DCACHE_LINE_BYTE_NUM)));

int check_data(int phase, int expected_base) {
    int errors = 0;
    for (int i = 0; i < NUM_ENTRIES; i++) {
        uint32_t expected = expected_base + i;
        uint32_t actual = test_data[i];
        if (actual != expected) {
            print_str("  ERR P");
            serial_out_dec(phase);
            print_str(" i=");
            serial_out_dec(i);
            print_str(" exp=");
            serial_out_hex(expected);
            print_str(" got=");
            serial_out_hex(actual);
            print_str("\n");
            errors++;
        }
    }
    return errors;
}

int main(void) {
    int errors = 0;

    // Phase 1: SA mode - write initial data
    print_str("P1:SA-write\n");
    for (int i = 0; i < NUM_ENTRIES; i++) {
        test_data[i] = 0xA000 + i;
    }
    errors += check_data(1, 0xA000);

    // Phase 2: Switch to FA mode
    print_str("P2:SA->FA\n");
    set_fa_mode();

    // Phase 3: FA mode - read SA-written data (tests flush writeback)
    print_str("P3:FA-read\n");
    errors += check_data(3, 0xA000);

    // Phase 4: FA mode - write new data
    print_str("P4:FA-write\n");
    for (int i = 0; i < NUM_ENTRIES; i++)
        test_data[i] = 0xB000 + i;
    errors += check_data(4, 0xB000);

    // Phase 5: FA mode - stress (multiple overwrites)
    print_str("P5:FA-stress\n");
    for (int j = 0; j < 4; j++)
        for (int i = 0; i < NUM_ENTRIES; i++)
            test_data[i] = 0xC000 + j * 0x100 + i;
    errors += check_data(5, 0xC300);

    // Phase 6: Switch back to SA mode
    print_str("P6:FA->SA\n");
    set_sa_mode();

    // Phase 7: SA mode - read FA-written data (tests FA flush writeback)
    print_str("P7:SA-read\n");
    errors += check_data(7, 0xC300);

    // Phase 8: SA mode - write and verify
    print_str("P8:SA-write2\n");
    for (int i = 0; i < NUM_ENTRIES; i++)
        test_data[i] = 0xD000 + i;
    errors += check_data(8, 0xD000);

    // Report results
    if (errors == 0) {
        print_str("PASS\n");
    } else {
        print_str("FAIL:");
        serial_out_dec(errors);
        print_str("\n");
    }

    // Store result in x11 for register check
    asm volatile ("addi x11, %0, 0" : : "r" (errors));

    return 0;
}

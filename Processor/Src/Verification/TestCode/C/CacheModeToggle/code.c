#include "../lib.c"

// Custom Machine Cache Control CSR
#define CSR_MCACHECTL     0x7C0
#define CACHECTL_FA_MODE  (1 << 0)

// Helper to print a string
void print_str(const char* str) {
    volatile char* outputAddr = (char*)SERIAL_ADDRESS;
    while (*str) {
        *outputAddr = *str++;
    }
}

// Read mcachectl CSR
static inline unsigned int read_mcachectl(void) {
    unsigned int val;
    asm volatile ("csrr %0, %1" : "=r"(val) : "i"(CSR_MCACHECTL));
    return val;
}

// Set FA mode (fully-associative)
static inline void set_fa_mode(void) {
    asm volatile ("csrs %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

// Set SA mode (set-associative)
static inline void set_sa_mode(void) {
    asm volatile ("csrc %0, %1" :: "i"(CSR_MCACHECTL), "i"(CACHECTL_FA_MODE));
}

int main(void) {
    // Print message #1
    print_str("(#1) Initial state, mode=");
    serial_out_dec(read_mcachectl());
    print_str("\n");

    // Toggle to FA mode
    print_str("Switching to FA mode...\n");
    set_fa_mode();

    // Print message #2
    print_str("(#2) After FA toggle, mode=");
    serial_out_dec(read_mcachectl());
    print_str("\n");

    // Toggle back to SA mode
    print_str("Switching to SA mode...\n");
    set_sa_mode();

    // Print message #3
    print_str("(#3) After SA toggle, mode=");
    serial_out_dec(read_mcachectl());
    print_str("\n");

    print_str("Done!\n");

    return 0;
}

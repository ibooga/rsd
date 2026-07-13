#include "../lib.c"
#include "../cachectl.h"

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

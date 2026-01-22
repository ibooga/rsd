// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// ICache Basic Tests (I1-I4)
//
// Tests fundamental ICache behavior
//

task automatic run_icache_basic_tests();
    print_group_header("ICache Basic Tests");

    test_I1_cold_cache_miss();
    test_I2_hit_after_fill();
    test_I3_same_line_hit();
    test_I4_different_line();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// I1: Cold cache read miss
// ---------------------------------------------------------------------------
task automatic test_I1_cold_cache_miss();
    logic [FETCH_WIDTH-1:0] hit;
    InsnPath data[FETCH_WIDTH];

    icache_read(32'h00004000, hit, data);

    if (hit[0] == FALSE)
        report_pass("I1", "ICache cold miss");
    else
        report_fail("I1", "ICache cold miss", "Expected miss, got hit");

    wait_for_fill();
endtask

// ---------------------------------------------------------------------------
// I2: Read hit after fill
// ---------------------------------------------------------------------------
task automatic test_I2_hit_after_fill();
    logic [FETCH_WIDTH-1:0] hit;
    InsnPath data[FETCH_WIDTH];

    icache_read(32'h00004000, hit, data);

    if (hit[0] == TRUE) begin
        report_pass("I2", "ICache hit after fill");
        `ifdef TEST_VERBOSE
            $display("        icReadDataOut[0] = 0x%08h", data[0]);
            $display("        icReadDataOut[1] = 0x%08h", data[1]);
        `endif
    end
    else begin
        report_fail("I2", "ICache hit after fill", "Expected hit, got miss");
    end
endtask

// ---------------------------------------------------------------------------
// I3: Same line hit (different offset)
// ---------------------------------------------------------------------------
task automatic test_I3_same_line_hit();
    logic [FETCH_WIDTH-1:0] hit;
    InsnPath data[FETCH_WIDTH];

    // Access different word in same line
    icache_read(32'h00004004, hit, data);

    if (hit[0] == TRUE)
        report_pass("I3", "ICache same line hit");
    else
        report_fail("I3", "ICache same line hit",
                    "Same line should hit but got miss");
endtask

// ---------------------------------------------------------------------------
// I4: Different line (miss then hit)
// ---------------------------------------------------------------------------
task automatic test_I4_different_line();
    logic [FETCH_WIDTH-1:0] hit;
    InsnPath data[FETCH_WIDTH];

    // Access new line - should miss
    icache_read(32'h00004040, hit, data);

    if (hit[0] == FALSE) begin
        report_pass("I4a", "ICache different line miss");
    end
    else begin
        report_fail("I4a", "ICache different line miss",
                    "New line should miss but got hit");
    end

    wait_for_fill();

    // Now should hit
    icache_read(32'h00004040, hit, data);

    if (hit[0] == TRUE) begin
        report_pass("I4b", "ICache different line hit after fill");
        `ifdef TEST_VERBOSE
            $display("        icReadDataOut[0] = 0x%08h", data[0]);
        `endif
    end
    else begin
        report_fail("I4b", "ICache different line hit after fill",
                    "Should hit after fill but got miss");
    end
endtask

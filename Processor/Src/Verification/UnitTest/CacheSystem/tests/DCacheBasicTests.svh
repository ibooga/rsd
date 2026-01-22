// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache Basic Tests (D1-D5)
//
// Tests fundamental read/write/hit/miss behavior
//

task automatic run_dcache_basic_tests();
    print_group_header("DCache Basic Tests");

    test_D1_cold_cache_read_miss();
    test_D2_read_hit_after_fill();
    test_D3_write_hit();
    test_D4_read_after_write();
    test_D5_different_line_access();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// D1: Cold cache read miss
// ---------------------------------------------------------------------------
task automatic test_D1_cold_cache_read_miss();
    logic hit;
    DCacheLinePath data;

    dcache_read(0, 32'h00000000, hit, data);

    if (hit == FALSE)
        report_pass("D1", "Cold cache read miss");
    else
        report_fail("D1", "Cold cache read miss", "Expected miss, got hit");

    // Wait for fill to complete for subsequent tests
    wait_for_fill();
endtask

// ---------------------------------------------------------------------------
// D2: Read hit after fill
// ---------------------------------------------------------------------------
task automatic test_D2_read_hit_after_fill();
    logic hit;
    DCacheLinePath data;

    dcache_read(0, 32'h00000000, hit, data);

    if (hit == TRUE)
        report_pass("D2", "Read hit after fill");
    else
        report_fail("D2", "Read hit after fill",
                    $sformatf("Expected hit, got miss (busy=%b)", dcReadBusy[0]));
endtask

// ---------------------------------------------------------------------------
// D3: Write hit to cached line
// ---------------------------------------------------------------------------
task automatic test_D3_write_hit();
    logic hit;

    dcache_write_full(32'h00000000, 64'hDEADBEEF_CAFEBABE, hit);

    if (hit == TRUE)
        report_pass("D3", "Write hit to cached line");
    else
        report_fail("D3", "Write hit to cached line",
                    $sformatf("Expected write hit, got miss"));

    // Small delay for write to complete
    repeat(5) @(posedge clk);
endtask

// ---------------------------------------------------------------------------
// D4: Read after write (verify data)
// ---------------------------------------------------------------------------
task automatic test_D4_read_after_write();
    logic hit;
    DCacheLinePath data;

    dcache_read(0, 32'h00000000, hit, data);

    if (hit == FALSE) begin
        report_fail("D4", "Read after write", "Expected hit, got miss");
    end
    else if (data == 64'hDEADBEEF_CAFEBABE) begin
        report_pass("D4", "Read after write - data matches");
    end
    else begin
        report_fail("D4", "Read after write",
                    $sformatf("Data mismatch: expected 0xDEADBEEFCAFEBABE, got 0x%016h", data));
    end
endtask

// ---------------------------------------------------------------------------
// D5: Access different cache line (miss then hit)
// ---------------------------------------------------------------------------
task automatic test_D5_different_line_access();
    logic hit;
    DCacheLinePath data;

    // First access - should miss
    dcache_read(0, 32'h00000100, hit, data);

    if (hit == TRUE) begin
        report_fail("D5a", "Different line - initial miss",
                    "Expected miss on first access, got hit");
    end
    else begin
        report_pass("D5a", "Different line - initial miss");
    end

    // Wait for fill
    wait_for_fill();

    // Second access - should hit
    dcache_read(0, 32'h00000100, hit, data);

    if (hit == TRUE)
        report_pass("D5b", "Different line - hit after fill");
    else
        report_fail("D5b", "Different line - hit after fill",
                    "Expected hit after fill, got miss");
endtask

// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache Data Integrity Tests (D46-D52)
//
// Tests data pattern storage and retrieval
//

task automatic run_dcache_integrity_tests();
    print_group_header("DCache Data Integrity Tests");

    test_D46_all_zeros();
    test_D47_all_ones();
    test_D48_checkerboard();
    test_D49_inverse_checkerboard();
    test_D50_walking_ones();
    test_D51_walking_zeros();
    test_D52_unique_per_address();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// D46: All zeros pattern
// ---------------------------------------------------------------------------
task automatic test_D46_all_zeros();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00011000;
    automatic DCacheLinePath pattern = pattern_zeros();

    dcache_fill_line(0, addr);
    dcache_write_full(addr, pattern, hit);
    dcache_read(0, addr, hit, data);

    if (hit && data == pattern)
        report_pass("D46", "All zeros pattern");
    else
        report_fail("D46", "All zeros pattern",
                    $sformatf("Expected 0x%016h, got 0x%016h", pattern, data));
endtask

// ---------------------------------------------------------------------------
// D47: All ones pattern
// ---------------------------------------------------------------------------
task automatic test_D47_all_ones();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00011008;
    automatic DCacheLinePath pattern = pattern_ones();

    dcache_fill_line(0, addr);
    dcache_write_full(addr, pattern, hit);
    dcache_read(0, addr, hit, data);

    if (hit && data == pattern)
        report_pass("D47", "All ones pattern");
    else
        report_fail("D47", "All ones pattern",
                    $sformatf("Expected 0x%016h, got 0x%016h", pattern, data));
endtask

// ---------------------------------------------------------------------------
// D48: Checkerboard pattern (0xAA...)
// ---------------------------------------------------------------------------
task automatic test_D48_checkerboard();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00011100;
    automatic DCacheLinePath pattern = pattern_checkerboard();

    dcache_fill_line(0, addr);
    dcache_write_full(addr, pattern, hit);
    dcache_read(0, addr, hit, data);

    if (hit && data == pattern)
        report_pass("D48", "Checkerboard pattern (0xAA)");
    else
        report_fail("D48", "Checkerboard pattern (0xAA)",
                    $sformatf("Expected 0x%016h, got 0x%016h", pattern, data));
endtask

// ---------------------------------------------------------------------------
// D49: Inverse checkerboard pattern (0x55...)
// ---------------------------------------------------------------------------
task automatic test_D49_inverse_checkerboard();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00011108;
    automatic DCacheLinePath pattern = pattern_inv_checkerboard();

    dcache_fill_line(0, addr);
    dcache_write_full(addr, pattern, hit);
    dcache_read(0, addr, hit, data);

    if (hit && data == pattern)
        report_pass("D49", "Inverse checkerboard (0x55)");
    else
        report_fail("D49", "Inverse checkerboard (0x55)",
                    $sformatf("Expected 0x%016h, got 0x%016h", pattern, data));
endtask

// ---------------------------------------------------------------------------
// D50: Walking ones pattern
// ---------------------------------------------------------------------------
task automatic test_D50_walking_ones();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath base_addr = 32'h00011200;
    int passed = 0;
    int tested = 0;

    // Test a subset of bit positions (testing all 64 would be slow)
    automatic int test_bits[] = '{0, 7, 15, 23, 31, 32, 47, 63};

    for (int i = 0; i < test_bits.size(); i++) begin
        automatic int bit_pos = test_bits[i];
        automatic PhyAddrPath addr = base_addr + (i * 32'h10);
        automatic DCacheLinePath pattern = pattern_walking_one(bit_pos);

        dcache_fill_line(0, addr);
        dcache_write_full(addr, pattern, hit);
        dcache_read(0, addr, hit, data);

        tested++;
        if (hit && data == pattern) begin
            passed++;
        end
        else begin
            `ifdef TEST_VERBOSE
                $display("        Bit %0d: expected 0x%016h, got 0x%016h", bit_pos, pattern, data);
            `endif
        end
    end

    if (passed == tested)
        report_pass("D50", $sformatf("Walking ones: %0d/%0d positions", passed, tested));
    else
        report_fail("D50", $sformatf("Walking ones: %0d/%0d positions", passed, tested),
                    "Some bit positions failed");
endtask

// ---------------------------------------------------------------------------
// D51: Walking zeros pattern
// ---------------------------------------------------------------------------
task automatic test_D51_walking_zeros();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath base_addr = 32'h00011300;
    int passed = 0;
    int tested = 0;

    automatic int test_bits[] = '{0, 7, 15, 23, 31, 32, 47, 63};

    for (int i = 0; i < test_bits.size(); i++) begin
        automatic int bit_pos = test_bits[i];
        automatic PhyAddrPath addr = base_addr + (i * 32'h10);
        automatic DCacheLinePath pattern = pattern_walking_zero(bit_pos);

        dcache_fill_line(0, addr);
        dcache_write_full(addr, pattern, hit);
        dcache_read(0, addr, hit, data);

        tested++;
        if (hit && data == pattern) passed++;
    end

    if (passed == tested)
        report_pass("D51", $sformatf("Walking zeros: %0d/%0d positions", passed, tested));
    else
        report_fail("D51", $sformatf("Walking zeros: %0d/%0d positions", passed, tested),
                    "Some bit positions failed");
endtask

// ---------------------------------------------------------------------------
// D52: Unique pattern per address (detect aliasing)
// ---------------------------------------------------------------------------
task automatic test_D52_unique_per_address();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath base_addr = 32'h00011400;
    automatic int num_addresses = 8;
    int verified = 0;

    // Write unique patterns
    for (int i = 0; i < num_addresses; i++) begin
        automatic PhyAddrPath addr = base_addr + (i * 32'h10);
        automatic DCacheLinePath pattern = pattern_from_addr(addr);

        dcache_fill_line(0, addr);
        dcache_write_full(addr, pattern, hit);
    end

    // Small delay
    repeat(10) @(posedge clk);

    // Read back and verify each has unique pattern
    for (int i = 0; i < num_addresses; i++) begin
        automatic PhyAddrPath addr = base_addr + (i * 32'h10);
        automatic DCacheLinePath expected = pattern_from_addr(addr);

        dcache_read(0, addr, hit, data);

        if (hit && data == expected) begin
            verified++;
        end
        else begin
            `ifdef TEST_VERBOSE
                $display("        Addr 0x%08h: expected 0x%016h, got 0x%016h",
                         addr, expected, data);
            `endif
        end
    end

    if (verified == num_addresses)
        report_pass("D52", $sformatf("Unique patterns: %0d/%0d verified", verified, num_addresses));
    else
        report_fail("D52", $sformatf("Unique patterns: %0d/%0d verified", verified, num_addresses),
                    "Address aliasing or data corruption detected");
endtask

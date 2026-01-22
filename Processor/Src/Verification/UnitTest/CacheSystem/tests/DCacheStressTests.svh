// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache Stress Tests (D35-D40)
//
// Tests rapid and sequential access patterns
//

task automatic run_dcache_stress_tests();
    print_group_header("DCache Stress Tests");

    test_D35_rapid_same_address();
    test_D36_sequential_sweep();
    test_D37_alternating_read_write();
    test_D38_strided_access();
    test_D39_set_thrashing();
    test_D40_mixed_hit_miss();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// D35: Rapid back-to-back reads to same address
// ---------------------------------------------------------------------------
task automatic test_D35_rapid_same_address();
    logic hit;
    DCacheLinePath data;
    int hit_count = 0;
    automatic int num_reads = 20;
    automatic PhyAddrPath addr = 32'h0000B000;

    // First, ensure line is cached
    dcache_fill_line(0, addr);

    // Rapid reads
    for (int i = 0; i < num_reads; i++) begin
        dcache_read(0, addr, hit, data);
        if (hit) hit_count++;
    end

    if (hit_count == num_reads)
        report_pass("D35", $sformatf("Rapid same-address: %0d/%0d hits", hit_count, num_reads));
    else
        report_fail("D35", $sformatf("Rapid same-address: %0d/%0d hits", hit_count, num_reads),
                    "Some accesses missed unexpectedly");
endtask

// ---------------------------------------------------------------------------
// D36: Sequential address sweep
// ---------------------------------------------------------------------------
task automatic test_D36_sequential_sweep();
    logic hit;
    DCacheLinePath data;
    int misses = 0;
    int hits = 0;
    int second_hits = 0;
    automatic int num_lines = 16;

    $display("      Sweeping %0d sequential lines...", num_lines);

    // Sequential sweep forward
    for (int i = 0; i < num_lines; i++) begin
        automatic PhyAddrPath addr = 32'h0000C000 + (i * DCACHE_LINE_BYTE_NUM);

        dcache_read(0, addr, hit, data);
        if (hit) hits++;
        else misses++;

        // Small wait to allow fill
        repeat(CYCLE_RAPID) @(posedge clk);
    end

    wait_for_fill();

    // Second sweep - should mostly hit
    second_hits = 0;
    for (int i = 0; i < num_lines; i++) begin
        automatic PhyAddrPath addr = 32'h0000C000 + (i * DCACHE_LINE_BYTE_NUM);
        dcache_read(0, addr, hit, data);
        if (hit) second_hits++;
    end

    // Due to cache size, we expect many but not all to hit on second pass
    if (second_hits > num_lines / 2)
        report_pass("D36", $sformatf("Sequential sweep: %0d/%0d hits on second pass",
                                      second_hits, num_lines));
    else
        report_fail("D36", $sformatf("Sequential sweep: %0d/%0d hits on second pass",
                                      second_hits, num_lines),
                    "Too few hits - cache not retaining data");
endtask

// ---------------------------------------------------------------------------
// D37: Alternating read/write to same address
// ---------------------------------------------------------------------------
task automatic test_D37_alternating_read_write();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h0000D000;
    automatic int iterations = 10;
    int success_count = 0;

    // Ensure line is cached
    dcache_fill_line(0, addr);

    for (int i = 0; i < iterations; i++) begin
        automatic DCacheLinePath pattern = {32'(i), 32'(i)};

        // Write
        dcache_write_full(addr, pattern, hit);
        if (!hit) continue;

        // Read back
        dcache_read(0, addr, hit, data);
        if (hit && data == pattern) success_count++;
    end

    if (success_count == iterations)
        report_pass("D37", $sformatf("Alternating R/W: %0d/%0d correct", success_count, iterations));
    else
        report_fail("D37", $sformatf("Alternating R/W: %0d/%0d correct", success_count, iterations),
                    "Data corruption in rapid read/write sequence");
endtask

// ---------------------------------------------------------------------------
// D38: Strided access pattern
// ---------------------------------------------------------------------------
task automatic test_D38_strided_access();
    logic hit;
    DCacheLinePath data;
    automatic int stride = 4;  // Every 4th line
    automatic int num_accesses = 8;
    int final_hits = 0;

    $display("      Strided access (stride=%0d lines)...", stride);

    // First pass with stride
    for (int i = 0; i < num_accesses; i++) begin
        automatic PhyAddrPath addr = 32'h0000E000 + (i * stride * DCACHE_LINE_BYTE_NUM);
        dcache_read(0, addr, hit, data);
        repeat(CYCLE_RAPID) @(posedge clk);
    end

    wait_for_fill();

    // Second pass - check hits
    for (int i = 0; i < num_accesses; i++) begin
        automatic PhyAddrPath addr = 32'h0000E000 + (i * stride * DCACHE_LINE_BYTE_NUM);
        dcache_read(0, addr, hit, data);
        if (hit) final_hits++;
    end

    report_pass("D38", $sformatf("Strided access: %0d/%0d hits", final_hits, num_accesses));
endtask

// ---------------------------------------------------------------------------
// D39: Set thrashing (access patterns that cause repeated evictions)
// ---------------------------------------------------------------------------
task automatic test_D39_set_thrashing();
    logic hit;
    DCacheLinePath data;
    automatic int num_rounds = 3;
    automatic int addrs_per_round = DCACHE_WAY_NUM + 2;  // More than ways -> thrashing

    $display("      Set thrashing: %0d addresses competing for %0d ways...",
             addrs_per_round, DCACHE_WAY_NUM);

    // Repeatedly access more addresses than ways in same set
    for (int round = 0; round < num_rounds; round++) begin
        for (int i = 0; i < addrs_per_round; i++) begin
            automatic PhyAddrPath addr = addr_for_set(0, i);
            dcache_read(0, addr, hit, data);
            repeat(CYCLE_MISS + 5) @(posedge clk);  // Wait for each fill
        end
    end

    // This test primarily checks for deadlocks/hangs
    report_pass("D39", "Set thrashing completed without hang");
endtask

// ---------------------------------------------------------------------------
// D40: Mixed hit/miss pattern
// ---------------------------------------------------------------------------
task automatic test_D40_mixed_hit_miss();
    logic hit;
    DCacheLinePath data;
    automatic int num_accesses = 20;
    int total_hits = 0;
    int total_misses = 0;

    // Pre-fill some lines
    for (int i = 0; i < 4; i++) begin
        automatic PhyAddrPath addr = 32'h0000F000 + (i * 32'h100);
        dcache_fill_line(0, addr);
    end

    // Now do mixed accesses - some to cached, some to uncached
    for (int i = 0; i < num_accesses; i++) begin
        automatic PhyAddrPath addr;

        if (i % 3 == 0) begin
            // Access cached line
            addr = 32'h0000F000 + ((i % 4) * 32'h100);
        end
        else begin
            // Access uncached line
            addr = 32'h00010000 + (i * 32'h100);
        end

        dcache_read(0, addr, hit, data);
        if (hit) total_hits++;
        else total_misses++;

        repeat(CYCLE_RAPID) @(posedge clk);
    end

    wait_for_fill();

    report_pass("D40", $sformatf("Mixed pattern: %0d hits, %0d misses", total_hits, total_misses));
endtask

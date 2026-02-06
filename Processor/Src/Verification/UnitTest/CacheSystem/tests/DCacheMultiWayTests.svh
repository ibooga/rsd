// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache Multi-Way Tests (D6-D10)
//
// Tests all ways in a set and replacement behavior
//

task automatic run_dcache_multiway_tests();
    print_group_header("DCache Multi-Way Tests");

    test_D6_fill_all_ways();
    test_D7_verify_all_ways_hit();
    test_D8_trigger_eviction();
    test_D9_verify_victim_evicted();
    test_D10_test_second_set();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// D6: Fill all ways in set 0
// ---------------------------------------------------------------------------
task automatic test_D6_fill_all_ways();
    logic hit;
    DCacheLinePath data;
    int misses_seen = 0;

    $display("      Filling %0d ways in set 0...", DCACHE_WAY_NUM);

    // Generate addresses that all map to set 0
    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
        automatic PhyAddrPath addr = addr_for_set(0, way);

        dcache_read(0, addr, hit, data);

        if (hit == FALSE) begin
            misses_seen++;
            `ifdef TEST_VERBOSE
                $display("        Way %0d: addr=0x%08h -> miss (filling)", way, addr);
            `endif
        end
        else begin
            `ifdef TEST_VERBOSE
                $display("        Way %0d: addr=0x%08h -> hit (unexpected)", way, addr);
            `endif
        end

        wait_for_fill();
    end

    if (misses_seen == DCACHE_WAY_NUM)
        report_pass("D6", $sformatf("Fill all %0d ways in set 0", DCACHE_WAY_NUM));
    else
        report_fail("D6", $sformatf("Fill all %0d ways in set 0", DCACHE_WAY_NUM),
                    $sformatf("Expected %0d misses, saw %0d", DCACHE_WAY_NUM, misses_seen));
endtask

// ---------------------------------------------------------------------------
// D7: Verify all ways now hit
// ---------------------------------------------------------------------------
task automatic test_D7_verify_all_ways_hit();
    logic hit;
    DCacheLinePath data;
    int hits_seen = 0;

    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
        automatic PhyAddrPath addr = addr_for_set(0, way);

        dcache_read(0, addr, hit, data);

        if (hit == TRUE) begin
            hits_seen++;
        end
        else begin
            `ifdef TEST_VERBOSE
                $display("        Way %0d: addr=0x%08h -> miss (unexpected)", way, addr);
            `endif
        end
    end

    if (hits_seen == DCACHE_WAY_NUM)
        report_pass("D7", $sformatf("All %0d ways hit", DCACHE_WAY_NUM));
    else
        report_fail("D7", $sformatf("All %0d ways hit", DCACHE_WAY_NUM),
                    $sformatf("Expected %0d hits, saw %0d", DCACHE_WAY_NUM, hits_seen));
endtask

// ---------------------------------------------------------------------------
// D8: Trigger eviction with (WAY_NUM + 1)th unique address
// ---------------------------------------------------------------------------
task automatic test_D8_trigger_eviction();
    logic hit;
    DCacheLinePath data;

    // Access a new address that maps to set 0 - should evict one way
    automatic PhyAddrPath new_addr = addr_for_set(0, DCACHE_WAY_NUM);

    dcache_read(0, new_addr, hit, data);

    if (hit == FALSE)
        report_pass("D8", "Trigger eviction with new address");
    else
        report_fail("D8", "Trigger eviction with new address",
                    "Expected miss for new address, got hit");

    wait_for_fill();

    // Verify the new address now hits
    dcache_read(0, new_addr, hit, data);

    if (hit == TRUE)
        report_pass("D8b", "New address hits after fill");
    else
        report_fail("D8b", "New address hits after fill",
                    "Expected hit after fill, got miss");
endtask

// ---------------------------------------------------------------------------
// D9: Verify one victim was evicted
// ---------------------------------------------------------------------------
task automatic test_D9_verify_victim_evicted();
    logic hit;
    DCacheLinePath data;
    int misses_seen = 0;
    int victim_way = -1;

    // Check original addresses - exactly one should miss
    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
        automatic PhyAddrPath addr = addr_for_set(0, way);

        dcache_read(0, addr, hit, data);

        if (hit == FALSE) begin
            misses_seen++;
            victim_way = way;
            `ifdef TEST_VERBOSE
                $display("        Way %0d was evicted (addr=0x%08h)", way, addr);
            `endif
        end
    end

    if (misses_seen == 1)
        report_pass("D9", $sformatf("Exactly one victim evicted (way %0d)", victim_way));
    else if (misses_seen == 0)
        report_fail("D9", "Exactly one victim evicted",
                    "No victims found - eviction did not occur");
    else
        report_fail("D9", "Exactly one victim evicted",
                    $sformatf("Found %0d misses, expected 1", misses_seen));
endtask

// ---------------------------------------------------------------------------
// D10: Repeat test for set 1 (if INDEX_BIT_WIDTH > 0)
// ---------------------------------------------------------------------------
task automatic test_D10_test_second_set();
    logic hit;
    DCacheLinePath data;
    int misses_seen = 0;
    int hits_seen = 0;

    if (DCACHE_INDEX_BIT_WIDTH == 0) begin
        report_skip("D10", "Test second set (only 1 set exists)");
        return;
    end

    $display("      Testing set 1 (filling %0d ways)...", DCACHE_WAY_NUM);

    // Fill all ways in set 1
    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
        automatic PhyAddrPath addr = addr_for_set(1, way);

        dcache_read(0, addr, hit, data);
        if (hit == FALSE) misses_seen++;
        wait_for_fill();
    end

    // Verify all hit
    hits_seen = 0;
    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
        automatic PhyAddrPath addr = addr_for_set(1, way);
        dcache_read(0, addr, hit, data);
        if (hit == TRUE) hits_seen++;
    end

    if (hits_seen == DCACHE_WAY_NUM)
        report_pass("D10", $sformatf("Set 1: all %0d ways work correctly", DCACHE_WAY_NUM));
    else
        report_fail("D10", $sformatf("Set 1: all %0d ways work correctly", DCACHE_WAY_NUM),
                    $sformatf("Only %0d of %0d ways hit", hits_seen, DCACHE_WAY_NUM));
endtask

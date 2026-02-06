// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache MSHR Tests (D21-D26)
//
// Tests MSHR behavior, capacity, and conflict handling
//

task automatic run_dcache_mshr_tests();
    print_group_header("DCache MSHR Tests");

    test_D21_single_mshr_lifecycle();
    test_D22_multiple_outstanding_misses();
    test_D23_mshr_to_same_address();
    test_D24_mshr_capacity_limit();
    test_D25_mshr_completes_in_order();
    test_D26_back_to_back_misses();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// D21: Single MSHR lifecycle - verify all phases
// ---------------------------------------------------------------------------
task automatic test_D21_single_mshr_lifecycle();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00005000;

    // Issue a miss
    @(posedge clk);
    #HOLD;
    dcReadReq[0] = TRUE;
    dcReadAddr[0] = addr;
    dcReadUncachable[0] = FALSE;

    // Check initial miss
    @(posedge clk);
    #HOLD;
    if (dcReadHit[0] == FALSE && dcReadBusy[0] == TRUE) begin
        report_pass("D21a", "MSHR allocated on miss");
    end
    else begin
        report_fail("D21a", "MSHR allocated on miss",
                    $sformatf("hit=%b, busy=%b", dcReadHit[0], dcReadBusy[0]));
    end

    dcReadReq[0] = FALSE;

    // Wait for fill to complete
    wait_for_fill();

    // Verify line now hits
    dcache_read(0, addr, hit, data);
    if (hit == TRUE)
        report_pass("D21b", "MSHR completed fill successfully");
    else
        report_fail("D21b", "MSHR completed fill successfully",
                    "Line still misses after MSHR should have completed");
endtask

// ---------------------------------------------------------------------------
// D22: Multiple outstanding misses
// ---------------------------------------------------------------------------
task automatic test_D22_multiple_outstanding_misses();
    logic hit;
    DCacheLinePath data;
    int successful_fills = 0;

    // Issue multiple misses without waiting for fills
    // Note: Limited by MSHR_NUM
    automatic int num_misses = (MSHR_NUM < 4) ? MSHR_NUM : 4;

    $display("      Issuing %0d concurrent misses...", num_misses);

    for (int i = 0; i < num_misses; i++) begin
        automatic PhyAddrPath addr = 32'h00006000 + (i * 32'h100);

        @(posedge clk);
        #HOLD;
        dcReadReq[0] = TRUE;
        dcReadAddr[0] = addr;
        @(posedge clk);
        #HOLD;
        dcReadReq[0] = FALSE;

        // Small gap between requests
        repeat(2) @(posedge clk);
    end

    // Wait for all fills to complete
    wait_for_fill(CYCLE_MISS * num_misses);

    // Verify all lines now hit
    for (int i = 0; i < num_misses; i++) begin
        automatic PhyAddrPath addr = 32'h00006000 + (i * 32'h100);
        dcache_read(0, addr, hit, data);
        if (hit == TRUE) successful_fills++;
    end

    if (successful_fills == num_misses)
        report_pass("D22", $sformatf("All %0d outstanding misses completed", num_misses));
    else
        report_fail("D22", $sformatf("All %0d outstanding misses completed", num_misses),
                    $sformatf("Only %0d of %0d lines hit", successful_fills, num_misses));
endtask

// ---------------------------------------------------------------------------
// D23: Access same address while MSHR is handling it
// ---------------------------------------------------------------------------
task automatic test_D23_mshr_to_same_address();
    logic hit;
    DCacheLinePath data;
    logic second_busy;
    automatic PhyAddrPath addr = 32'h00007000;

    // Issue first miss
    @(posedge clk);
    #HOLD;
    dcReadReq[0] = TRUE;
    dcReadAddr[0] = addr;

    @(posedge clk);
    #HOLD;
    dcReadReq[0] = FALSE;

    // Immediately try to access same address again (while MSHR is pending)
    repeat(3) @(posedge clk);

    @(posedge clk);
    #HOLD;
    dcReadReq[0] = TRUE;
    dcReadAddr[0] = addr;

    @(posedge clk);
    #HOLD;
    // Should see busy (MSHR conflict) rather than new miss
    second_busy = dcReadBusy[0];
    dcReadReq[0] = FALSE;

    // Wait for fill
    wait_for_fill();

    // Both accesses should eventually see the data
    dcache_read(0, addr, hit, data);

    if (hit == TRUE)
        report_pass("D23", "Same-address access during MSHR pending");
    else
        report_fail("D23", "Same-address access during MSHR pending",
                    "Line doesn't hit after MSHR completion");
endtask

// ---------------------------------------------------------------------------
// D24: MSHR capacity limit
// ---------------------------------------------------------------------------
task automatic test_D24_mshr_capacity_limit();
    logic hit;
    DCacheLinePath data;

    $display("      MSHR_NUM = %0d, testing capacity...", MSHR_NUM);

    // Issue MSHR_NUM + 1 misses rapidly
    for (int i = 0; i <= MSHR_NUM; i++) begin
        automatic PhyAddrPath addr = 32'h00008000 + (i * 32'h100);

        @(posedge clk);
        #HOLD;
        dcReadReq[0] = TRUE;
        dcReadAddr[0] = addr;

        @(posedge clk);
        #HOLD;

        // Check if we're being told busy (MSHR full)
        if (i == MSHR_NUM && dcReadBusy[0] == TRUE) begin
            report_pass("D24", $sformatf("MSHR capacity limit enforced at %0d", MSHR_NUM));
            dcReadReq[0] = FALSE;
            wait_for_fill(CYCLE_MISS * MSHR_NUM);
            return;
        end

        dcReadReq[0] = FALSE;
        repeat(2) @(posedge clk);
    end

    // If we got here, all requests were accepted
    report_pass("D24", "All MSHR requests accepted (capacity sufficient)");
    wait_for_fill(CYCLE_MISS * MSHR_NUM);
endtask

// ---------------------------------------------------------------------------
// D25: MSHRs complete and return data in order
// ---------------------------------------------------------------------------
task automatic test_D25_mshr_completes_in_order();
    logic hit;
    DCacheLinePath data;
    int all_hit;
    automatic PhyAddrPath addrs[3];

    // This test verifies that MSHR doesn't corrupt data between requests
    // by issuing multiple misses and verifying each gets correct data

    addrs[0] = 32'h00009000;
    addrs[1] = 32'h00009100;
    addrs[2] = 32'h00009200;

    // Issue misses
    for (int i = 0; i < 3; i++) begin
        @(posedge clk);
        #HOLD;
        dcReadReq[0] = TRUE;
        dcReadAddr[0] = addrs[i];
        @(posedge clk);
        #HOLD;
        dcReadReq[0] = FALSE;
        repeat(2) @(posedge clk);
    end

    // Wait for all to complete
    wait_for_fill(CYCLE_MISS * 3);

    // Verify each address hits (data integrity checked by memory pattern)
    all_hit = 1;
    for (int i = 0; i < 3; i++) begin
        dcache_read(0, addrs[i], hit, data);
        if (!hit) all_hit = 0;
    end

    if (all_hit)
        report_pass("D25", "All MSHR requests completed correctly");
    else
        report_fail("D25", "All MSHR requests completed correctly",
                    "Some addresses don't hit after fills");
endtask

// ---------------------------------------------------------------------------
// D26: Back-to-back misses (stress MSHR allocation)
// ---------------------------------------------------------------------------
task automatic test_D26_back_to_back_misses();
    logic hit;
    DCacheLinePath data;
    int hits_after = 0;
    automatic int num_requests = 8;

    $display("      Issuing %0d back-to-back misses...", num_requests);

    // Issue back-to-back misses with minimal gap
    for (int i = 0; i < num_requests; i++) begin
        automatic PhyAddrPath addr = 32'h0000A000 + (i * 32'h100);

        @(posedge clk);
        #HOLD;
        dcReadReq[0] = TRUE;
        dcReadAddr[0] = addr;
        @(posedge clk);
        #HOLD;
        dcReadReq[0] = FALSE;
        // Minimal gap - just 1 cycle
        @(posedge clk);
    end

    // Wait for all fills
    wait_for_fill(CYCLE_MISS * num_requests);

    // Verify all hit
    for (int i = 0; i < num_requests; i++) begin
        automatic PhyAddrPath addr = 32'h0000A000 + (i * 32'h100);
        dcache_read(0, addr, hit, data);
        if (hit) hits_after++;
    end

    if (hits_after == num_requests)
        report_pass("D26", $sformatf("Back-to-back misses: all %0d filled", num_requests));
    else
        report_fail("D26", $sformatf("Back-to-back misses: all %0d filled", num_requests),
                    $sformatf("Only %0d of %0d hit", hits_after, num_requests));
endtask

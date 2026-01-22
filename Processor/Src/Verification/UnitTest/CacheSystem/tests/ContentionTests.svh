// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// ICache/DCache Contention Tests (C1-C5)
//
// Tests simultaneous access behavior and arbitration
//

task automatic run_contention_tests();
    print_group_header("I$/D$ Contention Tests");

    test_C1_simultaneous_misses();
    test_C2_alternating_misses();
    test_C3_dcache_during_icache_fill();
    test_C4_icache_during_dcache_fill();
    test_C5_sustained_contention();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// C1: Simultaneous ICache and DCache misses
// ---------------------------------------------------------------------------
task automatic test_C1_simultaneous_misses();
    logic dc_hit;
    DCacheLinePath dc_data;
    logic [FETCH_WIDTH-1:0] ic_hit;
    InsnPath ic_data[FETCH_WIDTH];
    logic initial_ic_miss;
    logic initial_dc_miss;

    automatic PhyAddrPath ic_addr = 32'h00004080;
    automatic PhyAddrPath dc_addr = 32'h00000200;

    // Issue both misses at the same time
    @(posedge clk);
    #HOLD;
    icNextReadAddrIn = ic_addr;
    dcReadReq[0] = TRUE;
    dcReadAddr[0] = dc_addr;
    dcReadUncachable[0] = FALSE;

    @(posedge clk);
    #HOLD;
    icRE = TRUE;

    @(posedge clk);
    #HOLD;
    // Both should miss initially
    initial_ic_miss = (icReadHit[0] == FALSE);
    initial_dc_miss = (dcReadHit[0] == FALSE);
    dcReadReq[0] = FALSE;

    if (initial_ic_miss && initial_dc_miss)
        report_pass("C1a", "Simultaneous misses detected");
    else
        report_fail("C1a", "Simultaneous misses detected",
                    $sformatf("ic_miss=%b, dc_miss=%b", initial_ic_miss, initial_dc_miss));

    // Wait for both fills
    wait_for_fill(CYCLE_MISS * 2);

    // Verify both now hit
    icache_read(ic_addr, ic_hit, ic_data);
    dcache_read(0, dc_addr, dc_hit, dc_data);

    if (ic_hit[0] && dc_hit)
        report_pass("C1b", "Both caches filled after contention");
    else
        report_fail("C1b", "Both caches filled after contention",
                    $sformatf("ic_hit=%b, dc_hit=%b", ic_hit[0], dc_hit));
endtask

// ---------------------------------------------------------------------------
// C2: Alternating ICache and DCache misses
// ---------------------------------------------------------------------------
task automatic test_C2_alternating_misses();
    logic dc_hit;
    DCacheLinePath dc_data;
    logic [FETCH_WIDTH-1:0] ic_hit;
    InsnPath ic_data[FETCH_WIDTH];

    automatic int num_pairs = 4;
    int ic_final_hits = 0;
    int dc_final_hits = 0;

    $display("      Alternating %0d I$/D$ miss pairs...", num_pairs);

    // Alternate between ICache and DCache misses
    for (int i = 0; i < num_pairs; i++) begin
        automatic PhyAddrPath ic_addr = 32'h00004100 + (i * 32'h40);
        automatic PhyAddrPath dc_addr = 32'h00000300 + (i * 32'h100);

        // ICache miss
        icache_read(ic_addr, ic_hit, ic_data);
        repeat(5) @(posedge clk);

        // DCache miss
        dcache_read(0, dc_addr, dc_hit, dc_data);
        repeat(5) @(posedge clk);
    end

    // Wait for all fills
    wait_for_fill(CYCLE_MISS * num_pairs * 2);

    // Verify all hit
    for (int i = 0; i < num_pairs; i++) begin
        automatic PhyAddrPath ic_addr = 32'h00004100 + (i * 32'h40);
        automatic PhyAddrPath dc_addr = 32'h00000300 + (i * 32'h100);

        icache_read(ic_addr, ic_hit, ic_data);
        if (ic_hit[0]) ic_final_hits++;

        dcache_read(0, dc_addr, dc_hit, dc_data);
        if (dc_hit) dc_final_hits++;
    end

    if (ic_final_hits == num_pairs && dc_final_hits == num_pairs)
        report_pass("C2", $sformatf("Alternating: I$=%0d/%0d, D$=%0d/%0d hits",
                                     ic_final_hits, num_pairs, dc_final_hits, num_pairs));
    else
        report_fail("C2", $sformatf("Alternating: I$=%0d/%0d, D$=%0d/%0d hits",
                                     ic_final_hits, num_pairs, dc_final_hits, num_pairs),
                    "Not all lines cached");
endtask

// ---------------------------------------------------------------------------
// C3: DCache access while ICache fill in progress
// ---------------------------------------------------------------------------
task automatic test_C3_dcache_during_icache_fill();
    logic dc_hit;
    DCacheLinePath dc_data;
    logic [FETCH_WIDTH-1:0] ic_hit;
    InsnPath ic_data[FETCH_WIDTH];

    automatic PhyAddrPath ic_addr = 32'h00004200;
    automatic PhyAddrPath dc_addr = 32'h00000400;

    // Start ICache miss
    @(posedge clk);
    #HOLD;
    icNextReadAddrIn = ic_addr;
    @(posedge clk);
    #HOLD;
    icRE = TRUE;
    @(posedge clk);
    #HOLD;

    // While ICache is filling, access DCache
    repeat(3) @(posedge clk);
    dcache_read(0, dc_addr, dc_hit, dc_data);

    // Wait for both
    wait_for_fill(CYCLE_MISS * 2);

    // Verify both eventually work
    icache_read(ic_addr, ic_hit, ic_data);
    dcache_read(0, dc_addr, dc_hit, dc_data);

    if (ic_hit[0] && dc_hit)
        report_pass("C3", "D$ access during I$ fill succeeded");
    else
        report_fail("C3", "D$ access during I$ fill succeeded",
                    $sformatf("ic_hit=%b, dc_hit=%b", ic_hit[0], dc_hit));
endtask

// ---------------------------------------------------------------------------
// C4: ICache access while DCache fill in progress
// ---------------------------------------------------------------------------
task automatic test_C4_icache_during_dcache_fill();
    logic dc_hit;
    DCacheLinePath dc_data;
    logic [FETCH_WIDTH-1:0] ic_hit;
    InsnPath ic_data[FETCH_WIDTH];

    automatic PhyAddrPath ic_addr = 32'h00004240;
    automatic PhyAddrPath dc_addr = 32'h00000500;

    // Start DCache miss
    @(posedge clk);
    #HOLD;
    dcReadReq[0] = TRUE;
    dcReadAddr[0] = dc_addr;
    dcReadUncachable[0] = FALSE;
    @(posedge clk);
    #HOLD;
    dcReadReq[0] = FALSE;

    // While DCache is filling, access ICache
    repeat(3) @(posedge clk);
    icache_read(ic_addr, ic_hit, ic_data);

    // Wait for both
    wait_for_fill(CYCLE_MISS * 2);

    // Verify both eventually work
    icache_read(ic_addr, ic_hit, ic_data);
    dcache_read(0, dc_addr, dc_hit, dc_data);

    if (ic_hit[0] && dc_hit)
        report_pass("C4", "I$ access during D$ fill succeeded");
    else
        report_fail("C4", "I$ access during D$ fill succeeded",
                    $sformatf("ic_hit=%b, dc_hit=%b", ic_hit[0], dc_hit));
endtask

// ---------------------------------------------------------------------------
// C5: Sustained contention (stress test)
// ---------------------------------------------------------------------------
task automatic test_C5_sustained_contention();
    logic dc_hit;
    DCacheLinePath dc_data;
    logic [FETCH_WIDTH-1:0] ic_hit;
    InsnPath ic_data[FETCH_WIDTH];

    automatic int num_rounds = 8;
    int successful_rounds = 0;

    $display("      Sustained contention: %0d rounds...", num_rounds);

    for (int round = 0; round < num_rounds; round++) begin
        automatic PhyAddrPath ic_addr = 32'h00004300 + (round * 32'h40);
        automatic PhyAddrPath dc_addr = 32'h00000600 + (round * 32'h100);

        // Issue both simultaneously
        @(posedge clk);
        #HOLD;
        icNextReadAddrIn = ic_addr;
        dcReadReq[0] = TRUE;
        dcReadAddr[0] = dc_addr;
        dcReadUncachable[0] = FALSE;

        @(posedge clk);
        #HOLD;
        icRE = TRUE;

        @(posedge clk);
        #HOLD;
        dcReadReq[0] = FALSE;

        // Brief wait, then next round (don't wait for full fill)
        repeat(5) @(posedge clk);
    end

    // Wait for all fills to complete
    wait_for_fill(CYCLE_MISS * num_rounds);

    // Verify all hit
    for (int round = 0; round < num_rounds; round++) begin
        automatic PhyAddrPath ic_addr = 32'h00004300 + (round * 32'h40);
        automatic PhyAddrPath dc_addr = 32'h00000600 + (round * 32'h100);

        icache_read(ic_addr, ic_hit, ic_data);
        dcache_read(0, dc_addr, dc_hit, dc_data);

        if (ic_hit[0] && dc_hit) successful_rounds++;
    end

    if (successful_rounds == num_rounds)
        report_pass("C5", $sformatf("Sustained contention: %0d/%0d rounds OK",
                                     successful_rounds, num_rounds));
    else
        report_fail("C5", $sformatf("Sustained contention: %0d/%0d rounds OK",
                                     successful_rounds, num_rounds),
                    "Some rounds failed to complete");
endtask

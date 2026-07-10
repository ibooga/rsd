// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// Unit bench for FaSearchTable (see notes/FaSearchTable_Design.md §7).
//   T1: allocate / attach / dedup
//   T2: CONSTANT-TIME INVARIANT — hit in row 0, hit in the last row, and a
//       miss all take exactly the same number of cycles (side-channel R1)
//   T3: restart-on-tag-write (all three trigger classes)
//   T4: scan-collision restart (SRAM rule R5)
//   T5: table-full busy behavior and entry reuse with epoch change
//
// Run: make -C Verification/UnitTest/FaSearchTable run
//

`timescale 1ns/1ps

module TestFaSearchTable;

    localparam ENTRY_NUM  = 4;
    localparam ROW_NUM    = 8;
    localparam WAY_NUM    = 8;
    localparam TAG_WIDTH  = 19;
    localparam EPOCH_W    = 2;
    localparam ID_W       = $clog2(ENTRY_NUM);
    localparam ROW_W      = $clog2(ROW_NUM);
    localparam WAY_W      = $clog2(WAY_NUM);

    logic clk = 0, rst;
    always #5 clk = ~clk;

    // DUT I/O
    logic                 allocReq  [2];
    logic [TAG_WIDTH-1:0] allocTag  [2];
    logic                 allocGrant[2];
    logic [ID_W-1:0]      allocID   [2];
    logic [EPOCH_W-1:0]   allocEpoch[2];

    localparam SCAN_N = 2;
    logic                 scanReq  [SCAN_N];
    logic [ROW_W-1:0]     scanRow  [SCAN_N];
    logic                 scanGrant[SCAN_N];
    logic [TAG_WIDTH-1:0] scanTag     [SCAN_N][WAY_NUM];
    logic                 scanTagValid[SCAN_N][WAY_NUM];
    logic                 scanCollided[SCAN_N];

    logic [TAG_WIDTH-1:0] queryTag    [2];
    logic                 queryConsume[2];
    logic                 queryPresent[2];
    logic                 queryDone   [2];
    logic                 queryHit    [2];
    logic [ROW_W-1:0]     queryHitRow [2];
    logic [WAY_W-1:0]     queryHitWay [2];
    logic [ID_W-1:0]      queryID     [2];

    logic                 snoopWE   [2];
    logic [ROW_W-1:0]     snoopRow  [2];
    logic [WAY_W-1:0]     snoopWay  [2];
    logic [TAG_WIDTH-1:0] snoopTag  [2];
    logic                 snoopValid[2];

    logic                 entryDone [ENTRY_NUM];
    logic [EPOCH_W-1:0]   entryEpoch[ENTRY_NUM];

    FaSearchTable #(
        .ENTRY_NUM(ENTRY_NUM), .ROW_NUM(ROW_NUM), .WAY_NUM(WAY_NUM),
        .TAG_WIDTH(TAG_WIDTH), .EPOCH_WIDTH(EPOCH_W)
    ) dut (.*);

    // ------------------------------------------------------------------
    // Tag-array model: 1-cycle read latency; writes applied via WriteTag()
    // ------------------------------------------------------------------
    logic [TAG_WIDTH-1:0] mem     [ROW_NUM][WAY_NUM];
    logic                 memValid[ROW_NUM][WAY_NUM];

    logic pendingRead[SCAN_N];
    logic [ROW_W-1:0] pendingRow[SCAN_N];
    logic collideNext;   // assert scanCollided[0] on the next data return

    always_ff @(posedge clk) begin
        for (int sp = 0; sp < SCAN_N; sp++) begin
            pendingRead[sp] <= scanReq[sp] && scanGrant[sp];
            pendingRow[sp]  <= scanRow[sp];
        end
    end

    always_comb begin
        for (int sp = 0; sp < SCAN_N; sp++) begin
            for (int w = 0; w < WAY_NUM; w++) begin
                scanTag[sp][w]      = pendingRead[sp] ? mem[pendingRow[sp]][w] : '0;
                scanTagValid[sp][w] = pendingRead[sp] ? memValid[pendingRow[sp]][w] : 1'b0;
            end
            scanCollided[sp] = (sp == 0) && pendingRead[0] && collideNext;
        end
    end

    // ------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------
    int errorCount = 0;

    task automatic Check(input logic cond, input string msg);
        if (!cond) begin
            errorCount++;
            $display("FAIL: %s (@%0t)", msg, $time);
        end
    endtask

    task automatic ClearMem();
        for (int r = 0; r < ROW_NUM; r++)
            for (int w = 0; w < WAY_NUM; w++) begin
                mem[r][w] = '0;
                memValid[r][w] = 1'b0;
            end
    endtask

    task automatic ClearInputs();
        for (int p = 0; p < 2; p++) begin
            allocReq[p] = 0; allocTag[p] = '0;
            queryTag[p] = '0; queryConsume[p] = 0;
            snoopWE[p] = 0; snoopRow[p] = '0; snoopWay[p] = '0;
            snoopTag[p] = '0; snoopValid[p] = 0;
        end
        for (int sp = 0; sp < SCAN_N; sp++)
            scanGrant[sp] = 1;
        collideNext = 0;
    endtask

    // Write a tag into the array AND present it on the snoop port
    task automatic WriteTag(input int row, input int way,
                            input logic [TAG_WIDTH-1:0] t, input logic v);
        @(negedge clk);
        snoopWE[0] = 1; snoopRow[0] = ROW_W'(row); snoopWay[0] = WAY_W'(way);
        snoopTag[0] = t; snoopValid[0] = v;
        mem[row][way] = t;
        memValid[row][way] = v;
        @(negedge clk);
        snoopWE[0] = 0;
    endtask

    // Allocate on port 0; returns id/epoch; fails the test if not granted
    task automatic Alloc(input logic [TAG_WIDTH-1:0] t,
                         output logic [ID_W-1:0] id,
                         output logic [EPOCH_W-1:0] ep);
        @(negedge clk);
        allocReq[0] = 1; allocTag[0] = t;
        #1;
        Check(allocGrant[0], $sformatf("alloc of %05x granted", t));
        id = allocID[0];
        ep = allocEpoch[0];
        @(negedge clk);
        allocReq[0] = 0;
    endtask

    // Wait for entryDone with matching epoch; returns cycles waited
    task automatic WaitDone(input logic [ID_W-1:0] id,
                            input logic [EPOCH_W-1:0] ep,
                            output int cycles);
        cycles = 0;
        while (!(entryDone[id] && entryEpoch[id] == ep)) begin
            @(posedge clk);
            cycles++;
            if (cycles > 200) begin
                Check(0, $sformatf("WaitDone timeout id=%0d", id));
                break;
            end
        end
    endtask

    task automatic ExpectQuery(input logic [TAG_WIDTH-1:0] t,
                               input logic expHit,
                               input int expRow, input int expWay,
                               input string name);
        @(negedge clk);
        queryTag[0] = t;
        #1;
        Check(queryPresent[0], {name, ": present"});
        Check(queryDone[0],    {name, ": done"});
        Check(queryHit[0] == expHit, {name, ": hit flag"});
        if (expHit) begin
            Check(int'(queryHitRow[0]) == expRow, {name, ": hit row"});
            Check(int'(queryHitWay[0]) == expWay, {name, ": hit way"});
        end
    endtask

    // ------------------------------------------------------------------
    // Test sequence
    // ------------------------------------------------------------------
    logic [ID_W-1:0]    id0, id1, idA, idB, idT[4];
    logic [EPOCH_W-1:0] ep0, ep1, epA, epB, epT[4];
    int cyc0, cyc7, cycMiss, cyc, waitCnt;

    initial begin
        ClearMem();
        ClearInputs();
        rst = 1;
        repeat (4) @(negedge clk);
        rst = 0;
        @(negedge clk);

        // ============================================================
        $display("--- T1: allocate / attach / dedup ---");
        // ============================================================
        Alloc(19'h00A11, id0, ep0);
        Alloc(19'h00A11, id1, ep1);          // same tag: attach
        Check(id0 == id1 && ep0 == ep1, "T1: same tag attaches to same entry");
        Alloc(19'h00B22, idA, epA);
        Check(idA != id0, "T1: different tag gets a different entry");

        // Same-cycle dual-port alloc of one NEW tag: both grant, same id
        @(negedge clk);
        allocReq[0] = 1; allocTag[0] = 19'h00C33;
        allocReq[1] = 1; allocTag[1] = 19'h00C33;
        #1;
        Check(allocGrant[0] && allocGrant[1] && allocID[0] == allocID[1],
              "T1: same-cycle same-tag dual alloc shares one entry");
        @(negedge clk);
        allocReq[0] = 0; allocReq[1] = 0;

        // Port-1-only allocation must CREATE an entry (the store port has
        // no port-0 companion; a port-1-only requester must not starve)
        @(negedge clk);
        allocReq[1] = 1; allocTag[1] = 19'h00D44;
        #1;
        Check(allocGrant[1], "T1: port-1-only alloc creates an entry");
        @(negedge clk);
        allocReq[1] = 0;
        @(negedge clk);
        queryTag[0] = 19'h00D44;
        #1;
        Check(queryPresent[0], "T1: port-1-created entry is queryable");

        // Drain: let all scans finish
        repeat (40) @(posedge clk);

        // ============================================================
        $display("--- T2: constant-time invariant ---");
        // ============================================================
        rst = 1; repeat (2) @(negedge clk); rst = 0; @(negedge clk);
        ClearMem();
        mem[0][3] = 19'h10000; memValid[0][3] = 1;   // hit in row 0
        mem[ROW_NUM-1][5] = 19'h10001; memValid[ROW_NUM-1][5] = 1; // last row

        Alloc(19'h10000, id0, ep0);
        WaitDone(id0, ep0, cyc0);
        Alloc(19'h10001, id1, ep1);
        WaitDone(id1, ep1, cyc7);
        Alloc(19'h10002, idA, epA);          // absent: miss
        WaitDone(idA, epA, cycMiss);

        $display("T2 latencies: hit@row0=%0d, hit@lastrow=%0d, miss=%0d",
                 cyc0, cyc7, cycMiss);
        Check(cyc0 == cyc7 && cyc7 == cycMiss,
              "T2: hit position and hit/miss do NOT change search latency");

        ExpectQuery(19'h10000, 1, 0, 3, "T2 row0");
        ExpectQuery(19'h10001, 1, ROW_NUM-1, 5, "T2 lastrow");
        ExpectQuery(19'h10002, 0, 0, 0, "T2 miss");

        // ============================================================
        $display("--- T3: restart-on-tag-write ---");
        // ============================================================
        // (a) DONE-miss entry: our tag appears -> restart -> hit
        WriteTag(2, 1, 19'h10002, 1);
        repeat (2) @(posedge clk);
        WaitDone(idA, epA, cyc);
        ExpectQuery(19'h10002, 1, 2, 1, "T3a after tag write");

        // (b) DONE-hit entry: the hit location is overwritten -> restart -> miss
        WriteTag(0, 3, 19'h1FFFF, 1);        // clobber 10000's line
        repeat (2) @(posedge clk);
        WaitDone(id0, ep0, cyc);
        ExpectQuery(19'h10000, 0, 0, 0, "T3b after eviction");

        // (c) mid-scan write to an already-covered row -> restart -> correct
        rst = 1; repeat (2) @(negedge clk); rst = 0; @(negedge clk);
        ClearMem();
        mem[6][2] = 19'h12345; memValid[6][2] = 1;
        Alloc(19'h12345, idB, epB);
        repeat (2) @(posedge clk);           // scan is past row 0 by now
        WriteTag(0, 7, 19'h1AAAA, 1);        // unrelated tag, covered row
        WaitDone(idB, epB, cyc);
        ExpectQuery(19'h12345, 1, 6, 2, "T3c after mid-scan restart");
        // With dual-row scanning an uncontended walk takes ~ROW_NUM/2+2
        // cycles; a restart at this point implies a longer total wait.
        Check(cyc >= ROW_NUM/2, "T3c: restart actually re-ran the scan");

        // ============================================================
        $display("--- T4: scan-collision restart ---");
        // ============================================================
        rst = 1; repeat (2) @(negedge clk); rst = 0; @(negedge clk);
        ClearMem();
        mem[4][6] = 19'h1BEEF; memValid[4][6] = 1;
        Alloc(19'h1BEEF, id0, ep0);
        repeat (1) @(posedge clk);
        @(negedge clk); collideNext = 1;     // poison exactly one data return
        @(negedge clk); collideNext = 0;
        WaitDone(id0, ep0, cyc);
        ExpectQuery(19'h1BEEF, 1, 4, 6, "T4 after collision restart");
        Check(cyc >= ROW_NUM/2, "T4: collision actually re-ran the scan");

        // ============================================================
        $display("--- T5: table-full busy + reuse epoch ---");
        // ============================================================
        rst = 1; repeat (2) @(negedge clk); rst = 0; @(negedge clk);
        ClearMem();
        for (int sp = 0; sp < SCAN_N; sp++)   // freeze scans: entries stay SCANNING
            scanGrant[sp] = 0;
        for (int i = 0; i < ENTRY_NUM; i++)
            Alloc(19'h14000 + TAG_WIDTH'(i), idT[i], epT[i]);
        @(negedge clk);
        allocReq[0] = 1; allocTag[0] = 19'h15000;   // 5th tag: must be refused
        #1;
        Check(!allocGrant[0], "T5: allocation refused while all entries scan");
        @(negedge clk);
        allocReq[0] = 0;
        for (int sp = 0; sp < SCAN_N; sp++)   // let everything finish
            scanGrant[sp] = 1;
        waitCnt = 0;
        while (!(entryDone[idT[0]] && entryDone[idT[1]] &&
                 entryDone[idT[2]] && entryDone[idT[3]]) && waitCnt < 300) begin
            @(posedge clk); waitCnt++;
        end
        Check(waitCnt < 300, "T5: all four scans complete");
        // DONE entries are NOT reusable by allocation (their owners still
        // wait); a consuming serve must free a slot first.
        @(negedge clk);
        allocReq[0] = 1; allocTag[0] = 19'h15000;
        #1;
        Check(!allocGrant[0], "T5: DONE entries are not reused by allocation");
        @(negedge clk);
        allocReq[0] = 0;
        @(negedge clk);
        queryTag[0] = 19'h14000; queryConsume[0] = 1;   // free one slot
        @(negedge clk);
        queryConsume[0] = 0;
        Alloc(19'h15000, id1, ep1);           // claims the freed slot
        WaitDone(id1, ep1, cyc);
        ExpectQuery(19'h15000, 0, 0, 0, "T5 freed-slot entry result");

        // ============================================================
        $display("--- T7: orphan expiry ---");
        // ============================================================
        // Fresh setup: fill the table with orphans (DONE, never consumed)
        // and measure from their completion that reclamation happens at
        // the fixed timeout — not sooner, not never.
        rst = 1; repeat (2) @(negedge clk); rst = 0; @(negedge clk);
        ClearMem();
        for (int i = 0; i < ENTRY_NUM; i++)
            Alloc(19'h16000 + TAG_WIDTH'(i), idT[i], epT[i]);
        waitCnt = 0;
        while (!(entryDone[idT[0]] && entryDone[idT[1]] &&
                 entryDone[idT[2]] && entryDone[idT[3]]) && waitCnt < 300) begin
            @(posedge clk); waitCnt++;
        end
        Check(waitCnt < 300, "T7: orphan set completes scanning");
        waitCnt = 0;
        while (waitCnt < 200) begin
            @(negedge clk);
            allocReq[0] = 1; allocTag[0] = 19'h17000;
            #1;
            if (allocGrant[0]) break;
            @(negedge clk);
            allocReq[0] = 0;
            waitCnt++;
        end
        // Each poll iteration is ~2 cycles; ORPHAN_TIMEOUT=64 cycles from
        // each entry's DONE => the first grant lands near iteration ~25-35.
        Check(waitCnt >= 15 && waitCnt < 60,
              "T7: orphaned DONE entries expire after the fixed timeout");
        @(negedge clk);
        allocReq[0] = 0;

        // ============================================================
        $display("--- T6: one-shot results (recency-channel closure) ---");
        // ============================================================
        rst = 1; repeat (2) @(negedge clk); rst = 0; @(negedge clk);
        ClearMem();
        mem[3][1] = 19'h17777; memValid[3][1] = 1;
        Alloc(19'h17777, id0, ep0);
        WaitDone(id0, ep0, cyc0);
        // Consuming serve frees the entry
        @(negedge clk);
        queryTag[0] = 19'h17777; queryConsume[0] = 1;
        #1;
        Check(queryDone[0] && queryHit[0], "T6: consuming serve sees the result");
        @(negedge clk);
        queryConsume[0] = 0;
        #1;
        Check(!queryPresent[0], "T6: entry freed after a consuming serve");
        // A repeat access must pay the FULL constant-time search again —
        // no recency-dependent fast path may exist.
        Alloc(19'h17777, id1, ep1);
        WaitDone(id1, ep1, cyc);
        Check(cyc == cyc0,
              "T6: repeated access pays the same constant search latency");

        // ============================================================
        if (errorCount == 0)
            $display("==== ALL FaSearchTable TESTS PASSED ====");
        else
            $display("==== %0d FAILURES ====", errorCount);
        $finish;
    end

endmodule : TestFaSearchTable

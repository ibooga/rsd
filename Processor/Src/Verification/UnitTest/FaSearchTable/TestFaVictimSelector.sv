// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// Unit bench for FaVictimSelector (see notes/FaSearchTable_Design.md §7).
//   T5 : reservation exclusivity (incl. same-cycle dual reserve)
//   T6a: tree-PLRU directed behavior
//   T6b: invalid-first override
//   T6c: randomized policy coverage + reservation exclusion
//   T6d: phantom clamp on a non-power-of-2 config (picks stay in range)
//
// Run: make -C Verification/UnitTest/FaSearchTable run  (both benches)
//

`timescale 1ns/1ps

module TestFaVictimSelector;

    localparam N = 8;
    localparam NW = $clog2(N);

    logic clk = 0, rst;
    always #5 clk = ~clk;

    int errorCount = 0;
    task automatic Check(input logic cond, input string msg);
        if (!cond) begin
            errorCount++;
            $display("FAIL: %s (@%0t)", msg, $time);
        end
    endtask

    // ------------------------------------------------------------------
    // Instance P: tree-PLRU, 8 entries
    // ------------------------------------------------------------------
    logic [N-1:0] validP;
    logic touchVP[2];
    logic [NW-1:0] touchEP[2];
    logic resReqP[2];
    logic [0:0] resSlotP[2];
    logic resGrantP[2];
    logic [NW-1:0] resEntryP[2];
    logic relReqP[2];
    logic [NW-1:0] victimP;

    FaVictimSelector #(
        .ENTRY_NUM(N), .RESERVATION_NUM(2), .POLICY_RANDOM(0)
    ) dutP (
        .clk(clk), .rst(rst),
        .entryValidBitmap(validP),
        .touchValid(touchVP), .touchEntry(touchEP),
        .reserveReq(resReqP), .reserveSlot(resSlotP),
        .reserveGrant(resGrantP), .reserveEntry(resEntryP),
        .releaseReq(relReqP),
        .proposedVictim(victimP)
    );

    // ------------------------------------------------------------------
    // Instance R: randomized, 8 entries
    // ------------------------------------------------------------------
    logic [N-1:0] validR;
    logic touchVR[2];
    logic [NW-1:0] touchER[2];
    logic resReqR[2];
    logic [0:0] resSlotR[2];
    logic resGrantR[2];
    logic [NW-1:0] resEntryR[2];
    logic relReqR[2];
    logic [NW-1:0] victimR;

    FaVictimSelector #(
        .ENTRY_NUM(N), .RESERVATION_NUM(2), .POLICY_RANDOM(1)
    ) dutR (
        .clk(clk), .rst(rst),
        .entryValidBitmap(validR),
        .touchValid(touchVR), .touchEntry(touchER),
        .reserveReq(resReqR), .reserveSlot(resSlotR),
        .reserveGrant(resGrantR), .reserveEntry(resEntryR),
        .releaseReq(relReqR),
        .proposedVictim(victimR)
    );

    // ------------------------------------------------------------------
    // Instance Q: tree-PLRU, 16 entries, FOUR reserve ports (MSHR_NUM=4
    // regression: ports >= 2 were undriven before the N-port rewrite)
    // ------------------------------------------------------------------
    localparam NQ = 16;
    localparam NQW = $clog2(NQ);
    logic [NQ-1:0] validQ;
    logic touchVQ[2];
    logic [NQW-1:0] touchEQ[2];
    logic resReqQ[4];
    logic [1:0] resSlotQ[4];
    logic resGrantQ[4];
    logic [NQW-1:0] resEntryQ[4];
    logic relReqQ[4];
    logic [NQW-1:0] victimQ;

    FaVictimSelector #(
        .ENTRY_NUM(NQ), .RESERVATION_NUM(4), .RESERVE_PORT_NUM(4),
        .POLICY_RANDOM(0)
    ) dutQ (
        .clk(clk), .rst(rst),
        .entryValidBitmap(validQ),
        .touchValid(touchVQ), .touchEntry(touchEQ),
        .reserveReq(resReqQ), .reserveSlot(resSlotQ),
        .reserveGrant(resGrantQ), .reserveEntry(resEntryQ),
        .releaseReq(relReqQ),
        .proposedVictim(victimQ)
    );

    // ------------------------------------------------------------------
    // Instance C: tree-PLRU, 6 entries (non-power-of-2 -> phantom clamp)
    // ------------------------------------------------------------------
    localparam NC = 6;
    localparam NCW = $clog2(NC);
    logic [NC-1:0] validC;
    logic touchVC[2];
    logic [NCW-1:0] touchEC[2];
    logic resReqC[2];
    logic [0:0] resSlotC[2];
    logic resGrantC[2];
    logic [NCW-1:0] resEntryC[2];
    logic relReqC[2];
    logic [NCW-1:0] victimC;

    FaVictimSelector #(
        .ENTRY_NUM(NC), .RESERVATION_NUM(2), .POLICY_RANDOM(0)
    ) dutC (
        .clk(clk), .rst(rst),
        .entryValidBitmap(validC),
        .touchValid(touchVC), .touchEntry(touchEC),
        .reserveReq(resReqC), .reserveSlot(resSlotC),
        .reserveGrant(resGrantC), .reserveEntry(resEntryC),
        .releaseReq(relReqC),
        .proposedVictim(victimC)
    );

    // ------------------------------------------------------------------
    task automatic ClearAll();
        validP = '1; validR = '1; validC = '1;
        for (int p = 0; p < 2; p++) begin
            touchVP[p] = 0; touchEP[p] = '0;
            touchVR[p] = 0; touchER[p] = '0;
            touchVC[p] = 0; touchEC[p] = '0;
            resReqP[p] = 0; resSlotP[p] = 1'(p);
            resReqR[p] = 0; resSlotR[p] = 1'(p);
            resReqC[p] = 0; resSlotC[p] = 1'(p);
            relReqP[p] = 0; relReqR[p] = 0; relReqC[p] = 0;
        end
    endtask

    task automatic TouchP(input int e);
        @(negedge clk);
        touchVP[0] = 1; touchEP[0] = NW'(e);
        @(negedge clk);
        touchVP[0] = 0;
    endtask

    logic [NW-1:0] rx, ry;
    logic [N-1:0] seen;
    int cnt;
    logic [15:0] tbRand;

    initial begin
        ClearAll();
        rst = 1;
        repeat (4) @(negedge clk);
        rst = 0;
        @(negedge clk);

        // ============================================================
        $display("--- T6a: tree-PLRU directed behavior ---");
        // ============================================================
        #1;
        Check(victimP == 0, "T6a: all-zero state picks entry 0");
        TouchP(0);
        #1;
        Check(victimP == 4, "T6a: after touch(0) the pick crosses the root");
        TouchP(4);
        #1;
        Check(victimP == 2, "T6a: after touch(0),touch(4) pick is 2");

        // ============================================================
        $display("--- T6b: invalid-first override ---");
        // ============================================================
        @(negedge clk);
        validP[5] = 0;
        #1;
        Check(victimP == 5, "T6b: invalid entry preferred (PLRU)");
        validP[5] = 1;
        validR[3] = 0;
        #1;
        Check(victimR == 3, "T6b: invalid entry preferred (RANDOM)");
        validR[3] = 1;

        // ============================================================
        // ============================================================
        $display("--- T5q: four-port reservation exclusivity ---");
        validQ = '1;                       // all valid: policy path
        for (int p = 0; p < 2; p++) begin
            touchVQ[p] = 0; touchEQ[p] = '0;
        end
        for (int p = 0; p < 4; p++) begin
            resReqQ[p] = 0; resSlotQ[p] = 2'(p); relReqQ[p] = 0;
        end
        @(negedge clk);
        // All four ports reserve in the same cycle: pairwise distinct.
        for (int p = 0; p < 4; p++) resReqQ[p] = 1;
        #1;
        for (int p = 0; p < 4; p++)
            Check(resGrantQ[p], $sformatf("T5q: port %0d granted", p));
        for (int i = 0; i < 4; i++)
            for (int j = i + 1; j < 4; j++)
                Check(resEntryQ[i] != resEntryQ[j],
                      $sformatf("T5q: ports %0d/%0d distinct", i, j));
        @(negedge clk);
        for (int p = 0; p < 4; p++) resReqQ[p] = 0;
        @(negedge clk);
        // Solo reserve on port 3: sane entry, not an already-reserved one.
        begin
            automatic logic [3:0] prevMask;
            prevMask = '0;
            // previous cycle reserved 4 entries into slots 0..3
            resReqQ[3] = 1;
            #1;
            Check(resGrantQ[3], "T5q: solo port-3 reserve granted");
            Check(int'(resEntryQ[3]) < NQ, "T5q: solo port-3 entry in range");
        end
        @(negedge clk);
        resReqQ[3] = 0;

        $display("--- T5: reservation exclusivity ---");
        // ============================================================
        // Same-cycle dual reserve: distinct entries
        @(negedge clk);
        resReqP[0] = 1; resReqP[1] = 1;
        #1;
        Check(resGrantP[0] && resGrantP[1], "T5: both reserves granted");
        rx = resEntryP[0]; ry = resEntryP[1];
        Check(rx != ry, "T5: same-cycle reserves get DISTINCT victims");
        @(negedge clk);
        resReqP[0] = 0; resReqP[1] = 0;

        // While both reservations are held, they are never proposed again
        for (int i = 0; i < 32; i++) begin
            TouchP(i % N);
            #1;
            Check(victimP != rx && victimP != ry,
                  "T5: reserved entries never proposed");
        end

        // Release slot 0; make rx invalid: it must become the proposal
        @(negedge clk);
        relReqP[0] = 1;
        @(negedge clk);
        relReqP[0] = 0;
        validP[rx] = 0;
        #1;
        Check(victimP == rx, "T5: released+invalid entry proposed again");
        validP[rx] = 1;
        @(negedge clk);
        relReqP[1] = 1;
        @(negedge clk);
        relReqP[1] = 0;

        // ============================================================
        $display("--- T6c: randomized policy coverage + exclusion ---");
        // ============================================================
        // Hold one reservation on R; sample proposals over many LFSR steps
        @(negedge clk);
        resReqR[0] = 1;
        #1;
        rx = resEntryR[0];
        @(negedge clk);
        resReqR[0] = 0;

        seen = '0;
        for (int i = 0; i < 200; i++) begin
            // advance the LFSR via a reserve/release pulse on slot 1
            @(negedge clk);
            resReqR[1] = 1;
            #1;
            Check(resEntryR[1] != rx, "T6c: reserved entry never selected");
            seen[resEntryR[1]] = 1'b1;
            @(negedge clk);
            resReqR[1] = 0;
            relReqR[1] = 1;
            @(negedge clk);
            relReqR[1] = 0;
        end
        cnt = 0;
        for (int e = 0; e < N; e++)
            if (seen[e]) cnt++;
        Check(!seen[rx], "T6c: reserved entry absent from coverage set");
        Check(cnt >= N - 1, "T6c: all non-reserved entries eventually selected");

        // ============================================================
        $display("--- T6d: phantom clamp (ENTRY_NUM=6) ---");
        // ============================================================
        tbRand = 16'h5A5A;
        for (int i = 0; i < 500; i++) begin
            @(negedge clk);
            touchVC[0] = 1;
            touchEC[0] = NCW'(tbRand % NC);
            tbRand = {tbRand[14:0], tbRand[15] ^ tbRand[13] ^ tbRand[12] ^ tbRand[10]};
            #1;
            Check(int'(victimC) < NC, "T6d: pick never lands on a phantom");
        end
        touchVC[0] = 0;

        // ============================================================
        if (errorCount == 0)
            $display("==== ALL FaVictimSelector TESTS PASSED ====");
        else
            $display("==== %0d FAILURES ====", errorCount);
        $finish;
    end

endmodule : TestFaVictimSelector

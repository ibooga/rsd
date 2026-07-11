// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// Unit bench for HybFaTagArray (notes/HybDCache_TwoRegion_Design.md §4.5).
//   T1: registered read-first staging parity vs a golden model, under
//       random dual-port stimulus (reads and writes every cycle)
//   T2: valid-plane coherence with the golden committed state
//   T3: read-during-write same port returns OLD data (read-first);
//       new data visible the following cycle
//   T4: dual-port independence — same-cycle writes to different entries
//       both land; same-cycle reads on both ports both correct
//   T5: flash reset clears every valid bit in one cycle; tags remain
//       readable but invalid
//
// Run: make -C Verification/UnitTest/FaSearchTable run  (all benches)
//

`timescale 1ns/1ps

module TestHybFaTagArray;

    localparam ROW_NUM   = 8;
    localparam WAY_NUM   = 8;
    localparam TAG_WIDTH = 19;
    localparam PORT_NUM  = 2;
    localparam ROW_W = $clog2(ROW_NUM);
    localparam WAY_W = $clog2(WAY_NUM);
    localparam ENTRY_NUM = ROW_NUM * WAY_NUM;

    logic clk = 0, rst;
    always #5 clk = ~clk;

    int errorCount = 0;
    task automatic Check(input logic cond, input string msg);
        if (!cond) begin
            errorCount++;
            $display("FAIL: %s (@%0t)", msg, $time);
        end
    endtask

    logic [ROW_W-1:0]     row       [PORT_NUM];
    logic                 we        [PORT_NUM];
    logic [WAY_W-1:0]     writeWay  [PORT_NUM];
    logic [TAG_WIDTH-1:0] writeTag  [PORT_NUM];
    logic                 writeValid[PORT_NUM];
    logic [TAG_WIDTH-1:0] readTag  [WAY_NUM][PORT_NUM];
    logic                 readValid[WAY_NUM][PORT_NUM];
    logic [ENTRY_NUM-1:0] validBits;

    HybFaTagArray #(
        .ROW_NUM(ROW_NUM), .WAY_NUM(WAY_NUM),
        .TAG_WIDTH(TAG_WIDTH), .PORT_NUM(PORT_NUM)
    ) dut (
        .clk(clk), .rst(rst),
        .row(row), .we(we), .writeWay(writeWay),
        .writeTag(writeTag), .writeValid(writeValid),
        .readTag(readTag), .readValid(readValid),
        .validBits(validBits)
    );

    // ------------------------------------------------------------------
    // Golden model: committed state + expected registered read outputs.
    // ------------------------------------------------------------------
    logic [TAG_WIDTH-1:0] refTags  [ROW_NUM][WAY_NUM];
    logic                 refValids[ROW_NUM][WAY_NUM];
    logic [TAG_WIDTH-1:0] expTag  [WAY_NUM][PORT_NUM];
    logic                 expValid[WAY_NUM][PORT_NUM];
    logic                 expKnown;   // outputs defined once a read happened

    task automatic GoldenStep;
        // Sample read-first expectations from committed state, then
        // apply this cycle's writes — mirroring the NBA semantics.
        for (int p = 0; p < PORT_NUM; p++) begin
            for (int w = 0; w < WAY_NUM; w++) begin
                expTag[w][p]   = refTags[row[p]][w];
                expValid[w][p] = refValids[row[p]][w];
            end
        end
        for (int p = 0; p < PORT_NUM; p++) begin
            if (we[p]) begin
                refTags[row[p]][writeWay[p]]   = writeTag[p];
                refValids[row[p]][writeWay[p]] = writeValid[p];
            end
        end
        if (rst) begin
            for (int r = 0; r < ROW_NUM; r++)
                for (int w = 0; w < WAY_NUM; w++)
                    refValids[r][w] = 1'b0;
        end
    endtask

    task automatic CompareOutputs(input string tag);
        for (int p = 0; p < PORT_NUM; p++) begin
            for (int w = 0; w < WAY_NUM; w++) begin
                if (expValid[w][p]) begin
                    // Tag contents are only defined for valid entries
                    // (tags are not reset; consumers are valid-qualified).
                    Check(readTag[w][p] === expTag[w][p],
                        $sformatf("%s: readTag[%0d][%0d]", tag, w, p));
                end
                Check(readValid[w][p] === expValid[w][p],
                    $sformatf("%s: readValid[%0d][%0d]", tag, w, p));
            end
        end
    endtask

    task automatic ComparePlane(input string tag);
        for (int r = 0; r < ROW_NUM; r++) begin
            for (int w = 0; w < WAY_NUM; w++) begin
                Check(validBits[(r << WAY_W) | w] === refValids[r][w],
                    $sformatf("%s: validBits[r%0d w%0d]", tag, r, w));
            end
        end
    endtask

    task automatic Idle;
        for (int p = 0; p < PORT_NUM; p++) begin
            we[p] = 0;
            row[p] = '0;
            writeWay[p] = '0;
            writeTag[p] = '0;
            writeValid[p] = 0;
        end
    endtask

    // Drive one cycle: inputs are set before the edge; golden model
    // steps with the same pre-edge view; outputs compared after.
    task automatic Step(input string tag, input logic compare);
        GoldenStep();
        @(posedge clk);
        #1;
        if (compare) begin
            CompareOutputs(tag);
            ComparePlane(tag);
        end
    endtask

    initial begin
        // Reset: valid plane must flash-clear.
        Idle();
        rst = 1;
        Step("rst0", 0);
        Step("rst1", 0);
        for (int r = 0; r < ROW_NUM; r++)
            for (int w = 0; w < WAY_NUM; w++)
                refValids[r][w] = 1'b0;
        rst = 0;
        // One idle cycle so read outputs latch defined (post-reset) state.
        Step("post-rst-settle", 0);
        Check(validBits === '0, "T5a: flash reset clears the whole plane");

        // ----------------------------------------------------------
        // T3: read-during-write same port is read-first.
        // ----------------------------------------------------------
        // Prime row 3 way 2.
        we[0] = 1; row[0] = 3; writeWay[0] = 2;
        writeTag[0] = 19'h1_2345; writeValid[0] = 1;
        Step("T3-prime", 1);
        Idle();
        // Read row 3 while overwriting the same entry.
        we[0] = 1; row[0] = 3; writeWay[0] = 2;
        writeTag[0] = 19'h5_4321; writeValid[0] = 1;
        row[1] = 3;
        Step("T3-rdw", 1);   // golden expects OLD value (read-first)
        Check(readTag[2][0] === 19'h1_2345, "T3: same-port read-during-write returns old data");
        Idle();
        row[0] = 3;
        Step("T3-after", 1);
        Check(readTag[2][0] === 19'h5_4321, "T3: new data visible next cycle");

        // ----------------------------------------------------------
        // T4: dual-port independence.
        // ----------------------------------------------------------
        Idle();
        we[0] = 1; row[0] = 1; writeWay[0] = 0;
        writeTag[0] = 19'h0_00AA; writeValid[0] = 1;
        we[1] = 1; row[1] = 6; writeWay[1] = 7;
        writeTag[1] = 19'h0_00BB; writeValid[1] = 1;
        Step("T4-write", 1);
        Idle();
        row[0] = 6; row[1] = 1;
        Step("T4-read", 1);
        Check(readTag[7][0] === 19'h0_00BB && readValid[7][0],
            "T4: port0 reads port1's write");
        Check(readTag[0][1] === 19'h0_00AA && readValid[0][1],
            "T4: port1 reads port0's write");
        // Same row, different ways, same cycle (legal; assertion covers
        // only same row AND same way).
        Idle();
        we[0] = 1; row[0] = 4; writeWay[0] = 1;
        writeTag[0] = 19'h0_0011; writeValid[0] = 1;
        we[1] = 1; row[1] = 4; writeWay[1] = 5;
        writeTag[1] = 19'h0_0055; writeValid[1] = 1;
        Step("T4-samerow", 1);
        Idle();
        row[0] = 4;
        Step("T4-samerow-read", 1);
        Check(readTag[1][0] === 19'h0_0011 && readTag[5][0] === 19'h0_0055,
            "T4: same-row different-way dual write lands on both ways");

        // ----------------------------------------------------------
        // T1/T2: randomized stimulus vs golden model.
        // ----------------------------------------------------------
        for (int i = 0; i < 3000; i++) begin
            for (int p = 0; p < PORT_NUM; p++) begin
                row[p]        = ROW_W'($urandom());
                we[p]         = $urandom_range(0, 2) == 0;
                writeWay[p]   = WAY_W'($urandom());
                writeTag[p]   = TAG_WIDTH'($urandom());
                writeValid[p] = $urandom_range(0, 3) != 0;
            end
            // Avoid the (asserted-illegal) same-entry dual write.
            if (we[0] && we[1] && row[0] == row[1] &&
                writeWay[0] == writeWay[1]
            ) begin
                we[1] = 0;
            end
            Step($sformatf("T1-rand%0d", i), 1);
        end

        // ----------------------------------------------------------
        // T5: flash reset mid-run.
        // ----------------------------------------------------------
        Idle();
        rst = 1;
        Step("T5-flash", 0);
        rst = 0;
        for (int r = 0; r < ROW_NUM; r++)
            for (int w = 0; w < WAY_NUM; w++)
                refValids[r][w] = 1'b0;
        Check(validBits === '0, "T5b: mid-run flash reset clears the plane in one cycle");
        row[0] = 3; row[1] = 6;
        Step("T5-read", 1);
        for (int w = 0; w < WAY_NUM; w++) begin
            Check(!readValid[w][0] && !readValid[w][1],
                $sformatf("T5c: all ways invalid after flash reset (way %0d)", w));
        end

        if (errorCount == 0)
            $display("==== ALL HybFaTagArray TESTS PASSED ====");
        else
            $display("==== %0d FAILURES ====", errorCount);
        $finish;
    end

endmodule : TestHybFaTagArray

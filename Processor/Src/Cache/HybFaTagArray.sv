// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// HybFaTagArray: flip-flop tag storage for the FA region (region W) of
// the two-region HybDCache tag array (design:
// notes/HybDCache_TwoRegion_Design.md §3.2).
//
// Region W is FA_ROW_NUM x WAY_NUM x (tag+valid) — ~1.3 kbit at the
// default geometry — for which flip-flops are the appropriate medium
// (depth-8 SRAM shapes are below the proven compiler envelope). The
// module is deliberately cycle-identical to BlockTrueDualPortRAM's
// registered read-first behavior so the surrounding controllers see no
// timing difference, and it adds what SRAM cannot provide:
//   - an exposed combinational valid plane (replaces the tagValidBitmap
//     shadow register and its update rules),
//   - one-cycle flash clear of all valid bits at reset (no dependence
//     on the multi-cycle reset sweep).
// FFs genuinely do not corrupt on same-address dual access, so unlike
// the SRAM primitives there is no corruption model here — faithful, not
// a relaxation. The same-entry write-write assertion is carried over
// from BlockTrueDualPortRAM as the backstop for the region-routing
// layer above.
//
// Entry numbering of the valid plane matches FaRowWayToEntry:
// entry = (row << WAY_WIDTH) | way. WAY_NUM must be a power of two.
//
// Parameter-pure: no project imports; unit-tested in isolation
// (Verification/UnitTest/FaSearchTable/TestHybFaTagArray.sv).
//

module HybFaTagArray #(
    parameter ROW_NUM   = 8,
    parameter WAY_NUM   = 8,
    parameter TAG_WIDTH = 19,
    parameter PORT_NUM  = 2,
    localparam ROW_WIDTH = (ROW_NUM <= 1) ? 1 : $clog2(ROW_NUM),
    localparam WAY_WIDTH = (WAY_NUM <= 1) ? 1 : $clog2(WAY_NUM),
    localparam ENTRY_NUM = ROW_NUM * WAY_NUM
)(
    input  logic clk,
    input  logic rst,

    // Per access port: one row address shared by all ways (the same
    // discipline as the per-way BlockTrueDualPortRAM bank it replaces).
    input  logic [ROW_WIDTH-1:0] row       [PORT_NUM],
    input  logic                 we        [PORT_NUM],
    input  logic [WAY_WIDTH-1:0] writeWay  [PORT_NUM],
    input  logic [TAG_WIDTH-1:0] writeTag  [PORT_NUM],
    input  logic                 writeValid[PORT_NUM],

    // Registered read: all ways of row[p], data of the PREVIOUS cycle's
    // address (read-first, matching BlockTrueDualPortRAM).
    output logic [TAG_WIDTH-1:0] readTag  [WAY_NUM][PORT_NUM],
    output logic                 readValid[WAY_NUM][PORT_NUM],

    // Combinational valid plane: committed valid bits as of the last
    // clock edge; bit (row << WAY_WIDTH) | way.
    output logic [ENTRY_NUM-1:0] validBits
);

    // The valid-plane numbering relies on WAY_NUM being a power of two
    // (as FaRowWayToEntry does).
    generate
        if (WAY_NUM != (1 << WAY_WIDTH)) begin : gen_way_num_check
            $error("HybFaTagArray: WAY_NUM must be a power of two");
        end
    endgenerate

    logic [TAG_WIDTH-1:0] tags  [ROW_NUM][WAY_NUM];
    logic [ENTRY_NUM-1:0] valids;

    assign validBits = valids;

    function automatic int EntryOf(input int r, input int w);
        return (r << WAY_WIDTH) | w;
    endfunction

    always_ff @(posedge clk) begin
        // Registered read-first reads: NBA sampling makes these the
        // pre-write values even when the same entry is written below.
        for (int p = 0; p < PORT_NUM; p++) begin
            for (int w = 0; w < WAY_NUM; w++) begin
                readTag[w][p]   <= tags[row[p]][w];
                readValid[w][p] <= valids[EntryOf(int'(row[p]), w)];
            end
        end

        for (int p = 0; p < PORT_NUM; p++) begin
            if (we[p]) begin
                tags[row[p]][writeWay[p]] <= writeTag[p];
                valids[EntryOf(int'(row[p]), int'(writeWay[p]))]
                    <= writeValid[p];
            end
        end

        // Flash clear (last assignment wins over any same-cycle write).
        // Tags are not reset: every consumer is valid-qualified.
        if (rst) begin
            valids <= '0;
        end
    end

`ifndef RSD_SYNTHESIS
    // Same-entry write-write: carried over from BlockTrueDualPortRAM —
    // the backstop for bugs in the region-routing layer above.
    always_ff @(posedge clk) begin
        for (int i = 0; i < PORT_NUM; i++) begin
            for (int j = 0; j < PORT_NUM; j++) begin
                if (i != j && we[i] && we[j] &&
                    row[i] == row[j] && writeWay[i] == writeWay[j]
                ) begin
                    $error("HybFaTagArray: ports %0d,%0d write the same entry (row=%0d way=%0d)",
                        i, j, row[i], writeWay[i]);
                end
            end
            if (int'(row[i]) >= ROW_NUM) begin
                $error("HybFaTagArray: port %0d row %0d out of range", i, row[i]);
            end
        end
    end
`endif

endmodule : HybFaTagArray

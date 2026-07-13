// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Hybrid Data Cache — shared arrays, SA+FA controller mux
//
// This entire file is compiled for both the hybrid build
// (RSD_USE_HYB_DCACHE) and the pure-FA build (RSD_USE_FA_DCACHE), which
// reuses these modules with FA forced at reset and mode switching
// disabled. All FA types (FaDCacheEntryPath, etc.) are guaranteed to be
// available under either define.
//

`ifdef RSD_HYB_DCACHE_COMPILE

`include "BasicMacros.sv"

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import MemoryMapTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;


// =========================================================================
// Address helper functions for HybDCache controllers
//
// The standard To*/Fa* functions are broken under HYB mode because
// DCACHE_TAG_BIT_WIDTH is set to FA width (19 bits), which makes the
// SA index extraction produce an invalid bit range. These HybSA_/HybFA_
// functions use the correct geometry for each controller.
// =========================================================================

// SA controller: extract index from full address
/* verilator lint_off SELRANGE */
function automatic DCacheIndexPath HybSA_ToIndexPartFromFullAddr(input PhyAddrPath addr);
    return addr[DCACHE_INDEX_BIT_WIDTH + DCACHE_LINE_BYTE_NUM_BIT_WIDTH - 1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
endfunction
/* verilator lint_on SELRANGE */

// SA controller: extract tag (SA width, zero-extended to DCacheTagPath)
function automatic DCacheTagPath HybSA_ToTagPartFromFullAddr(input PhyAddrPath addr);
    DCacheTagPath tag;
    tag = '0;
    tag[DCACHE_SA_TAG_BIT_WIDTH-1:0] = addr[PHY_ADDR_WIDTH - 1 : DCACHE_INDEX_BIT_WIDTH + DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
    return tag;
endfunction

// SA controller: build full address from index and tag
function automatic PhyAddrPath HybSA_BuildFullAddr(input DCacheIndexPath index, input DCacheTagPath tag);
    return {tag[DCACHE_SA_TAG_BIT_WIDTH-1:0], index, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
endfunction

// FA controller: index always 0 (serializes MSHR conflict checks)
function automatic DCacheIndexPath HybFA_ToIndexPartFromFullAddr(input PhyAddrPath addr);
    return '0;
endfunction

// FA controller: tag = full address minus line offset
function automatic DCacheTagPath HybFA_ToTagPartFromFullAddr(input PhyAddrPath addr);
    return addr[PHY_ADDR_WIDTH - 1 : PHY_ADDR_WIDTH - DCACHE_TAG_BIT_WIDTH];
endfunction

// FA controller: build full address from tag (no index in FA address)
function automatic PhyAddrPath HybFA_BuildFullAddr(input DCacheIndexPath index, input DCacheTagPath tag);
    return {tag, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
endfunction

// Line-aligned address (same for both controllers)
function automatic PhyAddrPath HybToLineAddrFromFullAddr(input PhyAddrPath addr);
    return {addr[PHY_ADDR_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH], {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
endfunction

// FA entry <-> (row, way) conversions. An FA entry ID enumerates all
// WAY_NUM x FA_ROW_NUM cache locations for global victim selection.
function automatic DCacheIndexPath FaEntryToRow(FaDCacheEntryPath entry);
    return entry >> DCACHE_WAY_BIT_NUM;
endfunction

function automatic DCacheWayPath FaEntryToWay(FaDCacheEntryPath entry);
    return entry[DCACHE_WAY_BIT_NUM-1:0];
endfunction

function automatic FaDCacheEntryPath FaRowWayToEntry(DCacheIndexPath row, DCacheWayPath way);
    return (FaDCacheEntryPath'(row) << DCACHE_WAY_BIT_NUM) | FaDCacheEntryPath'(way);
endfunction

// Merge stored data and fetched line
function automatic void HybMergeStoreDataToLine(
    output DCacheLinePath dstLine,
    input DCacheLinePath fetchedLine,
    input DCacheLinePath storedLine,
    input logic [DCACHE_LINE_BYTE_NUM-1:0] storedDirty
);
    for (int i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
        for (int b = 0; b < 8; b++) begin
            dstLine[i*8 + b] = storedDirty[i] ? storedLine[i*8 + b] : fetchedLine[i*8 + b];
        end
    end
endfunction


//
// --- Shared array module for HybDCache ---
//
// Instantiates tag, data, and dirty arrays once (SA-depth, FA-width tags).
// Contains both SA per-set LRU and FA global LRU, selected by activeFA.
// The replArrayDataOut output provides the eviction way from whichever
// LRU scheme is active.
//
module HybDCacheArray(HybDCacheIF.HybDCacheArray port);

    // =========================================================================
    // Data array signals (per-way wide, byte write enable)
    // =========================================================================
    logic dataArrayWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheByteEnablePath dataArrayByteWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath dataArrayIndex[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayIn[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayReadWayReg[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayReadWay[DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDoesReadEvictedWayReg[DCACHE_ARRAY_PORT_NUM];

    // =========================================================================
    // Dirty array signals (per-way, separate from LRU for controller sharing)
    // =========================================================================
    logic           dataArrayDirtyIn[DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDirtyOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

    // =========================================================================
    // Tag array signals — two-region storage
    // (notes/HybDCache_TwoRegion_Design.md §3/§4.1)
    //
    // Region W: rows 0..FA_ROW_NUM-1, full FA-width words, FF module.
    // Region N: rows FA_ROW_NUM.., narrow SA-width words, SRAM macro
    // (the plain DCache's 64x14 shape). The logical view below stays
    // uniform: tagArrayIn/Out are full-width; region N zero-extends.
    // =========================================================================
    localparam HYB_TAG_HAS_REGION_N = (DCACHE_INDEX_NUM > DCACHE_FA_ROW_NUM);
    localparam HYB_FA_ROW_W =
        (DCACHE_FA_ROW_NUM <= 1) ? 1 : $clog2(DCACHE_FA_ROW_NUM);
    localparam HYB_NARROW_TAG_BITS = DCACHE_SA_TAG_BIT_WIDTH + 1;

    // Exact-depth parameterization: the narrow region NEEDS exactly the
    // SA-only rows (INDEX_NUM - FA_ROW_NUM); the INSTANTIATED depth is
    // chosen per geometry from the macro shapes that actually exist
    // (padded when the exact depth is not a known-legal shape — see
    // CONF_DCACHE_NARROW_TAG_DEPTH). Physical addressing is relocated
    // by FA_ROW_NUM so an exact-depth SRAM has zero idle rows.
    localparam HYB_NARROW_ROW_NUM = DCACHE_INDEX_NUM - DCACHE_FA_ROW_NUM;
    localparam HYB_NARROW_DEPTH   = DCACHE_NARROW_TAG_DEPTH;
    localparam HYB_NARROW_IDX_W   =
        (HYB_NARROW_DEPTH <= 1) ? 1 : $clog2(HYB_NARROW_DEPTH);

    generate
        if (HYB_TAG_HAS_REGION_N &&
            HYB_NARROW_DEPTH < HYB_NARROW_ROW_NUM
        ) begin : gen_narrow_depth_check
            $error("HybDCacheArray: DCACHE_NARROW_TAG_DEPTH is smaller than the narrow region's row count");
        end
    endgenerate

    logic tagArrayWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath tagArrayIndex[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayIn[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

    // Region routing
    logic tagIndexIsRegionW[DCACHE_ARRAY_PORT_NUM];
    logic tagWasRegionW[DCACHE_ARRAY_PORT_NUM];   // read-stage select (per port)

    // Region W (FF module) port signals
    logic [HYB_FA_ROW_W-1:0]          tagWRow[DCACHE_ARRAY_PORT_NUM];
    logic                             tagWWE[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath                     tagWWay[DCACHE_ARRAY_PORT_NUM];
    logic [DCACHE_TAG_BIT_WIDTH-1:0]  tagWWriteTag[DCACHE_ARRAY_PORT_NUM];
    logic                             tagWWriteValid[DCACHE_ARRAY_PORT_NUM];
    logic [DCACHE_TAG_BIT_WIDTH-1:0]  tagWReadTag[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic                             tagWReadValid[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic [FADCACHE_TOTAL_ENTRIES-1:0] tagWValidBits;

    // Region N (narrow SRAM) per-way signals: word = {valid, saTag}
    logic tagNWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic [HYB_NARROW_IDX_W-1:0] tagNIndex[DCACHE_ARRAY_PORT_NUM];
    logic [HYB_NARROW_TAG_BITS-1:0] tagNIn[DCACHE_ARRAY_PORT_NUM];
    logic [HYB_NARROW_TAG_BITS-1:0] tagNOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

    // =========================================================================
    // SA per-set tree-LRU (active in SA mode)
    // =========================================================================
    logic saReplArrayWE[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath saReplArrayWE_Flat[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath saReplArrayIndex[DCACHE_ARRAY_PORT_NUM];
    logic saReplArrayIn[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath saReplArrayInFlat[DCACHE_ARRAY_PORT_NUM];
    logic saReplArrayOut[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath saReplArrayOutFlat[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath saReplResult[DCACHE_ARRAY_PORT_NUM];

    // =========================================================================
    // FA global tree-LRU (active in FA mode)
    // =========================================================================
    FaDCacheEntryPath globalEvictEntry;
    DCacheWayPath faReplResult[DCACHE_ARRAY_PORT_NUM];

    // Combined eviction way output
    DCacheWayPath replArrayResult[DCACHE_ARRAY_PORT_NUM];

    // Reset signals
    DCacheIndexPath rstIndex;

    // =========================================================================
    // Sequential logic — registers
    // =========================================================================
    always_ff @(posedge port.clk) begin
        if (port.rstStart)
            rstIndex <= '0;
        else
            rstIndex <= rstIndex + 1;

        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            if (port.rst) begin
                dataArrayReadWayReg[p] <= '0;
                dataArrayDoesReadEvictedWayReg[p] <= '0;
                tagWasRegionW[p] <= TRUE;
            end
            else begin
                dataArrayReadWayReg[p] <= port.dataArrayReadWay[p];
                dataArrayDoesReadEvictedWayReg[p] <= port.dataArrayDoesReadEvictedWay[p];
                // Tag reads are registered inside the region storage;
                // this selects which region's output serves next cycle.
                tagWasRegionW[p] <= tagIndexIsRegionW[p];
            end
        end
    end

    // FA victim selection: FaVictimSelector — parameterized policy
    // (tree-PLRU with phantom clamp / randomized) with per-MSHR victim
    // reservations. Reserved entries are never proposed, so concurrent
    // misses receive distinct victims.
    logic faTouchValid[DCACHE_ARRAY_PORT_NUM];
    FaDCacheEntryPath faTouchEntry[DCACHE_ARRAY_PORT_NUM];
    logic [$clog2(MSHR_NUM > 1 ? MSHR_NUM : 2)-1:0] faReserveSlot[MSHR_NUM];
    FaDCacheEntryPath faReserveEntry[MSHR_NUM];

    always_comb begin
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            // Touches are gated to region-W rows: FaRowWayToEntry wraps
            // higher rows into the FA entry space, so an ungated tag
            // write at row >= FA_ROW_NUM (flush walk; region-N probes)
            // would touch an aliased live entry's PLRU state
            // (design doc §4.2.3).
            // (32-bit compare: at pure-FA geometry the index type is too
            // narrow to hold FA_ROW_NUM and a cast would wrap to 0)
            /* verilator lint_off UNSIGNED */
            faTouchValid[p] = port.activeFA && port.replArrayWE[p] &&
                (32'(port.replArrayIndexIn[p]) < DCACHE_FA_ROW_NUM);
            /* verilator lint_on UNSIGNED */
            faTouchEntry[p] = FaRowWayToEntry(port.replArrayIndexIn[p],
                                              port.replArrayDataIn[p]);
        end
        for (int m = 0; m < MSHR_NUM; m++)
            faReserveSlot[m] = ($clog2(MSHR_NUM > 1 ? MSHR_NUM : 2))'(m);
    end

    // The valid plane comes straight from the region-W FF module: state
    // that cannot diverge needs no maintenance rules. This replaced the
    // tagValidBitmap shadow register, which had (a) a row-truncation
    // aliasing bug (FA-mode tag writes at rows >= FA_ROW_NUM wrapped
    // into it) and (b) an entry leak: its speculative set-at-reserve was
    // never undone when a fill was abandoned (isAllocatorLoadFlushed),
    // permanently excluding the entry from invalid-first selection. The
    // reserve-time speculative set itself is subsumed by the selector's
    // reservedMask exclusion (design doc §4.3).
    FaVictimSelector #(
        .ENTRY_NUM(FADCACHE_TOTAL_ENTRIES),
        .RESERVATION_NUM(MSHR_NUM),
        .RESERVE_PORT_NUM(MSHR_NUM),
        .TOUCH_PORT_NUM(DCACHE_ARRAY_PORT_NUM),
        .POLICY_RANDOM(DCACHE_FA_POLICY_RANDOM)
    ) victimSelector (
        .clk(port.clk),
        .rst(port.rst),
        .entryValidBitmap(tagWValidBits),
        .touchValid(faTouchValid),
        .touchEntry(faTouchEntry),
        .reserveReq(port.faVictimReserve),
        .reserveSlot(faReserveSlot),
        .reserveEntry(faReserveEntry),
        // reserveGrant is a selector-internal handshake (also exercised by
        // the unit bench); the reservation always grants here, so HybDCache
        // does not gate on it. Left explicitly unconnected.
        .reserveGrant(),
        .releaseReq(port.faVictimRelease),
        .proposedVictim(globalEvictEntry)
    );

    always_comb begin
        for (int m = 0; m < MSHR_NUM; m++)
            port.faVictimReserveEntry[m] = faReserveEntry[m];
    end

    // =========================================================================
    // RAM instances
    // =========================================================================
    generate
        for (genvar way = 0; way < DCACHE_WAY_NUM; way++) begin
            // Data array (per-way, 64-bit with byte WE)
            BlockTrueDualPortRAM_ByteWE #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( DCACHE_LINE_BIT_WIDTH ),
                .BYTE_NUM( DCACHE_LINE_BYTE_NUM )
            ) dataArray (
                .clk( port.clk ),
                .we( dataArrayWE[way] ),
                .byteWE( dataArrayByteWE[way] ),
                .rwa( dataArrayIndex ),
                .wv( dataArrayIn ),
                .rv( dataArrayOut[way] )
            );

            // Dirty array (per-way, 1-bit — shared by both controllers)
            BlockTrueDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( 1 ),
                .MAPS_TO_SRAM_MACRO( 0 )  // 1-bit array: flip-flops in ASIC
            ) dirtyArray (
                .clk( port.clk ),
                .we( dataArrayWE[way] ),
                .rwa( dataArrayIndex ),
                .wv( dataArrayDirtyIn ),
                .rv( dataArrayDirtyOut[way] )
            );

            // Tag region N (per-way, narrow SA-width word {valid, tag}).
            // Depth is HYB_NARROW_DEPTH (>= the SA-only row count,
            // padded to an existing macro shape when the exact depth is
            // not known-legal — 64x14 today). Addressing is relocated by
            // FA_ROW_NUM: set FA_ROW_NUM maps to physical row 0, so an
            // exact-depth SRAM has zero idle rows.
            if (HYB_TAG_HAS_REGION_N) begin : tagRegionN
                BlockTrueDualPortRAM #(
                    .ENTRY_NUM( HYB_NARROW_DEPTH ),
                    .ENTRY_BIT_SIZE( HYB_NARROW_TAG_BITS )
                ) tagArray (
                    .clk( port.clk ),
                    .we( tagNWE[way] ),
                    .rwa( tagNIndex ),
                    .wv( tagNIn ),
                    .rv( tagNOut[way] )
                );
            end
            else begin : tagRegionN_tie
                // Pure-FA geometry (INDEX_NUM == FA_ROW_NUM): no narrow
                // region exists; region W serves every row.
                for (genvar p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                    assign tagNOut[way][p] = '0;
                end
            end
        end

        // Tag region W: FA rows, full-width words, flip-flops.
        // Exposes the valid plane consumed below (replaces the shadow
        // tagValidBitmap register the design formerly carried).
        HybFaTagArray #(
            .ROW_NUM( DCACHE_FA_ROW_NUM ),
            .WAY_NUM( DCACHE_WAY_NUM ),
            .TAG_WIDTH( DCACHE_TAG_BIT_WIDTH ),
            .PORT_NUM( DCACHE_ARRAY_PORT_NUM )
        ) tagRegionW (
            .clk( port.clk ),
            .rst( port.rst ),
            .row( tagWRow ),
            .we( tagWWE ),
            .writeWay( tagWWay ),
            .writeTag( tagWWriteTag ),
            .writeValid( tagWWriteValid ),
            .readTag( tagWReadTag ),
            .readValid( tagWReadValid ),
            .validBits( tagWValidBits )
        );

        // SA per-set LRU arrays (7 × 1-bit, 64 entries each)
        for (genvar i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
            BlockTrueDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( 1 ),
                .MAPS_TO_SRAM_MACRO( 0 )  // 1-bit array: flip-flops in ASIC
            ) saReplArray (
                .clk( port.clk ),
                .we( saReplArrayWE[i] ),
                .rwa( saReplArrayIndex ),
                .wv( saReplArrayIn[i] ),
                .rv( saReplArrayOut[i] )
            );
        end
    endgenerate

    // =========================================================================
    // Combinational logic
    // =========================================================================
    always_comb begin

        // --- SA per-set LRU ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            saReplArrayIndex[p] = port.replArrayIndexIn[p];
            saReplArrayWE_Flat[p] = '0;
            saReplArrayInFlat[p] = '0;
            if (!port.activeFA) begin
                saReplArrayWE_Flat[p] = TreeLRU_CalcWriteEnable(port.replArrayWE[p], port.replArrayDataIn[p]);
                saReplArrayInFlat[p] = TreeLRU_CalcUpdatedState(port.replArrayDataIn[p]);
            end
            for (int i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
                saReplArrayWE[i][p] = saReplArrayWE_Flat[p][i];
                saReplArrayIn[i][p] = saReplArrayInFlat[p][i];
                saReplArrayOutFlat[p][i] = saReplArrayOut[i][p];
            end
            saReplResult[p] = (DCACHE_WAY_NUM == 1) ? 0 : TreeLRU_CalcEvictedWay(saReplArrayOutFlat[p]);
        end

        // --- FA victim way (from FaVictimSelector) ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            faReplResult[p] = FaEntryToWay(globalEvictEntry);
        end

        // --- Select active LRU result ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            replArrayResult[p] = port.activeFA ? faReplResult[p] : saReplResult[p];
            port.replArrayDataOut[p] = replArrayResult[p];
        end

        // --- Data array signals ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayIndex[p] = port.dataArrayIndexIn[p];
            dataArrayIn[p] = port.dataArrayDataIn[p];
            dataArrayDirtyIn[p] = port.dataArrayDirtyIn[p];
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                dataArrayWE[way][p] = (port.dataArrayWriteWay[p] == way) ? port.dataArrayWE[p] : FALSE;
                dataArrayByteWE[way][p] = port.dataArrayByteWE_In[p];
            end
        end

        // --- Way select and output extraction ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayReadWay[p] =
                dataArrayDoesReadEvictedWayReg[p] ? replArrayResult[p] : dataArrayReadWayReg[p];
            port.dataArrayDataOut[p] = dataArrayOut[dataArrayReadWay[p]][p];
            port.dataArrayDirtyOut[p] = dataArrayDirtyOut[dataArrayReadWay[p]][p];
        end

        // --- Tag signals: region routing ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            tagArrayIndex[p]    = port.tagArrayIndexIn[p];
            tagArrayIn[p].tag   = port.tagArrayDataIn[p];
            tagArrayIn[p].valid = port.tagArrayValidIn[p];

            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                tagArrayWE[way][p] =
                    port.tagArrayWE[p] && (way == port.tagArrayWriteWay[p]);
            end
        end

        // Merged read view: select by the read-stage region register,
        // zero-extending region N's narrow tag to the full width.
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                if (tagWasRegionW[p]) begin
                    tagArrayOut[way][p].tag   = tagWReadTag[way][p];
                    tagArrayOut[way][p].valid = tagWReadValid[way][p];
                end
                else begin
                    tagArrayOut[way][p].tag =
                        DCacheTagPath'(tagNOut[way][p][DCACHE_SA_TAG_BIT_WIDTH-1:0]);
                    tagArrayOut[way][p].valid =
                        tagNOut[way][p][HYB_NARROW_TAG_BITS-1];
                end
                port.tagArrayDataOut[way][p]  = tagArrayOut[way][p].tag;
                port.tagArrayValidOut[way][p] = tagArrayOut[way][p].valid;
            end
        end

        // --- Reset ---
        if (port.rst) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                    dataArrayWE[way][p] = FALSE;
                    dataArrayByteWE[way][p] = '0;
                    tagArrayWE[way][p] = FALSE;
                end
                for (int i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
                    saReplArrayWE[i][p] = FALSE;
                end
            end

            // Port 0 is used for reset
            dataArrayIn[0] = {DCACHE_LINE_BYTE_NUM{8'hcd}};
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                dataArrayWE[way][0] = TRUE;
                dataArrayByteWE[way][0] = {DCACHE_LINE_BYTE_NUM{1'b1}};
            end
            dataArrayIndex[0] = rstIndex;
            dataArrayDirtyIn[0] = FALSE;

            tagArrayIndex[0] = rstIndex;
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                tagArrayWE[way][0] = TRUE;
            end
            tagArrayIn[0].tag = 0;
            tagArrayIn[0].valid = FALSE;

            saReplArrayIndex[0] = rstIndex;
            for (int i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
                saReplArrayWE[i][0] = TRUE;
                saReplArrayIn[i][0] = 0;
            end
        end

        // --- Tag region write routing ---
        // Placed after the reset override so the reset sweep (which
        // rewrites tagArrayWE/Index/In above) is routed too: the sweep
        // covers region N; region W is flash-cleared by the FF module,
        // so its writes are gated off during reset.
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            /* verilator lint_off UNSIGNED */
            tagIndexIsRegionW[p] = !HYB_TAG_HAS_REGION_N ||
                (32'(tagArrayIndex[p]) < DCACHE_FA_ROW_NUM);
            /* verilator lint_on UNSIGNED */

            // Region W: single-way write from the logical port write.
            // Clamped for region-N indexes (the FF module is addressed
            // every cycle; at non-power-of-2 FA_ROW_NUM a truncated
            // region-N index could exceed ROW_NUM).
            tagWRow[p]        = tagIndexIsRegionW[p]
                              ? HYB_FA_ROW_W'(tagArrayIndex[p]) : '0;
            tagWWE[p]         = !port.rst && port.tagArrayWE[p] &&
                                tagIndexIsRegionW[p];
            tagWWay[p]        = port.tagArrayWriteWay[p];
            tagWWriteTag[p]   = tagArrayIn[p].tag;
            tagWWriteValid[p] = tagArrayIn[p].valid;

            // Region N: per-way write, narrow word {valid, saTag}.
            // Physical address relocated by FA_ROW_NUM (set FA_ROW_NUM
            // -> row 0). The array is addressed every cycle, so for
            // region-W indexes (output discarded, WE gated) the address
            // is clamped to 0 to stay in range of an exact-depth SRAM.
            tagNIndex[p] = tagIndexIsRegionW[p]
                ? '0
                : HYB_NARROW_IDX_W'(tagArrayIndex[p]
                                    - DCacheIndexPath'(DCACHE_FA_ROW_NUM));
            tagNIn[p] = {tagArrayIn[p].valid,
                         tagArrayIn[p].tag[DCACHE_SA_TAG_BIT_WIDTH-1:0]};
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                tagNWE[way][p] = tagArrayWE[way][p] && !tagIndexIsRegionW[p];
            end
        end
    end

    // =====================================================================
    // Simulation shadow of the cache state ({valid, tag, format} per
    // row x way), mirroring the logical tag writes. Feeds two consumers:
    //  - the cache-state trace (RSD_HYB_DCACHE_TRACE): state-delta prints
    //    and full-grid dumps at mode switches / periodically / end;
    //  - the duplicate-copy invariant checker (on by default under
    //    !RSD_SYNTHESIS; disable with +define+RSD_HYB_DCACHE_NO_INVARIANT).
    // The shadow is compiled whenever either consumer is active.
    // =====================================================================
`ifndef RSD_SYNTHESIS
  `ifndef RSD_HYB_DCACHE_NO_INVARIANT
    `define RSD_HYB_DCACHE_INVARIANT
  `endif
`endif
`ifdef RSD_HYB_DCACHE_TRACE
  `define RSD_HYB_DCACHE_SHADOW
`endif
`ifdef RSD_HYB_DCACHE_INVARIANT
  `define RSD_HYB_DCACHE_SHADOW
`endif

`ifdef RSD_HYB_DCACHE_SHADOW
    logic         trValid[DCACHE_INDEX_NUM][DCACHE_WAY_NUM];
    DCacheTagPath trTag[DCACHE_INDEX_NUM][DCACHE_WAY_NUM];
    logic         trIsFA[DCACHE_INDEX_NUM][DCACHE_WAY_NUM];
    longint       trCycle;
    logic         trPrevActiveFA;
    logic         trDirty;   // a valid tag write occurred last cycle

    function automatic PhyAddrPath TraceEntryAddr(
        input int r, input int w);
        return trIsFA[r][w]
            ? HybFA_BuildFullAddr(DCacheIndexPath'(r), trTag[r][w])
            : HybSA_BuildFullAddr(DCacheIndexPath'(r), trTag[r][w]);
    endfunction

`ifdef RSD_HYB_DCACHE_TRACE
    // Full-grid dump: every row x way, one line per row, so empty slots
    // (e.g. all of region W right after a mode switch) are visible as
    // structure rather than simply absent. Cell format: <addr><S|F> for
    // a valid SA/FA line, --------- for an invalid slot.
    task automatic TraceDumpState(input string reason);
        string ln;
        int n;
        n = 0;
        $display("[DC-DUMP %6d] ==== cache state: %s ====", trCycle, reason);
        ln = $sformatf("[DC-DUMP %6d]          ", trCycle);
        for (int w = 0; w < DCACHE_WAY_NUM; w++)
            ln = {ln, $sformatf("  way %0d   ", w)};
        $display("%s", ln);
        for (int r = 0; r < DCACHE_INDEX_NUM; r++) begin
            ln = $sformatf("[DC-DUMP %6d] row %2d %s:", trCycle, r,
                           (r < DCACHE_FA_ROW_NUM) ? "W" : "N");
            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                if (trValid[r][w]) begin
                    ln = {ln, $sformatf(" %08x%s", TraceEntryAddr(r, w),
                                        trIsFA[r][w] ? "F" : "S")};
                    n++;
                end
                else begin
                    ln = {ln, " ---------"};
                end
            end
            $display("%s", ln);
        end
        $display("[DC-DUMP %6d] ==== %0d valid lines (S = SA line, F = FA line) ====",
                 trCycle, n);
    endtask

    // Periodic dumps: +DC_DUMP_INTERVAL=<cycles> at RUNTIME (no rebuild).
    longint trDumpInterval;
    initial begin
        if (!$value$plusargs("DC_DUMP_INTERVAL=%d", trDumpInterval))
            trDumpInterval = 0;
    end
    final begin
        TraceDumpState("end of simulation");
    end
`endif

    initial begin
        for (int r = 0; r < DCACHE_INDEX_NUM; r++)
            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                trValid[r][w] = 1'b0;
                trTag[r][w] = '0;
                trIsFA[r][w] = 1'b0;
            end
        trDirty = 1'b0;
    end

    // Shadow update (+ trace state-delta prints and dumps when tracing).
    always_ff @(posedge port.clk) begin
        automatic logic anyValidWrite;
        if (port.rst) begin
            trCycle <= 0;
            trPrevActiveFA <= port.activeFA;
            trDirty <= 1'b0;
        end
        else begin
            trCycle <= trCycle + 1;
            trPrevActiveFA <= port.activeFA;
            anyValidWrite = 1'b0;

            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                    if (tagArrayWE[w][p]) begin
                        automatic int r = int'(tagArrayIndex[p]);
                        automatic logic isFA =
                            port.activeFA && tagIndexIsRegionW[p];
`ifdef RSD_HYB_DCACHE_TRACE
                        if (tagArrayIn[p].valid)
                            $display("[DC-TAG  %6d] FILL       row %2d way %0d  addr=%08x  (%s)",
                                trCycle, r, w,
                                isFA ? HybFA_BuildFullAddr(tagArrayIndex[p], tagArrayIn[p].tag)
                                     : HybSA_BuildFullAddr(tagArrayIndex[p], tagArrayIn[p].tag),
                                isFA ? "FA line" : "SA line");
                        else if (trValid[r][w])
                            $display("[DC-TAG  %6d] INVALIDATE row %2d way %0d  addr=%08x  (was %s)",
                                trCycle, r, w, TraceEntryAddr(r, w),
                                trIsFA[r][w] ? "FA line" : "SA line");
`endif
                        trValid[r][w] <= tagArrayIn[p].valid;
                        trTag[r][w] <= tagArrayIn[p].tag;
                        trIsFA[r][w] <= isFA;
                        if (tagArrayIn[p].valid) anyValidWrite = 1'b1;
                    end
                end
            end
            trDirty <= anyValidWrite;

`ifdef RSD_HYB_DCACHE_TRACE
            // Full dump right after every mode swap: what survived.
            if (port.activeFA != trPrevActiveFA)
                TraceDumpState(port.activeFA ? "switched SA -> FA"
                                             : "switched FA -> SA");
            // Periodic dump (runtime plusarg; 0 = disabled).
            if (trDumpInterval > 0 &&
                (trCycle % trDumpInterval) == trDumpInterval - 1)
                TraceDumpState("periodic");
`endif
        end
    end
`endif  // RSD_HYB_DCACHE_SHADOW

`ifdef RSD_HYB_DCACHE_INVARIANT
    // Duplicate-copy invariant (on by default under !RSD_SYNTHESIS;
    // disable with +define+RSD_HYB_DCACHE_NO_INVARIANT): no physical line
    // address may be valid in two cache locations at once. The dangerous
    // instance is a preserved region-N (SA) copy coexisting with a live
    // region-W (FA) copy of the SAME line — precisely what the FA fill
    // probe prevents; a probe regression forms exactly this duplicate.
    // Also catches any same-set double-insert. Scanned only after a valid
    // tag write (duplicates can only form on a write), O(entries) via an
    // address -> location map.
    always_ff @(posedge port.clk) begin
        automatic int loc[longint];   // addr -> packed (row<<16 | way)
        automatic longint a;
        if (!port.rst && trDirty) begin
            loc.delete();
            for (int r = 0; r < DCACHE_INDEX_NUM; r++) begin
                for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                    if (trValid[r][w]) begin
                        a = longint'(TraceEntryAddr(r, w));
                        if (loc.exists(a))
                            $error("HybDCache duplicate-copy invariant VIOLATED @%0d: line addr %08x valid at (row %0d way %0d) and (row %0d way %0d)",
                                trCycle, a[31:0],
                                (loc[a] >> 16), (loc[a] & 32'hffff), r, w);
                        else
                            loc[a] = (r << 16) | w;
                    end
                end
            end
        end
    end
`endif

`ifndef RSD_SYNTHESIS
    // Two-region invariants (design doc §4.1):
    //  - a region-N write must carry a zero-extended SA tag (upper bits
    //    zero) — SA tags are zero-extended by construction, and once
    //    lines can survive mode switches the upper bits are no longer
    //    don't-care;
    //  - in FA mode, no tag write may set valid at a region-N row
    //    (the region-N probe writes only valid=FALSE there).
    generate
        if (HYB_TAG_HAS_REGION_N) begin : gen_region_asserts
            always_ff @(posedge port.clk) begin
                if (!port.rst) begin
                    for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                        if (port.tagArrayWE[p] && !tagIndexIsRegionW[p]) begin
                            if (tagArrayIn[p].tag[DCACHE_TAG_BIT_WIDTH-1:DCACHE_SA_TAG_BIT_WIDTH]
                                != '0
                            ) begin
                                $error("HybDCacheArray: region-N tag write with nonzero upper bits (port %0d row %0d tag %0h)",
                                    p, tagArrayIndex[p], tagArrayIn[p].tag);
                            end
                            if (port.activeFA && tagArrayIn[p].valid) begin
                                $error("HybDCacheArray: FA-mode valid tag write to region N (port %0d row %0d)",
                                    p, tagArrayIndex[p]);
                            end
                        end
                    end
                end
            end
        end
    endgenerate
`endif

endmodule : HybDCacheArray


// =========================================================================
// Shared sub-modules for HybDCache (copies of DCache originals,
// adapted to use HybDCacheIF modports)
// =========================================================================

module HybCacheController(HybDCacheIF.HybDCacheController port);
    DCachePhase regPhase, nextPhase;
    logic dcFlushReqAck, dcFlushComplete, mshrBusy, storeBusy;

    always_ff @(posedge port.clk) begin
        if (port.rst) regPhase <= DCACHE_PHASE_NORMAL;
        else          regPhase <= nextPhase;
    end

    always_comb begin
        nextPhase = regPhase;
        dcFlushReqAck = FALSE;
        dcFlushComplete = FALSE;
        mshrBusy = FALSE;
        storeBusy = FALSE;

        case (regPhase)
        default: nextPhase = DCACHE_PHASE_NORMAL;
        DCACHE_PHASE_NORMAL: begin
            for (int i = 0; i < MSHR_NUM; i++)
                if (port.mshrPhase[i] != MSHR_PHASE_INVALID) mshrBusy = TRUE;
            // Committed stores must execute in the mode they were issued
            // under: a store draining from the store queue AFTER a mode
            // switch would run with the other controller's semantics
            // (found by the RSD_HYB_DCACHE_TRACE facility — an FA-issued
            // store executed as an SA store after the swap). The store
            // queue's pending stores re-request every cycle, so gating
            // the ack on write-port activity holds the flush until they
            // drain — in their own mode, probing region N as usual.
            // Loads deliberately do NOT gate the ack (they are
            // mode-agnostic and replayable; gating on them would let a
            // load-heavy stream starve the switch).
            for (int i = DCACHE_LSU_READ_PORT_NUM; i < DCACHE_LSU_PORT_NUM; i++)
                if (port.lsuCacheReq[i] || port.lsuCacheGrt[i] ||
                    port.lsuCacheGrtReg[i]) storeBusy = TRUE;
            dcFlushReqAck = !mshrBusy && !storeBusy;
            if (port.dcFlushReq && dcFlushReqAck)
                nextPhase = DCACHE_PHASE_FLUSH_PROCESSING;
        end
        DCACHE_PHASE_FLUSH_PROCESSING:
            if (port.mshrFlushComplete) nextPhase = DCACHE_PHASE_FLUSH_COMPLETE;
        DCACHE_PHASE_FLUSH_COMPLETE: begin
            dcFlushComplete = TRUE;
            if (port.flushComplete) nextPhase = DCACHE_PHASE_NORMAL;
        end
        endcase

        port.dcFlushReqAck = dcFlushReqAck;
        port.dcFlushComplete = dcFlushComplete;
        port.dcFlushing = (regPhase == DCACHE_PHASE_FLUSH_PROCESSING);
    end
endmodule : HybCacheController

module HybMemoryReqPortArbiter(HybDCacheIF.HybDCacheMemoryReqPortArbiter port);
    logic req[MSHR_NUM];
    logic grant[MSHR_NUM];
    MSHR_IndexPath memInSel;
    logic memValid;

    always_comb begin
        for (int r = 0; r < MSHR_NUM; r++) begin
            grant[r] = FALSE;
            req[r] = port.mshrMemReq[r];
        end
        memInSel = '0;
        memValid = FALSE;
        for (int r = 0; r < MSHR_NUM; r++) begin
            if (req[r]) begin
                grant[r] = TRUE;
                memInSel = r;
                memValid = TRUE;
                break;
            end
        end
        port.memInSel = memInSel;
        port.memValid = memValid;
        for (int r = 0; r < MSHR_NUM; r++)
            port.mshrMemGrt[r] = grant[r];
    end
endmodule : HybMemoryReqPortArbiter

module HybMemoryReqPortMultiplexer(HybDCacheIF.HybDCacheMemoryReqPortMultiplexer port);
    MSHR_IndexPath portIn;
    always_comb begin
        portIn = port.memInSel;
        port.memAddr = port.mshrMemMuxIn[portIn].addr;
        port.memData = port.mshrMemMuxIn[portIn].data;
        port.memWE = port.mshrMemMuxIn[portIn].we;
        for (int i = 0; i < MSHR_NUM; i++) begin
            port.mshrMemMuxOut[i].ack = port.memReqAck;
            port.mshrMemMuxOut[i].serial = port.memSerial;
            port.mshrMemMuxOut[i].wserial = port.memWSerial;
        end
    end
endmodule : HybMemoryReqPortMultiplexer


// =========================================================================
// Combined SA/FA controller sub-modules
// Each module contains both SA and FA logic, selected by port.activeFA.
// Derived from DCache.sv (SA); the FA path was formerly the separate
// FaDCache.sv, now merged into this file.
// =========================================================================

module HybDCacheArbiter(HybDCacheIF.HybDCacheArbiter port);

    logic req[DCACHE_MUX_PORT_NUM];
    logic grant[DCACHE_MUX_PORT_NUM];
    logic anyMshrCacheReq;

    DCacheMuxPortIndexPath cacheArrayInSel[DCACHE_ARRAY_PORT_NUM];
    DCacheArrayPortIndex   cacheArrayOutSel[DCACHE_MUX_PORT_NUM];
    logic                  cacheArrayInGrant[DCACHE_ARRAY_PORT_NUM];

    // Same-index interlock classification (see the grant loop)
    DCacheIndexPath reqIndex[DCACHE_MUX_PORT_NUM];
    logic conflict;

    // Store deferral: a colliding store is denied for at most ONE cycle.
    // On the next cycle it is granted even if the collision persists and
    // the colliding load yields instead (forced replay at the mux). This
    // alternation guarantees forward progress for both sides: pure store
    // denial starves committed stores under a same-index load stream
    // (breaking recovery/ordering-sensitive sequences), and pure
    // load-yielding livelocks loads under a store stream.
    logic storeDeferred;
    logic storeDenied;
    always_ff @(posedge port.clk) begin
        if (port.rst)
            storeDeferred <= FALSE;
        else
            storeDeferred <= storeDenied;
    end

    always_comb begin
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            cacheArrayOutSel[r] = '0;
            grant[r] = FALSE;
        end
        storeDenied = FALSE;

        // Classify requesters for the same-index interlock.
        // Loads only read; the store port writes on a tag hit; an MSHR
        // access writes iff it asserts tagWE/dataWE (victim and flush
        // reads stay read-only).
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            if (r < DCACHE_LSU_PORT_NUM) begin
                reqIndex[r] = port.lsuMuxIn[r].indexIn;
            end
            else begin
                reqIndex[r] = port.mshrCacheMuxIn[r - DCACHE_LSU_PORT_NUM].indexIn;
            end
        end

        anyMshrCacheReq = FALSE;
        for (int m = 0; m < MSHR_NUM; m++)
            if (port.mshrCacheReq[m])
                anyMshrCacheReq = TRUE;

        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            if (port.dcFlushing || port.switchTailActive) begin
                req[r] = FALSE;
            end
            else if (port.activeFA &&
                     r >= DCACHE_LSU_READ_PORT_NUM &&
                     (port.pendingSearchActive[r] || anyMshrCacheReq)) begin
                // FA mode: hold the store while the search-table scan is
                // starving for a port (pendingSearchActive, rare) or while
                // an MSHR needs a port (prevents MSHR starvation).
                req[r] = FALSE;
            end
            else begin
                req[r] = port.lsuCacheReq[r];
            end
        end
        for (int r = 0; r < MSHR_NUM; r++) begin
            req[r + DCACHE_LSU_PORT_NUM] = port.mshrCacheReq[r];
        end

        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            cacheArrayInGrant[p] = FALSE;
            cacheArrayInSel[p] = '0;
            // (search-controller port locking retired: the search table
            // harvests ADDR-stage-idle ports inside the mux instead)
            for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
                if (req[r]) begin
                    // Same-index interlock: an SRAM macro returns undefined
                    // read data when the other port writes the same address
                    // in the same cycle. The FPGA BRAM returned old data,
                    // which the design used to rely on (e.g. a load hit
                    // reading a line while the store port writes other
                    // bytes of it).
                    conflict = FALSE;
                    // Only the STORE is ever denied here (it retries via
                    // StoreCommitter; the write is acked only on grant, so
                    // ordering is preserved). Loads are never denied (the
                    // pipeline assumes load grants) and MSHRs are never
                    // denied (their denial breaks replay/ordering-sensitive
                    // sequences). Load collisions with same-index MSHR
                    // writes are handled at the mux instead: the load is
                    // forced to replay via mshrConflict and the write
                    // proceeds.
                    if (r >= DCACHE_LSU_READ_PORT_NUM &&
                        r < DCACHE_LSU_PORT_NUM && !storeDeferred) begin
                        for (int g = 0; g < DCACHE_MUX_PORT_NUM; g++) begin
                            if (grant[g] && reqIndex[g] == reqIndex[r]) begin
                                conflict = TRUE;
                                storeDenied = TRUE;
`ifdef RSD_SRAM_CONTENTION_DEBUG
                                $display("[ARB-STORE-DENY @%0t] idx=%0h vsGranted=%0d", $time, reqIndex[r], g);
`endif
                            end
                        end
                    end
                    if (conflict)
                        continue;
                    req[r] = FALSE;
                    grant[r] = TRUE;
                    cacheArrayInSel[p] = r;
                    cacheArrayOutSel[r] = p;
                    cacheArrayInGrant[p] = TRUE;
                    break;
                end
            end
        end

        port.cacheArrayInSel = cacheArrayInSel;
        port.cacheArrayInGrant = cacheArrayInGrant;
        port.cacheArrayOutSel = cacheArrayOutSel;

        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++)
            port.lsuCacheGrt[r] = grant[r];
        for (int r = 0; r < MSHR_NUM; r++)
            port.mshrCacheGrt[r] = grant[r + DCACHE_LSU_PORT_NUM];
    end

`ifndef RSD_SYNTHESIS
    // Arbiter statistics (simulation only)
    DataPath statStoreDeferrals;      // same-index interlock store denials
    DataPath statStoreFABlockCycles;  // FA gating: store request suppressed
    logic anyMshrReqStat;

    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            statStoreDeferrals <= '0;
            statStoreFABlockCycles <= '0;
        end
        else begin
            if (storeDenied)
                statStoreDeferrals <= statStoreDeferrals + 1;
            anyMshrReqStat = 1'b0;
            for (int m = 0; m < MSHR_NUM; m++)
                if (port.mshrCacheReq[m])
                    anyMshrReqStat = 1'b1;
            for (int r = DCACHE_LSU_READ_PORT_NUM; r < DCACHE_LSU_PORT_NUM; r++) begin
                if (port.activeFA && port.lsuCacheReq[r] &&
                    (port.pendingSearchActive[r] || anyMshrReqStat))
                    statStoreFABlockCycles <= statStoreFABlockCycles + 1;
            end
        end
    end

    final begin
        $display("Arbiter: store deferrals (same-index interlock): %0d", statStoreDeferrals);
        $display("Arbiter: store FA-gating block cycles: %0d", statStoreFABlockCycles);
    end
`endif

endmodule : HybDCacheArbiter


module HybDCacheMux(HybDCacheIF.HybDCacheMux port);

    DCacheMuxPortIndexPath portIn;
    DCacheMuxPortIndexPath portInRegTagStg[DCACHE_ARRAY_PORT_NUM];
    logic                  portInRegGrantTagStg[DCACHE_ARRAY_PORT_NUM];

    DCacheArrayPortIndex portOutRegTagStg[DCACHE_MUX_PORT_NUM];
    DCacheArrayPortIndex portOutRegDataStg[DCACHE_MUX_PORT_NUM];

    DCachePortMultiplexerIn muxIn[DCACHE_MUX_PORT_NUM];
    DCachePortMultiplexerIn muxInReg[DCACHE_ARRAY_PORT_NUM];

    DCachePortMultiplexerTagOut muxTagOut[DCACHE_MUX_PORT_NUM];
    DCachePortMultiplexerDataOut muxDataOut[DCACHE_MUX_PORT_NUM];

    logic tagHit[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic mshrConflict[DCACHE_ARRAY_PORT_NUM];

    logic mshrAddrHit[DCACHE_ARRAY_PORT_NUM];
    MSHR_IndexPath mshrAddrHitMSHRID[DCACHE_ARRAY_PORT_NUM];
    logic mshrReadHit[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath mshrReadData[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath portMSHRData[MSHR_NUM];

    logic           repIsHit[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   repHitWay[DCACHE_ARRAY_PORT_NUM];

    DCacheTagPath   tagArrayDataOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic           tagArrayValidOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDirtyOutTmp[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayDataOutTmp[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   replArrayDataOutTmp[DCACHE_ARRAY_PORT_NUM];

    logic isReplSameIndex[DCACHE_ARRAY_PORT_NUM];
    logic tagMatch[DCACHE_ARRAY_PORT_NUM];
    logic indexMatch[DCACHE_ARRAY_PORT_NUM];

    // --- FA search: address-keyed constant-time search table ---
    // (FaSearchTable.sv; design: notes/FaSearchTable_Design.md)
    localparam FA_SEARCH_ENTRY_NUM = 4;
    localparam FA_ROW_W =
        (DCACHE_FA_ROW_NUM <= 1) ? 1 : $clog2(DCACHE_FA_ROW_NUM);

    logic         stAllocReq  [DCACHE_LSU_PORT_NUM];
    DCacheTagPath stAllocTag  [DCACHE_LSU_PORT_NUM];
    logic         stAllocGrant[DCACHE_LSU_PORT_NUM];

    localparam FA_SCAN_PORT_NUM = 2;
    logic                stScanReq  [FA_SCAN_PORT_NUM];
    logic [FA_ROW_W-1:0] stScanRow  [FA_SCAN_PORT_NUM];
    logic                stScanGrant[FA_SCAN_PORT_NUM];
    DCacheTagPath        stScanTag     [FA_SCAN_PORT_NUM][DCACHE_WAY_NUM];
    logic                stScanTagValid[FA_SCAN_PORT_NUM][DCACHE_WAY_NUM];
    logic                stScanCollided[FA_SCAN_PORT_NUM];

    // Query ports: one per LSU port (granted TAG-stage requests) plus one
    // for the LIVE store request tag (ADDR stage) driving the arbiter hold.
    localparam FA_QUERY_PORT_NUM = DCACHE_LSU_PORT_NUM + 1;
    localparam FA_LIVE_STORE_QUERY = DCACHE_LSU_PORT_NUM;
    DCacheTagPath stQueryTag    [FA_QUERY_PORT_NUM];
    logic         stQueryConsume[FA_QUERY_PORT_NUM];
    logic         stQueryPresent[FA_QUERY_PORT_NUM];
    logic         stQueryDone   [FA_QUERY_PORT_NUM];
    logic         stQueryHit    [FA_QUERY_PORT_NUM];
    logic [FA_ROW_W-1:0] stQueryHitRow[FA_QUERY_PORT_NUM];
    DCacheWayPath stQueryHitWay [FA_QUERY_PORT_NUM];

    logic         stSnoopWE   [DCACHE_ARRAY_PORT_NUM];
    logic [FA_ROW_W-1:0] stSnoopRow[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath stSnoopWay  [DCACHE_ARRAY_PORT_NUM];
    DCacheTagPath stSnoopTag  [DCACHE_ARRAY_PORT_NUM];
    logic         stSnoopValid[DCACHE_ARRAY_PORT_NUM];

    // Scan harvesting: the table reads the tag array on ADDR-stage-idle
    // array ports (lowest priority; no arbiter/shared-type changes).
    logic                 scanIssue       [FA_SCAN_PORT_NUM];
    DCacheArrayPortIndex  scanIssuePort   [FA_SCAN_PORT_NUM];
    logic                 scanIssueCollide[FA_SCAN_PORT_NUM];
    logic                 scanIssuedReg   [FA_SCAN_PORT_NUM];
    DCacheArrayPortIndex  scanPortReg     [FA_SCAN_PORT_NUM];
    logic                 scanCollideReg  [FA_SCAN_PORT_NUM];
    logic                 scanAnyReq;
    logic                 scanAnyIssue;
    // Starvation guard: if the scan cannot get an idle port for too long,
    // hold the store for one cycle (stores retry safely).
    logic [3:0] scanStarveCnt;

    // FA serve decision, shared by muxTagOut and the data/LRU overrides
    logic faServeHit   [DCACHE_LSU_PORT_NUM];
    logic storeServeVictimLocked[DCACHE_LSU_PORT_NUM];
    logic faGenuineMiss[DCACHE_LSU_PORT_NUM];

    logic currentReqValid[DCACHE_LSU_PORT_NUM];

    always_ff @(posedge port.clk) begin
        for (int i = 0; i < DCACHE_ARRAY_PORT_NUM; i++) begin
            if (port.rst) begin
                portInRegTagStg[i] <= '0;
                muxInReg[i] <= '0;
                portInRegGrantTagStg[i] <= FALSE;
            end
            else begin
                portInRegTagStg[i] <= port.cacheArrayInSel[i];
                muxInReg[i] <= muxIn[ port.cacheArrayInSel[i] ];
                portInRegGrantTagStg[i] <= port.cacheArrayInGrant[i];
            end
        end

        for (int i = 0; i < DCACHE_MUX_PORT_NUM; i++) begin
            if (port.rst) begin
                portOutRegTagStg[i] <= '0;
                portOutRegDataStg[i] <= '0;
            end
            else begin
                portOutRegTagStg[i] <= port.cacheArrayOutSel[i];
                portOutRegDataStg[i] <= portOutRegTagStg[i];
            end
        end

        // FA scan bookkeeping: remember which array port carried the scan
        // issued last cycle (its data returns this cycle), and whether the
        // read collided with a same-row tag write.
        if (port.rst) begin
            for (int sp = 0; sp < FA_SCAN_PORT_NUM; sp++) begin
                scanIssuedReg[sp]  <= FALSE;
                scanPortReg[sp]    <= '0;
                scanCollideReg[sp] <= FALSE;
            end
            scanStarveCnt <= '0;
        end
        else begin
            for (int sp = 0; sp < FA_SCAN_PORT_NUM; sp++) begin
                scanIssuedReg[sp]  <= scanIssue[sp];
                scanPortReg[sp]    <= scanIssuePort[sp];
                scanCollideReg[sp] <= scanIssueCollide[sp];
            end
            if (port.activeFA && scanAnyReq && !scanAnyIssue) begin
                if (!(&scanStarveCnt))
                    scanStarveCnt <= scanStarveCnt + 1'b1;
            end
            else begin
                scanStarveCnt <= '0;
            end
        end

    end


    // ======================================================================
    // Per-cycle array driver + hit/serve datapath for all DCACHE_ARRAY_PORT
    // ports. One combinational block because the stages share intermediate
    // state and rely on last-write-wins ordering (e.g. the ADDR-stage tag
    // inputs are conditionally re-steered by the FA scan below). Sections,
    // in order:
    //   1. Merge inputs            - collect LSU + MSHR mux requests
    //   2. ADDR stage              - tag-array write/read inputs
    //   3. FA scan issue           - harvest idle ports for search reads
    //   4. FA snoop                - feed tag writes to the search table
    //   5. TAG stage: hit/miss     - tag compare + MSHR-conflict detection
    //   6. FA query / serve        - search-table serve decision
    //   7. TAG stage: data inputs  - data-array WE/override scaffold
    //   8. DATA stage              - data-array outputs
    // ======================================================================
    always_comb begin

        // ===== 1. Merge inputs =====
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++)
            muxIn[r] = port.lsuMuxIn[r];
        for (int r = 0; r < MSHR_NUM; r++)
            muxIn[r + DCACHE_LSU_PORT_NUM] = port.mshrCacheMuxIn[r];

        for (int r = 0; r < MSHR_NUM; r++)
            portMSHRData[r] = port.mshrData[r];

        // ===== 2. ADDR stage: tag-array inputs =====
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            portIn = port.cacheArrayInSel[p];
            port.tagArrayWE[p]       = muxIn[ portIn ].tagWE;
            port.tagArrayWriteWay[p] = muxIn[ portIn ].evictWay;
            port.tagArrayIndexIn[p]  = muxIn[ portIn ].indexIn;
            port.tagArrayDataIn[p]   = muxIn[ portIn ].tagDataIn;
            port.tagArrayValidIn[p]  = muxIn[ portIn ].tagValidIn;
        end

        // ===== 3. FA scan issue: harvest ADDR-stage-idle array ports =====
        // The scans are the lowest-priority tag-array users: they only read
        // on ports the arbiter left ungranted this cycle. Up to
        // FA_SCAN_PORT_NUM scans (for different table entries) issue per
        // cycle — overlap BETWEEN constant-time searches is the
        // side-channel-compatible throughput lever (constant-time: per-
        // search work never varies).
        scanAnyReq = FALSE;
        scanAnyIssue = FALSE;
        for (int sp = 0; sp < FA_SCAN_PORT_NUM; sp++) begin
            scanIssue[sp] = FALSE;
            scanIssuePort[sp] = '0;
            scanIssueCollide[sp] = FALSE;
        end
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            automatic int sp = 0;
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (sp < FA_SCAN_PORT_NUM && stScanReq[sp] &&
                    !port.cacheArrayInGrant[p]) begin
                    scanIssue[sp] = TRUE;
                    scanIssuePort[sp] = DCacheArrayPortIndex'(p);
                    port.tagArrayIndexIn[p] = DCacheIndexPath'(stScanRow[sp]);
                    port.tagArrayWE[p] = FALSE;
                    scanAnyIssue = TRUE;
                    sp++;
                end
            end
            for (int k = 0; k < FA_SCAN_PORT_NUM; k++)
                if (stScanReq[k])
                    scanAnyReq = TRUE;
            // Same-row tag write on another (granted) port in the issue
            // cycle makes the read undefined on an SRAM macro: deliver
            // the collide flag with the data so the table restarts.
            for (int k = 0; k < FA_SCAN_PORT_NUM; k++) begin
                if (scanIssue[k]) begin
                    for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                        if (q != int'(scanIssuePort[k]) &&
                            port.cacheArrayInGrant[q] && port.tagArrayWE[q] &&
                            port.tagArrayIndexIn[q] == DCacheIndexPath'(stScanRow[k]))
                            scanIssueCollide[k] = TRUE;
                    end
                end
            end
        end
        for (int sp = 0; sp < FA_SCAN_PORT_NUM; sp++)
            stScanGrant[sp] = scanIssue[sp];

        // ===== 4. FA snoop: tag writes at their true ADDR stage =====
        // (the retired FSM snooped one cycle late, at the TAG stage)
        // Gated to region-W rows: stSnoopRow truncates the index to
        // FA_ROW_W bits, so an ungated write at row >= FA_ROW_NUM (flush
        // walk; region-N probes) would alias onto an FA row and spuriously
        // restart in-flight searches (design doc §4.2.2).
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            /* verilator lint_off UNSIGNED */
            stSnoopWE[p]    = port.activeFA && DCACHE_FA_ROW_NUM > 1 &&
                              port.cacheArrayInGrant[p] &&
                              muxIn[port.cacheArrayInSel[p]].tagWE &&
                              (32'(muxIn[port.cacheArrayInSel[p]].indexIn) <
                               DCACHE_FA_ROW_NUM);
            /* verilator lint_on UNSIGNED */
            stSnoopRow[p]   = FA_ROW_W'(muxIn[port.cacheArrayInSel[p]].indexIn);
            stSnoopWay[p]   = muxIn[port.cacheArrayInSel[p]].evictWay;
            stSnoopTag[p]   = muxIn[port.cacheArrayInSel[p]].tagDataIn;
            stSnoopValid[p] = muxIn[port.cacheArrayInSel[p]].tagValidIn;
        end

        // ===== 5. TAG stage: hit/miss detection =====
        tagArrayDataOutTmp = port.tagArrayDataOut;
        tagArrayValidOutTmp = port.tagArrayValidOut;

        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            mshrConflict[p] = FALSE;
            mshrReadHit[p] = FALSE;
            mshrAddrHit[p] = FALSE;
            mshrAddrHitMSHRID[p] = '0;
            mshrReadData[p] = '0;
            for (int m = 0; m < MSHR_NUM; m++) begin
                if (port.mshrValid[m]) begin
                    if (port.activeFA)
                        indexMatch[p] = (muxInReg[p].indexIn == HybFA_ToIndexPartFromFullAddr(port.mshrAddr[m]));
                    else
                        indexMatch[p] = (muxInReg[p].indexIn == HybSA_ToIndexPartFromFullAddr(port.mshrAddr[m]));

                    if (indexMatch[p]) begin
                        mshrConflict[p] = TRUE;
                        if (port.activeFA)
                            tagMatch[p] = (muxInReg[p].tagDataIn == HybFA_ToTagPartFromFullAddr(port.mshrAddr[m]));
                        else
                            tagMatch[p] = (muxInReg[p].tagDataIn == HybSA_ToTagPartFromFullAddr(port.mshrAddr[m]));

                        if (tagMatch[p]) begin
                            if (port.mshrPhase[m] >= MSHR_PHASE_MISS_WRITE_CACHE_REQUEST)
                                mshrReadHit[p] = TRUE;
                            mshrAddrHit[p] = TRUE;
                            mshrAddrHitMSHRID[p] = m;
                            mshrReadData[p] = portMSHRData[m];
                        end
                    end
                end
            end

            repHitWay[p] = '0;
            repIsHit[p] = FALSE;
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                tagHit[way][p] =
                    (tagArrayDataOutTmp[way][p] == muxInReg[p].tagDataIn) &&
                    tagArrayValidOutTmp[way][p] &&
                    !mshrConflict[p];
                if (tagHit[way][p]) begin
                    repHitWay[p] = way;
                    repIsHit[p] = TRUE;
                end
            end
        end

        // ===== 6. FA query / serve: request detection + search-table wiring =====
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            currentReqValid[r] = FALSE;
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegTagStg[p] == r && portInRegGrantTagStg[p])
                    currentReqValid[r] = TRUE;
            end

            // Query by the granted request's tag (TAG stage). Allocation is
            // idempotent: a present tag attaches, an absent one allocates;
            // the requester replays/retries either way until DONE.
            stQueryTag[r] = muxInReg[portOutRegTagStg[r]].tagDataIn;
            stAllocReq[r] = port.activeFA && DCACHE_FA_ROW_NUM > 1 &&
                            currentReqValid[r];
            stAllocTag[r] = stQueryTag[r];

            // Victim-location lock: an in-flight eviction snapshotted its
            // victim's data for writeback and will overwrite the slot at
            // fill time. A STORE serving as a hit on that exact location
            // is silently lost — its data-stage write lands after the
            // snapshot and is then overwritten by the fill. Suppress
            // store serves whose hit location matches a locked victim
            // (the store replays and resolves correctly once the fill
            // lands). Loads may still serve. SA mode is already shielded:
            // a victim shares its set with the miss address, so the
            // index-based mshrConflict blocks the store. (Found by the
            // config matrix at FA_ROW_NUM=4 under capacity-eviction
            // pressure.)
            storeServeVictimLocked[r] = FALSE;
            if (r >= DCACHE_LSU_READ_PORT_NUM) begin
                for (int m = 0; m < MSHR_NUM; m++) begin
                    if (port.mshrVictimLocked[m] &&
                        port.mshrVictimRow[m] == DCacheIndexPath'(stQueryHitRow[r]) &&
                        port.mshrVictimWay[m] == stQueryHitWay[r])
                        storeServeVictimLocked[r] = TRUE;
                end
            end

            // Serve decision (also drives the data-array and LRU overrides)
            faServeHit[r] =
                port.activeFA && DCACHE_FA_ROW_NUM > 1 &&
                stQueryPresent[r] && stQueryDone[r] && stQueryHit[r] &&
                !storeServeVictimLocked[r] &&
                (r >= DCACHE_LSU_READ_PORT_NUM ||
                 !mshrAddrHit[portOutRegTagStg[r]] ||
                 mshrReadHit[portOutRegTagStg[r]]);
            // Victim reservation: !mshrConflict dropped — reservations make
            // concurrent misses safe (distinct victims per MSHR). Same-
            // address dedup is still enforced via mshrAddrHit.
            faGenuineMiss[r] =
                port.activeFA && DCACHE_FA_ROW_NUM > 1 &&
                stQueryPresent[r] && stQueryDone[r] && !stQueryHit[r] &&
                !mshrAddrHit[portOutRegTagStg[r]];

            // One-shot results (side-channel): a real serve — hit or
            // genuine miss, for a granted request — frees the entry so a
            // repeat access cannot observe a recency-dependent fast path.
            stQueryConsume[r] = (faServeHit[r] || faGenuineMiss[r]) &&
                                currentReqValid[r];

            // Store hold at the arbiter (the FSM-era pendingSearchActive
            // mechanism, so flush/busy semantics are unchanged):
            //  - while the store's own search is scanning (measured: saves
            //    ~3 wasted granted passes per store AND frees the port the
            //    dual-row scan wants), and
            //  - while the scan is starving for a port (rare).
            port.pendingSearchActive[r] =
                port.activeFA && DCACHE_FA_ROW_NUM > 1 &&
                r >= DCACHE_LSU_READ_PORT_NUM &&
                (scanStarveCnt >= 4'd12 ||
                 (port.lsuCacheReq[r] &&
                  stQueryPresent[FA_LIVE_STORE_QUERY] &&
                  !stQueryDone[FA_LIVE_STORE_QUERY]));
        end

        // Live store-request query (ADDR stage): drives the hold above
        stQueryTag[FA_LIVE_STORE_QUERY] =
            muxIn[DCACHE_LSU_WRITE_PORT_BEGIN].tagDataIn;
        stQueryConsume[FA_LIVE_STORE_QUERY] = FALSE;

        // Tag array outputs with SA/FA selection
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                muxTagOut[r].tagDataOut[w] = tagArrayDataOutTmp[w][ portOutRegTagStg[r] ];
                muxTagOut[r].tagValidOut[w] = tagArrayValidOutTmp[w][ portOutRegTagStg[r] ];
            end

            if (!port.activeFA || r >= DCACHE_LSU_PORT_NUM) begin
                // SA mode or MSHR port: pass through live result
                muxTagOut[r].tagHit = repIsHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrConflict = mshrConflict[ portOutRegTagStg[r] ];
                muxTagOut[r].mshrReadHit = mshrReadHit[ portOutRegTagStg[r] ];
                muxTagOut[r].mshrAddrHit = mshrAddrHit[ portOutRegTagStg[r] ];
                muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[ portOutRegTagStg[r] ];
                muxTagOut[r].mshrReadData = mshrReadData[ portOutRegTagStg[r] ];
            end
            else if (DCACHE_FA_ROW_NUM > 1) begin
                // FA multi-row: serve from the search table.
                if (faServeHit[r]) begin
                    muxTagOut[r].tagHit = TRUE;
                    muxTagOut[r].mshrConflict = FALSE;
                end
                else if (faGenuineMiss[r]) begin
                    // Search complete, line absent, no MSHR involvement:
                    // allow MSHR allocation.
                    muxTagOut[r].tagHit = FALSE;
                    muxTagOut[r].mshrConflict = FALSE;
                end
                else begin
                    // Absent (allocating), still scanning, or a hit that
                    // must wait for its own MSHR: replay/retry.
                    muxTagOut[r].tagHit = FALSE;
                    muxTagOut[r].mshrConflict = TRUE;
                end
                muxTagOut[r].mshrReadHit = mshrReadHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrAddrHit = mshrAddrHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[portOutRegTagStg[r]];
                muxTagOut[r].mshrReadData = mshrReadData[portOutRegTagStg[r]];
            end
            else begin
                // Single-row FA: pass through live result
                muxTagOut[r].tagHit = repIsHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrConflict = mshrConflict[portOutRegTagStg[r]];
                muxTagOut[r].mshrReadHit = mshrReadHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrAddrHit = mshrAddrHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[portOutRegTagStg[r]];
                muxTagOut[r].mshrReadData = mshrReadData[portOutRegTagStg[r]];
            end
        end


        // Same-index write guard (SRAM macro semantics): if another array
        // port performs an MSHR write to this load's index in the same TAG
        // cycle, the load's tag/data reads are undefined with SRAM macros.
        // Force a replay via mshrConflict (the standard blocked-load path);
        // the next pass reads cleanly. Stores are held off at the arbiter;
        // MSHR writes must not be stalled there (denying them starves the
        // refill that same-index loads are spinning on), so the load yields.
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            if (portInRegGrantTagStg[p] &&
                portInRegTagStg[p] < DCACHE_LSU_READ_PORT_NUM) begin
                for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                    if (q != p && portInRegGrantTagStg[q] &&
                        (muxInReg[q].tagWE || muxInReg[q].dataWE ||
                         muxInReg[q].dataWE_OnTagHit) &&
                        muxInReg[q].indexIn == muxInReg[p].indexIn) begin
                        muxTagOut[portInRegTagStg[p]].tagHit = FALSE;
                        muxTagOut[portInRegTagStg[p]].mshrConflict = TRUE;
                    end
                end
            end
        end

        // ===== 7. TAG stage: data-array inputs =====
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            port.dataArrayDataIn[p]    = muxInReg[p].dataDataIn;
            port.dataArrayDirtyIn[p]   = muxInReg[p].dataDirtyIn;
            // Write-way steering: flush writes always land on the walked
            // way (evictWay = flushWay), independent of tagWE. Without the
            // isFlushReq term, a tagWE=0 flush write (the
            // FLUSH_DIRTY_CLEAR phase) would steer to repHitWay — the bogus
            // tag-compare result against the walker's tagDataIn=0 — and
            // clear the wrong way's dirty bit (design doc §5.2).
            port.dataArrayWriteWay[p]  =
                (muxInReg[p].tagWE || muxInReg[p].isFlushReq)
                    ? muxInReg[p].evictWay : repHitWay[p];
            // Flush: always read from evictWay (=flushWay) since the
            // all-ways flush iterates flushWay in both SA and FA modes.
            // FA victim eviction: use MSHR's saved evictWay directly
            // (the live globalEvictEntry may have changed since allocation).
            // SA victim eviction: use replArrayResult (per-set LRU, stable).
            if (muxInReg[p].isFlushReq) begin
                port.dataArrayDoesReadEvictedWay[p] = FALSE;
                port.dataArrayReadWay[p] = muxInReg[p].evictWay;
            end
            else if (port.activeFA && muxInReg[p].isVictimEviction) begin
                port.dataArrayDoesReadEvictedWay[p] = FALSE;
                port.dataArrayReadWay[p] = muxInReg[p].evictWay;
            end
            else begin
                port.dataArrayDoesReadEvictedWay[p] = muxInReg[p].isVictimEviction;
                port.dataArrayReadWay[p] = repHitWay[p];
            end
            port.dataArrayByteWE_In[p] = muxInReg[p].dataByteWE;
            port.dataArrayWE[p] =
                muxInReg[p].dataWE || (muxInReg[p].dataWE_OnTagHit && repIsHit[p]);
            port.dataArrayIndexIn[p]   = muxInReg[p].indexIn;
        end

        // FA multi-row: suppress default WE for LSU requests
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (portInRegTagStg[p] == r && portInRegGrantTagStg[p])
                        port.dataArrayWE[p] = muxInReg[p].dataWE;
                end
            end
        end

        // FA multi-row: data array override on a table serve
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (faServeHit[r] &&
                        portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                        port.dataArrayIndexIn[p] = DCacheIndexPath'(stQueryHitRow[r]);
                        port.dataArrayReadWay[p] = stQueryHitWay[r];
                        port.dataArrayWriteWay[p] = stQueryHitWay[r];
                        if (muxInReg[p].dataWE_OnTagHit)
                            port.dataArrayWE[p] = TRUE;
                    end
                end
            end
        end

        // Replacement info update
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            isReplSameIndex[p] = FALSE;
            for (int i = 0; i < p; i++) begin
                if (muxInReg[i].indexIn == muxInReg[p].indexIn)
                    isReplSameIndex[p] = TRUE;
            end

            port.replArrayIndexIn[p] = muxInReg[p].indexIn;
            port.replArrayDataIn[p] = 0;
            if (isReplSameIndex[p]) begin
                port.replArrayWE[p] = FALSE;
            end
            else begin
                if (muxInReg[p].isProbeReq || muxInReg[p].isProbeInv) begin
                    // Probe accesses never update replacement state: a
                    // match-gated touch would make FA victim selection a
                    // function of region-N contents (design doc §5.3).
                    port.replArrayWE[p] = FALSE;
                end
                else if (muxInReg[p].tagWE) begin
                    port.replArrayWE[p] = TRUE;
                    port.replArrayDataIn[p] = muxInReg[p].evictWay;
                end
                else if (muxInReg[p].isVictimEviction || muxInReg[p].isFlushReq) begin
                    // Victim and flush READS are not accesses: they must
                    // not update replacement state (the flush read's
                    // repIsHit compares against tag-of-0 and could
                    // otherwise touch tag-0 rows; design doc §4.2.3).
                    port.replArrayWE[p] = FALSE;
                end
                else begin
                    port.replArrayWE[p] = repIsHit[p];
                    port.replArrayDataIn[p] = repHitWay[p];
                end
            end
        end

        // FA multi-row: suppress default LRU updates for LSU requests
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                        if (!muxInReg[p].tagWE && !muxInReg[p].isVictimEviction)
                            port.replArrayWE[p] = FALSE;
                    end
                end
            end
        end

        // FA multi-row: LRU override on a table serve
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (faServeHit[r] &&
                        portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                        port.replArrayWE[p] = TRUE;
                        port.replArrayIndexIn[p] = DCacheIndexPath'(stQueryHitRow[r]);
                        port.replArrayDataIn[p] = stQueryHitWay[r];
                    end
                end
            end
        end

        // ===== 8. DATA stage: data-array outputs =====
        dataArrayDataOutTmp = port.dataArrayDataOut;
        dataArrayDirtyOutTmp = port.dataArrayDirtyOut;
        replArrayDataOutTmp = port.replArrayDataOut;
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            muxDataOut[r].dataDataOut = dataArrayDataOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].dataDirtyOut = dataArrayDirtyOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].replDataOut = replArrayDataOutTmp[ portOutRegDataStg[r] ];
        end
    end

    // --- FA search table instance ---
    // Held in reset while in SA mode (the mode-switch flush invalidates
    // the arrays; stale search state must not survive into FA mode).
    FaSearchTable #(
        .ENTRY_NUM(FA_SEARCH_ENTRY_NUM),
        .ROW_NUM(DCACHE_FA_ROW_NUM),
        .WAY_NUM(DCACHE_WAY_NUM),
        .TAG_WIDTH($bits(DCacheTagPath)),
        .ALLOC_PORT_NUM(DCACHE_LSU_PORT_NUM),
        .SNOOP_PORT_NUM(DCACHE_ARRAY_PORT_NUM),
        .SCAN_PORT_NUM(FA_SCAN_PORT_NUM),
        .QUERY_PORT_NUM(FA_QUERY_PORT_NUM)
    ) searchTable (
        .clk(port.clk),
        .rst(port.rst || !port.activeFA),
        .allocReq(stAllocReq),
        .allocTag(stAllocTag),
        .allocGrant(stAllocGrant),
        .scanReq(stScanReq),
        .scanRow(stScanRow),
        .scanGrant(stScanGrant),
        .scanTag(stScanTag),
        .scanTagValid(stScanTagValid),
        .scanCollided(stScanCollided),
        .queryTag(stQueryTag),
        .queryConsume(stQueryConsume),
        .queryPresent(stQueryPresent),
        .queryDone(stQueryDone),
        .queryHit(stQueryHit),
        .queryHitRow(stQueryHitRow),
        .queryHitWay(stQueryHitWay),
        .snoopWE(stSnoopWE),
        .snoopRow(stSnoopRow),
        .snoopWay(stSnoopWay),
        .snoopTag(stSnoopTag),
        .snoopValid(stSnoopValid),
        // Epoch-based ReplayQueue wakeup outputs (design doc §4, the
        // deferred epoch-wakeup path): exercised by the FaSearchTable unit
        // bench but not consumed
        // here — HybDCache holds replayed accesses via the mux mshrConflict
        // path, not searchID epochs. Left explicitly unconnected.
        .allocID(),
        .allocEpoch(),
        .queryID(),
        .entryDone(),
        .entryEpoch()
    );

    // Scan data return: tags of the harvested ports, one cycle after issue
    always_comb begin
        for (int sp = 0; sp < FA_SCAN_PORT_NUM; sp++) begin
            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                stScanTag[sp][w]      = scanIssuedReg[sp] ? port.tagArrayDataOut[w][scanPortReg[sp]] : '0;
                stScanTagValid[sp][w] = scanIssuedReg[sp] ? port.tagArrayValidOut[w][scanPortReg[sp]] : 1'b0;
            end
            stScanCollided[sp] = scanIssuedReg[sp] && scanCollideReg[sp];
        end
    end

    // Output to each port
    always_comb begin
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            port.lsuMuxTagOut[r] = muxTagOut[r];
            port.lsuMuxDataOut[r] = muxDataOut[r];
        end
        for (int r = 0; r < MSHR_NUM; r++) begin
            port.mshrCacheMuxTagOut[r] = muxTagOut[r + DCACHE_LSU_PORT_NUM];
            port.mshrCacheMuxDataOut[r] = muxDataOut[r + DCACHE_LSU_PORT_NUM];
        end
    end

`ifdef RSD_SRAM_CONTENTION_DEBUG
    // Consumed-collision monitors: print when an array read whose result is
    // actually consumed (FA load serve, MSHR victim/flush capture, FA search
    // tag scan) collides with a same-row write in the same cycle — the case
    // where an SRAM macro returns undefined data. Fires at the TAG-stage
    // edge, the same simulation time as the RAM model's corruption events.
    // Writer identity: muxPort 0..LSU_READ-1 = load, LSU_WRITE = store,
    // >= DCACHE_LSU_PORT_NUM = MSHR.
    always_ff @(posedge port.clk) begin
        logic serveRead;
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            // (1) FA load serve: data array read redirected to hit row/way
            serveRead = 1'b0;
            for (int r = 0; r < DCACHE_LSU_READ_PORT_NUM; r++) begin
                if (faServeHit[r] &&
                    portInRegTagStg[p] == r && portInRegGrantTagStg[p])
                    serveRead = 1'b1;
            end
            if (serveRead) begin
                for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                    if (q != p && port.dataArrayWE[q] &&
                        port.dataArrayIndexIn[q] == port.dataArrayIndexIn[p])
                        $display("[FA-SERVE-DATA-COLLISION @%0t] readPort=%0d row=%0h way=%0d writerPort=%0d writerWay=%0d writerMux=%0d",
                            $time, p, port.dataArrayIndexIn[p], port.dataArrayReadWay[p],
                            q, port.dataArrayWriteWay[q], portInRegTagStg[q]);
                end
                if (port.dataArrayWE[p])
                    $display("[FA-SERVE-OWNWRITE @%0t] readPort=%0d row=%0h way=%0d",
                        $time, p, port.dataArrayIndexIn[p], port.dataArrayReadWay[p]);
            end

            // (2) MSHR victim/flush capture: tag+data reads consumed in
            // RECEIVE_TAG/RECEIVE_DATA phases (victimAddr and writeback line)
            if (portInRegGrantTagStg[p] && portInRegTagStg[p] >= DCACHE_LSU_PORT_NUM &&
                (muxInReg[p].isVictimEviction || muxInReg[p].isFlushReq) &&
                !muxInReg[p].tagWE) begin
                for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                    if (q != p && port.tagArrayWE[q] &&
                        port.tagArrayIndexIn[q] == port.tagArrayIndexIn[p])
                        $display("[FA-VICTIM-TAG-COLLISION @%0t] readPort=%0d row=%0h writerPort=%0d writerMux=%0d",
                            $time, p, port.tagArrayIndexIn[p], q, portInRegTagStg[q]);
                    if (q != p && port.dataArrayWE[q] &&
                        port.dataArrayIndexIn[q] == port.dataArrayIndexIn[p])
                        $display("[FA-VICTIM-DATA-COLLISION @%0t] readPort=%0d row=%0h writerPort=%0d writerMux=%0d",
                            $time, p, port.dataArrayIndexIn[p], q, portInRegTagStg[q]);
                end
            end
        end

        // (4) SA-mode load read vs cross-port write to the same row: the
        // classic same-line load/store overlap. Safe on read-first BRAM
        // (the load's bytes are not being written), undefined on the macro.
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            if (!port.activeFA && portInRegGrantTagStg[p] &&
                portInRegTagStg[p] < DCACHE_LSU_READ_PORT_NUM &&
                !muxInReg[p].tagWE && !port.dataArrayWE[p]) begin
                for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                    if (q != p && port.dataArrayWE[q] &&
                        port.dataArrayIndexIn[q] == port.dataArrayIndexIn[p])
                        $display("[SA-LOAD-DATA-COLLISION @%0t] readPort=%0d row=%0h hit=%b writerPort=%0d writerMux=%0d",
                            $time, p, port.dataArrayIndexIn[p], repIsHit[p], q, portInRegTagStg[q]);
                end
            end
        end

        // (3) FA search-table scan collision: detected at issue by the
        // harvest logic; the table restarts the affected entry.
        for (int sp = 0; sp < FA_SCAN_PORT_NUM; sp++) begin
            if (scanIssue[sp] && scanIssueCollide[sp])
                $display("[FA-SEARCH-TAG-COLLISION @%0t] row=%0h port=%0d",
                    $time, stScanRow[sp], scanIssuePort[sp]);
        end
    end
`endif

    // =========================================================================
    // MSHR victim-read collision tracking (synthesized — silicon needs it).
    // A victim/flush READ's captured tag/data are undefined on an SRAM
    // macro if another port writes the same index in the same read window.
    // Since the arbiter defers colliding stores, the remaining writer is
    // another MSHR (refill/invalidate). Track per MSHR: set on a collision
    // in either window, reset when the MSHR starts a new read attempt;
    // the miss handler checks the flag before consuming the capture.
    logic victimReadCollided[MSHR_NUM];

    always_ff @(posedge port.clk) begin
        logic isVictimReadAddr, w1, w2;
        int m;
        if (port.rst) begin
            for (int i = 0; i < MSHR_NUM; i++)
                victimReadCollided[i] <= FALSE;
        end
        else begin
            // W1: tag read addressed at ADDR stage, latched at this edge.
            // Writer signals here are ADDR-stage (driven from muxIn).
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (port.cacheArrayInGrant[p] &&
                    port.cacheArrayInSel[p] >= DCACHE_LSU_PORT_NUM) begin
                    m = int'(port.cacheArrayInSel[p]) - DCACHE_LSU_PORT_NUM;
                    isVictimReadAddr =
                        (muxIn[port.cacheArrayInSel[p]].isVictimEviction ||
                         muxIn[port.cacheArrayInSel[p]].isFlushReq ||
                         muxIn[port.cacheArrayInSel[p]].isProbeReq) &&
                        !muxIn[port.cacheArrayInSel[p]].tagWE;
                    if (isVictimReadAddr) begin
                        w1 = FALSE;
                        for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                            // A granted PROBE_INVALIDATE access counts as a
                            // same-index writer UNCONDITIONALLY (keyed on
                            // the flag, not on its match-dependent tagWE) —
                            // otherwise a concurrent same-index probe's
                            // retry would reveal whether the OTHER miss's
                            // address was warm in the last SA epoch
                            // (design doc §5.3 W1 rule).
                            if (q != p &&
                                (port.tagArrayWE[q] ||
                                 (port.cacheArrayInGrant[q] &&
                                  muxIn[port.cacheArrayInSel[q]].isProbeInv)) &&
                                port.tagArrayIndexIn[q] == port.tagArrayIndexIn[p])
                                w1 = TRUE;
                        end
                        // New read attempt: reset to this window's outcome
                        victimReadCollided[m] <= w1;
                    end
                end
            end
            // W2: data read addressed at TAG stage, latched at this edge.
            // Writer signals here are TAG-stage (driven from muxInReg).
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegGrantTagStg[p] &&
                    portInRegTagStg[p] >= DCACHE_LSU_PORT_NUM &&
                    (muxInReg[p].isVictimEviction || muxInReg[p].isFlushReq) &&
                    !muxInReg[p].tagWE) begin
                    m = int'(portInRegTagStg[p]) - DCACHE_LSU_PORT_NUM;
                    w2 = FALSE;
                    for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                        if (q != p && port.dataArrayWE[q] &&
                            port.dataArrayIndexIn[q] == port.dataArrayIndexIn[p])
                            w2 = TRUE;
                    end
                    if (w2)
                        victimReadCollided[m] <= TRUE;
                end
            end
        end
    end

    always_comb begin
        for (int i = 0; i < MSHR_NUM; i++)
            port.mshrVictimReadCollided[i] = victimReadCollided[i];
    end

`ifndef RSD_SYNTHESIS
    // =========================================================================
    // Serve-time statistics (simulation only)
    //
    // Counted at the point the pipeline consumes results (final muxTagOut of
    // a granted LSU request at TAG stage), so replay passes and stale search
    // results cannot be misattributed — the real*/unique* counters above
    // have that defect at multi-row (they sample per-port search state
    // without checking the request's tag and count replay passes as unique
    // accesses; see fadcache-hit-counters-unreliable).
    //
    // Disposition of every granted LSU pass is exactly one of:
    //   served hit      (tagHit)
    //   miss allocation (!tagHit && !mshrConflict — proceeds to MSHR)
    //   replay pass     (!tagHit && mshrConflict — blocked/invalid/guarded)
    // =========================================================================
`ifdef RSD_HYB_DCACHE_TRACE
    longint traceCycle;
    always_ff @(posedge port.clk) begin
        if (port.rst) traceCycle <= 0;
        else          traceCycle <= traceCycle + 1;
    end
`endif
    DataPath statServedLoadHit, statServedStoreHit;
    DataPath statLoadMissAlloc, statStoreMissAlloc;
    DataPath statLoadReplayPass, statStoreReplayPass;
    DataPath statLoadBypassReady;      // granted loads with MSHR data ready
    DataPath statSearchStarted;        // IDLE/DONE -> ACTIVE transitions
    DataPath statMuxGuardReplay;       // load replays forced by the same-index write guard
    DataPath statCyclesFA;             // cycles with activeFA
    DataPath statCyclesSearchActive;   // FA cycles with any search in ACTIVE

    // Replay-pass cause breakdown (FA mode; index [0]=load, [1]=store class)
    DataPath statReplayBlock[2];       // search not DONE yet
    DataPath statReplayInvalid[2];     // DONE, tag matches, result miss/invalid
    DataPath statReplayMSHRWait[2];    // DONE hit, waiting on own MSHR data
    DataPath statReplaySA[2];          // SA-mode mshrConflict passthrough


    always_ff @(posedge port.clk) begin
        int dLoadHit, dStoreHit, dLoadMiss, dStoreMiss;
        int dLoadReplay, dStoreReplay, dBypass, dGuard;
        int dStarted;
        int r;
        if (port.rst) begin
            statServedLoadHit <= '0;
            statServedStoreHit <= '0;
            statLoadMissAlloc <= '0;
            statStoreMissAlloc <= '0;
            statLoadReplayPass <= '0;
            statStoreReplayPass <= '0;
            statLoadBypassReady <= '0;
            statSearchStarted <= '0;
            statMuxGuardReplay <= '0;
            statCyclesFA <= '0;
            statCyclesSearchActive <= '0;
            for (int c = 0; c < 2; c++) begin
                statReplayBlock[c] <= '0;
                statReplayInvalid[c] <= '0;
                statReplayMSHRWait[c] <= '0;
                statReplaySA[c] <= '0;
            end
        end
        else begin
            dLoadHit = 0; dStoreHit = 0; dLoadMiss = 0; dStoreMiss = 0;
            dLoadReplay = 0; dStoreReplay = 0; dBypass = 0; dGuard = 0;
            dStarted = 0;

            // Disposition of every granted LSU pass
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegGrantTagStg[p] && portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
                    r = portInRegTagStg[p];
`ifdef RSD_HYB_DCACHE_TRACE
                    // Request stream: every granted LSU pass, at the
                    // point its outcome is decided. Replayed accesses
                    // re-appear until served — that is the processor
                    // genuinely re-requesting.
                    $display("[DC-REQ  %6d] %s addr=%08x %s %s",
                        traceCycle,
                        (r < DCACHE_LSU_READ_PORT_NUM) ? "LOAD " : "STORE",
                        port.activeFA
                            ? HybFA_BuildFullAddr(muxInReg[p].indexIn,
                                                  muxInReg[p].tagDataIn)
                            : HybSA_BuildFullAddr(muxInReg[p].indexIn,
                                                  muxInReg[p].tagDataIn),
                        port.activeFA ? "FA" : "SA",
                        muxTagOut[r].tagHit ? "HIT" :
                        muxTagOut[r].mshrConflict ? "REPLAY" : "MISS->MSHR");
`endif
                    if (muxTagOut[r].tagHit) begin
                        if (r < DCACHE_LSU_READ_PORT_NUM) dLoadHit++;
                        else dStoreHit++;
                    end
                    else if (muxTagOut[r].mshrConflict) begin
                        automatic int cls = (r < DCACHE_LSU_READ_PORT_NUM) ? 0 : 1;
                        if (cls == 0) dLoadReplay++;
                        else dStoreReplay++;
                        if (!port.activeFA)
                            statReplaySA[cls] <= statReplaySA[cls] + 1;
                        else if (!stQueryPresent[r] || !stQueryDone[r])
                            statReplayBlock[cls] <= statReplayBlock[cls] + 1;
                        else if (stQueryHit[r])
                            statReplayMSHRWait[cls] <= statReplayMSHRWait[cls] + 1;
                        else
                            statReplayInvalid[cls] <= statReplayInvalid[cls] + 1;
                        // mismatch category retired: attach/dedup removed it
                    end
                    else begin
                        if (r < DCACHE_LSU_READ_PORT_NUM) dLoadMiss++;
                        else dStoreMiss++;
                    end
                    if (r < DCACHE_LSU_READ_PORT_NUM &&
                        muxTagOut[r].mshrAddrHit && muxTagOut[r].mshrReadHit)
                        dBypass++;
                    // Same-index write guard fired on this granted load
                    if (r < DCACHE_LSU_READ_PORT_NUM && !muxTagOut[r].tagHit &&
                        muxTagOut[r].mshrConflict) begin
                        for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                            if (q != p && portInRegGrantTagStg[q] &&
                                (muxInReg[q].tagWE || muxInReg[q].dataWE ||
                                 muxInReg[q].dataWE_OnTagHit) &&
                                muxInReg[q].indexIn == muxInReg[p].indexIn)
                                dGuard++;
                        end
                    end
                end
            end

            // Search-table activity (observed, not intrusive):
            // started = new entries (granted alloc for an absent tag)
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                if (stAllocReq[i] && stAllocGrant[i] && !stQueryPresent[i])
                    dStarted++;
            end

            statServedLoadHit <= statServedLoadHit + dLoadHit;
            statServedStoreHit <= statServedStoreHit + dStoreHit;
            statLoadMissAlloc <= statLoadMissAlloc + dLoadMiss;
            statStoreMissAlloc <= statStoreMissAlloc + dStoreMiss;
            statLoadReplayPass <= statLoadReplayPass + dLoadReplay;
            statStoreReplayPass <= statStoreReplayPass + dStoreReplay;
            statLoadBypassReady <= statLoadBypassReady + dBypass;
            statMuxGuardReplay <= statMuxGuardReplay + dGuard;
            statSearchStarted <= statSearchStarted + dStarted;

            if (port.activeFA) begin
                statCyclesFA <= statCyclesFA + 1;
                if (scanAnyReq)
                    statCyclesSearchActive <= statCyclesSearchActive + 1;
            end
        end
    end

    final begin
        $display("");
        $display("=== HybDCache Serve-Time Statistics ===");
        $display("(Counted at TAG-stage consumption of granted LSU requests;");
        $display(" replay passes and stale searches cannot be misattributed)");
        $display("Load  : hits %0d, miss allocations %0d, replay passes %0d",
            statServedLoadHit, statLoadMissAlloc, statLoadReplayPass);
        $display("Store : hits %0d, miss allocations %0d, replay passes %0d",
            statServedStoreHit, statStoreMissAlloc, statStoreReplayPass);
        if (statServedLoadHit + statLoadMissAlloc > 0)
            $display("Load hit rate (hits/(hits+allocs)): %0.2f%%",
                100.0 * real'(statServedLoadHit) /
                real'(statServedLoadHit + statLoadMissAlloc));
        if (statServedStoreHit + statStoreMissAlloc > 0)
            $display("Store hit rate (hits/(hits+allocs)): %0.2f%%",
                100.0 * real'(statServedStoreHit) /
                real'(statServedStoreHit + statStoreMissAlloc));
        $display("Load passes with MSHR bypass ready: %0d", statLoadBypassReady);
        $display("Same-index write-guard load replays: %0d", statMuxGuardReplay);
        if (statCyclesFA > 0) begin
            $display("--- FA mode ---");
            $display("FA cycles: %0d (search ACTIVE in %0d = %0.1f%%)",
                statCyclesFA, statCyclesSearchActive,
                100.0 * real'(statCyclesSearchActive) / real'(statCyclesFA));
            $display("Searches started: %0d", statSearchStarted);
            $display("Replay causes  load : block %0d, invalid %0d, mshrWait %0d",
                statReplayBlock[0],
                statReplayInvalid[0], statReplayMSHRWait[0]);
            $display("Replay causes  store: block %0d, invalid %0d, mshrWait %0d",
                statReplayBlock[1],
                statReplayInvalid[1], statReplayMSHRWait[1]);
        end
        $display("SA-mode replay passes: load %0d, store %0d",
            statReplaySA[0], statReplaySA[1]);
    end
`endif

endmodule : HybDCacheMux


module HybDCacheMissHandler(
    HybDCacheIF.HybDCacheMissHandler port,
    RecoveryManagerIF.DCacheMissHandler recovery
);

    MissStatusHandlingRegister nextMSHR[MSHR_NUM];
    MissStatusHandlingRegister mshr[MSHR_NUM];
    logic flushMSHR_Entry[MSHR_NUM];
    logic flushMSHR_Allocation[MSHR_NUM];

    logic portIsAllocatedByStore[MSHR_NUM];
    DCacheLinePath mergedLine[MSHR_NUM];

    logic mshrFlushComplete[MSHR_NUM];

`ifndef RSD_SYNTHESIS
    initial begin
        for (int i = 0; i < MSHR_NUM; i++)
            mshr[i] = '0;
    end
`endif

    always_ff@(posedge port.clk) begin
        if (port.rst) begin
            for (int i = 0; i < MSHR_NUM; i++) begin
                mshr[i].valid <= FALSE;
                mshr[i].phase <= MSHR_PHASE_INVALID;
                mshr[i].canBeInvalid <= FALSE;
                mshr[i].isAllocatorLoadFlushed <= FALSE;
                mshr[i].isAllocatedByStore <= FALSE;
            end
        end
        else begin
            mshr <= nextMSHR;
        end
    end

    always_comb begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            port.mshrPhase[i] = mshr[i].phase;
            port.mshrData[i] = mshr[i].line;
            port.mshrValid[i] = mshr[i].valid;
            port.mshrAddr[i] = mshr[i].newAddr;
            // Victim-location lock: from data capture (RECEIVE_DATA has
            // registered the writeback snapshot) until the fill
            // overwrites the slot at MISS_WRITE_CACHE_REQUEST. Applies
            // to clean victims too: a store landing after the snapshot
            // is lost either way (memory never sees it).
            // The fill target (evictRow/evictWay) is doomed from the
            // victim-data snapshot (RECEIVE_DATA) until the fill lands
            // (MISS_WRITE_CACHE_REQUEST): a store serving as a hit there
            // is overwritten by the fill. victimValid is NOT required —
            // it is cleared at MISS_READ_MEM_REQUEST, but the slot stays
            // doomed; a store can only hit a VALID line, and any valid
            // line at the fill target will be destroyed by the fill, so
            // suppressing is always correct (the store replays and, once
            // the fill lands, misses and allocates its own MSHR).
            // Exclude UNCACHABLE MSHRs: they never fill a cache line, so
            // there is no doomed slot — yet an uncachable miss passes
            // through phases inside the [RECEIVE_DATA, MISS_WRITE_CACHE]
            // numeric range (MISS_READ_MEM_REQUEST/RECEIVE, and for stores
            // UNCACHABLE_WRITE_*), and in FA mode still carries a real
            // reserved evictRow/evictWay. Without this guard it would
            // spuriously suppress a legitimate store hit on that line.
            port.mshrVictimLocked[i] =
                mshr[i].valid &&
                !mshr[i].isUncachable &&
                mshr[i].phase >= MSHR_PHASE_VICTIM_RECEIVE_DATA &&
                mshr[i].phase <= MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
            port.mshrVictimRow[i] = mshr[i].evictRow;
            port.mshrVictimWay[i] = mshr[i].evictWay;
        end
        port.mshrFlushComplete = mshrFlushComplete[0];
    end

    DCacheLinePath portStoredLineData;
    logic [DCACHE_LINE_BYTE_NUM-1:0] portStoredLineByteWE;
    always_comb begin
        portStoredLineData = port.storedLineData;
        portStoredLineByteWE = port.storedLineByteWE;
    end

    always_comb begin

        for (int i = 0; i < MSHR_NUM; i++)
            portIsAllocatedByStore[i] = port.isAllocatedByStore[i];

        for (int i = 0; i < MSHR_NUM; i++) begin
            nextMSHR[i] = mshr[i];

            if (port.mshrCanBeInvalidDirect[i])
                nextMSHR[i].canBeInvalid = TRUE;

            flushMSHR_Allocation[i] = SelectiveFlushDetector(
                recovery.toRecoveryPhase, recovery.flushRangeHeadPtr,
                recovery.flushRangeTailPtr, recovery.flushAllInsns,
                port.initMSHR_ActiveListPtr[i]);
            flushMSHR_Entry[i] = SelectiveFlushDetector(
                recovery.toRecoveryPhase, recovery.flushRangeHeadPtr,
                recovery.flushRangeTailPtr, recovery.flushAllInsns,
                mshr[i].activeListPtr);
            if (flushMSHR_Entry[i] && !mshr[i].isAllocatedByStore) begin
                nextMSHR[i].isAllocatorLoadFlushed = TRUE;
                nextMSHR[i].canBeInvalid = TRUE;
            end

            // SA/FA addressing: index and tag from address
            if (port.activeFA) begin
                port.mshrCacheMuxIn[i].indexIn = mshr[i].evictRow;
                port.mshrCacheMuxIn[i].tagDataIn = HybFA_ToTagPartFromFullAddr(mshr[i].newAddr);
            end
            else begin
                port.mshrCacheMuxIn[i].indexIn = HybSA_ToIndexPartFromFullAddr(mshr[i].newAddr);
                port.mshrCacheMuxIn[i].tagDataIn = HybSA_ToTagPartFromFullAddr(mshr[i].newAddr);
            end
            port.mshrCacheMuxIn[i].dataDataIn = mshr[i].line;
            port.mshrCacheMuxIn[i].dataByteWE = {DCACHE_LINE_BYTE_NUM{1'b1}};
            port.mshrCacheMuxIn[i].tagValidIn = TRUE;

            port.mshrCacheReq[i] = FALSE;
            port.mshrCacheMuxIn[i].tagWE = FALSE;
            port.mshrCacheMuxIn[i].dataWE = FALSE;
            port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
            port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
            port.mshrCacheMuxIn[i].evictWay = mshr[i].evictWay;
            port.mshrCacheMuxIn[i].isVictimEviction = FALSE;
            port.mshrCacheMuxIn[i].isFlushReq = FALSE;
            port.mshrCacheMuxIn[i].isProbeReq = FALSE;
            port.mshrCacheMuxIn[i].isProbeInv = FALSE;

            port.mshrMemReq[i] = FALSE;
            port.mshrMemMuxIn[i].data = mshr[i].line;
            port.mshrMemMuxIn[i].we = FALSE;
            port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;

            mshrFlushComplete[i] = FALSE;
            mergedLine[i] = '0;

            // Victim reservation: reserve at allocation (cachable FA
            // misses only), release whenever the MSHR is not in use.
            port.faVictimReserve[i] = port.activeFA &&
                port.initMSHR[i] && !flushMSHR_Allocation[i] &&
                !port.isUncachable[i] && !mshr[i].valid;
            port.faVictimRelease[i] = !mshr[i].valid && !port.initMSHR[i];

            case(mshr[i].phase)
                default: begin
                    if (port.initMSHR[i] && !flushMSHR_Allocation[i]) begin
                        nextMSHR[i].valid = TRUE;
                        nextMSHR[i].newAddr = port.initMSHR_Addr[i];
                        nextMSHR[i].newValid = FALSE;
                        nextMSHR[i].victimValid = FALSE;
                        nextMSHR[i].victimDirty = FALSE;
                        nextMSHR[i].victimReceived = FALSE;
                        nextMSHR[i].memSerial = '0;
                        nextMSHR[i].memWSerial = '0;
                        nextMSHR[i].lineArrived = FALSE;
                        nextMSHR[i].probeMatchValid = FALSE;
                        nextMSHR[i].probeMatchWay = '0;
                        nextMSHR[i].canBeInvalid = FALSE;
                        nextMSHR[i].isAllocatorLoadFlushed = FALSE;
                        nextMSHR[i].isAllocatedByStore = portIsAllocatedByStore[i];
                        nextMSHR[i].isUncachable = port.isUncachable[i];
                        if (port.activeFA) begin
                            // Capture the RESERVED victim (per-MSHR;
                            // concurrent misses get distinct entries)
                            nextMSHR[i].evictWay = FaEntryToWay(port.faVictimReserveEntry[i]);
                            nextMSHR[i].evictRow = FaEntryToRow(port.faVictimReserveEntry[i]);
                        end
                        else begin
                            nextMSHR[i].evictWay = '0;
                            nextMSHR[i].evictRow = '0;
                        end
                        nextMSHR[i].flushIndex = '0;
                        nextMSHR[i].flushWay = '0;

                        if (port.isUncachable[i])
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                        else
                            nextMSHR[i].phase = MSHR_PHASE_VICTIM_REQUEST;
                        nextMSHR[i].activeListPtr = port.initMSHR_ActiveListPtr[i];
                    end
                    else if (port.dcFlushing && (i == 0)) begin
                        nextMSHR[i].valid = TRUE;
                        nextMSHR[i].newAddr = '0;
                        nextMSHR[i].newValid = FALSE;
                        nextMSHR[i].lineArrived = FALSE;
                        nextMSHR[i].probeMatchValid = FALSE;
                        nextMSHR[i].probeMatchWay = '0;
                        nextMSHR[i].victimValid = FALSE;
                        nextMSHR[i].victimDirty = FALSE;
                        nextMSHR[i].victimReceived = FALSE;
                        nextMSHR[i].memSerial = '0;
                        nextMSHR[i].memWSerial = '0;
                        nextMSHR[i].canBeInvalid = FALSE;
                        nextMSHR[i].isAllocatorLoadFlushed = FALSE;
                        nextMSHR[i].isAllocatedByStore = FALSE;
                        nextMSHR[i].isUncachable = FALSE;
                        nextMSHR[i].flushIndex = '0;
                        nextMSHR[i].flushWay = '0;
                        nextMSHR[i].line = '0;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                        nextMSHR[i].activeListPtr = port.initMSHR_ActiveListPtr[i];
                    end
                end

                // --- Flush states ---
                MSHR_PHASE_FLUSH_VICTIM_REQEUST: begin
                    // Read-only victim read. The invalidation is a separate
                    // access (MSHR_PHASE_FLUSH_VICTIM_INVALIDATE): an SRAM
                    // macro returns no read data on a write cycle, so a
                    // combined write+read would lose the victim tag/data.
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].indexIn = mshr[i].flushIndex;
                    port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                    port.mshrCacheMuxIn[i].tagWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
                    port.mshrCacheMuxIn[i].isFlushReq = TRUE;
                    // Always target specific flushWay (all-ways iteration)
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].flushWay;
                    nextMSHR[i].phase =
                        port.mshrCacheGrt[i] ?
                        MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG : MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                end

                MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG: begin
                    // A same-index write during the tag-read window makes
                    // this capture undefined on an SRAM macro — re-issue.
                    if (port.mshrVictimReadCollided[i]) begin
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                    end
                    // Check specific flushWay (all-ways iteration)
                    else if (port.mshrCacheMuxTagOut[i].tagValidOut[mshr[i].flushWay]) begin
                        // Address format follows the REGION, not just the
                        // mode: region-N rows hold SA-format tags by
                        // construction, so an FA-mode FULL walk must
                        // rebuild their addresses with the SA layout —
                        // HybFA_BuildFullAddr drops the row and would
                        // misread the zero-extended SA tag as a line
                        // address (design doc §5.1).
                        /* verilator lint_off UNSIGNED */
                        if (port.activeFA &&
                            32'(mshr[i].flushIndex) < DCACHE_FA_ROW_NUM)
                            nextMSHR[i].victimAddr =
                                HybFA_BuildFullAddr(
                                    mshr[i].flushIndex,
                                    port.mshrCacheMuxTagOut[i].tagDataOut[mshr[i].flushWay]);
                        else
                            nextMSHR[i].victimAddr =
                                HybSA_BuildFullAddr(
                                    mshr[i].flushIndex,
                                    port.mshrCacheMuxTagOut[i].tagDataOut[mshr[i].flushWay]);
                        /* verilator lint_on UNSIGNED */
                        nextMSHR[i].victimValid = TRUE;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA;
                    end
                    else begin
                        nextMSHR[i].victimValid = FALSE;
                        // TO_FA keep-valid pass, region-N rows: an invalid
                        // entry needs no write at all — skip to CHECK.
                        /* verilator lint_off UNSIGNED */
                        if (port.flushKind == DC_FLUSH_TO_FA &&
                            32'(mshr[i].flushIndex) >= DCACHE_FA_ROW_NUM)
                            nextMSHR[i].phase = MSHR_PHASE_FLUSH_CHECK;
                        else
                            nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
                        /* verilator lint_on UNSIGNED */
                    end
                end

                MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA: begin
                    if (port.mshrVictimReadCollided[i]) begin
                        // Data-read window collided — discard and re-issue.
                        nextMSHR[i].victimValid = FALSE;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                    end
                    else begin
                        nextMSHR[i].victimReceived = TRUE;
                        nextMSHR[i].line = port.mshrCacheMuxDataOut[i].dataDataOut;
                        nextMSHR[i].victimDirty = port.mshrCacheMuxDataOut[i].dataDirtyOut;
                        // TO_FA keep-valid pass, region-N rows: preserved
                        // SA lines are written back (dirty) but stay
                        // VALID — clean lines need no write; dirty lines
                        // take the dirty-clear write, then writeback
                        // (design doc §5.1/§5.2).
                        /* verilator lint_off UNSIGNED */
                        if (port.flushKind == DC_FLUSH_TO_FA &&
                            32'(mshr[i].flushIndex) >= DCACHE_FA_ROW_NUM)
                            nextMSHR[i].phase =
                                port.mshrCacheMuxDataOut[i].dataDirtyOut ?
                                MSHR_PHASE_FLUSH_DIRTY_CLEAR :
                                MSHR_PHASE_FLUSH_CHECK;
                        else
                            nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
                        /* verilator lint_on UNSIGNED */
                    end
                end

                MSHR_PHASE_FLUSH_DIRTY_CLEAR: begin
                    // Clear the walked way's dirty bit without touching
                    // tag/valid/data: dataWE=1 with byteWE='0 (the dirty
                    // array's WE follows dataWE and is not byte-gated);
                    // the write way is steered from evictWay by the
                    // isFlushReq override in the mux — with tagWE=0 it
                    // would otherwise land on repHitWay (design doc §5.2).
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].indexIn = mshr[i].flushIndex;
                    port.mshrCacheMuxIn[i].tagWE = FALSE;
                    port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                    port.mshrCacheMuxIn[i].dataWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataByteWE = '0;
                    port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
                    port.mshrCacheMuxIn[i].isFlushReq = TRUE;
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].flushWay;
                    if (port.mshrCacheGrt[i])
                        // Reached only for dirty lines: write back next.
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_DIRTY_CLEAR;
                end

                MSHR_PHASE_FLUSH_VICTIM_INVALIDATE: begin
                    // Clear tag valid, data, and dirty of the flushed way in a
                    // dedicated write access, after the victim was captured.
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].indexIn = mshr[i].flushIndex;
                    port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                    port.mshrCacheMuxIn[i].tagWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
                    port.mshrCacheMuxIn[i].isFlushReq = TRUE;
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].flushWay;
                    if (port.mshrCacheGrt[i])
                        nextMSHR[i].phase = mshr[i].victimDirty ?
                            MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM :
                            MSHR_PHASE_FLUSH_CHECK;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
                end

                MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM: begin
                    port.mshrMemReq[i] = TRUE;
                    port.mshrMemMuxIn[i].we = TRUE;
                    port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;
                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                        nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE;
                    end
                    else
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM;
                end

                MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE: begin
                    port.mshrMemReq[i] = FALSE;
                    if (mshr[i].victimValid && mshr[i].victimDirty &&
                        !(port.memAccessResponse.valid &&
                          mshr[i].memWSerial == port.memAccessResponse.serial))
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_CHECK;
                end

                MSHR_PHASE_FLUSH_CHECK: begin
                    // Iterate all ways × the kind's row range. FULL and
                    // TO_FA walk every row (all valid bits from the old
                    // mode must be visited); TO_SA walks only the FA rows
                    // — FA contents live exclusively in region W, so the
                    // FA->SA switch flush is an 8-row walk (design doc
                    // §5.1/§5.2).
                    if (mshr[i].flushWay == DCACHE_WAY_NUM - 1) begin
                        nextMSHR[i].flushWay = '0;
                        /* verilator lint_off UNSIGNED */
                        if ((port.flushKind == DC_FLUSH_TO_SA)
                                ? (32'(mshr[i].flushIndex) >= DCACHE_FA_ROW_NUM - 1)
                                : (&(mshr[i].flushIndex))
                        ) begin
                        /* verilator lint_on UNSIGNED */
                            nextMSHR[i].flushIndex = '0;
                            mshrFlushComplete[i] = TRUE;
                        end
                        else begin
                            nextMSHR[i].flushIndex = mshr[i].flushIndex + 1;
                        end
                    end
                    else begin
                        nextMSHR[i].flushWay = mshr[i].flushWay + 1;
                    end

                    nextMSHR[i].victimValid = FALSE;
                    nextMSHR[i].victimDirty = FALSE;
                    nextMSHR[i].victimReceived = FALSE;
                    nextMSHR[i].memSerial = '0;
                    nextMSHR[i].memWSerial = '0;
                    nextMSHR[i].line = '0;

                    if (mshrFlushComplete[i]) begin
                        nextMSHR[i].phase = MSHR_PHASE_INVALID;
                        nextMSHR[i].valid = FALSE;
                    end
                    else
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                end

                // --- Miss handling states ---
                MSHR_PHASE_VICTIM_REQUEST: begin
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].tagWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
                    port.mshrCacheMuxIn[i].isVictimEviction = TRUE;
                    if (port.mshrCacheGrt[i])
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_RECEIVE_TAG;
                    else if (mshr[i].isAllocatorLoadFlushed)
                        nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_REQUEST;
                end

                MSHR_PHASE_VICTIM_RECEIVE_TAG: begin
                    if (port.mshrVictimReadCollided[i]) begin
                        // Tag-read window collided — re-issue the read.
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_REQUEST;
                    end
                    else begin
                        nextMSHR[i].tagDataOut = port.mshrCacheMuxTagOut[i].tagDataOut;
                        nextMSHR[i].tagValidOut = port.mshrCacheMuxTagOut[i].tagValidOut;
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_RECEIVE_DATA;
                    end
                end

                MSHR_PHASE_VICTIM_RECEIVE_DATA: begin
                    if (port.mshrVictimReadCollided[i]) begin
                        // Data-read window collided — discard and re-issue.
                        nextMSHR[i].victimValid = FALSE;
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_REQUEST;
                    end
                    else begin
                        if (port.activeFA) begin
                            // FA: evictWay/evictRow pre-computed from global LRU at allocation
                            if (mshr[i].tagValidOut[mshr[i].evictWay]) begin
                                nextMSHR[i].victimAddr =
                                    HybFA_BuildFullAddr(
                                        mshr[i].evictRow,
                                        mshr[i].tagDataOut[mshr[i].evictWay]);
                                nextMSHR[i].victimValid = TRUE;
                            end
                            else begin
                                nextMSHR[i].victimValid = FALSE;
                            end
                        end
                        else begin
                            // SA: evict way from per-set LRU
                            nextMSHR[i].evictWay = port.mshrCacheMuxDataOut[i].replDataOut;
                            if (mshr[i].tagValidOut[nextMSHR[i].evictWay]) begin
                                nextMSHR[i].victimAddr =
                                    HybSA_BuildFullAddr(
                                        HybSA_ToIndexPartFromFullAddr(mshr[i].newAddr),
                                        mshr[i].tagDataOut[nextMSHR[i].evictWay]);
                                nextMSHR[i].victimValid = TRUE;
                            end
                            else begin
                                nextMSHR[i].victimValid = FALSE;
                            end
                        end

                        nextMSHR[i].victimReceived = TRUE;
                        nextMSHR[i].line = port.mshrCacheMuxDataOut[i].dataDataOut;
                        nextMSHR[i].victimDirty = port.mshrCacheMuxDataOut[i].dataDirtyOut;

                        if (nextMSHR[i].victimValid && nextMSHR[i].victimDirty)
                            nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_TO_MEM;
                        else
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    end
                end

                MSHR_PHASE_VICTIM_WRITE_TO_MEM: begin
`ifdef RSD_HYB_DCACHE_TRACE
                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack)
                        $display("[DC-WBDATA] mshr=%0d addr=%08x data=%016x",
                            i, mshr[i].victimAddr, mshr[i].line);
`endif
                    port.mshrMemReq[i] = TRUE;
                    port.mshrMemMuxIn[i].we = TRUE;
                    port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;
                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                        nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_COMPLETE;
                    end
                    else
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_TO_MEM;
                end

                MSHR_PHASE_VICTIM_WRITE_COMPLETE: begin
                    port.mshrMemReq[i] = FALSE;
                    if (mshr[i].victimValid && mshr[i].victimDirty &&
                        !(port.memAccessResponse.valid &&
                          mshr[i].memWSerial == port.memAccessResponse.serial))
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_COMPLETE;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                end

                MSHR_PHASE_MISS_READ_MEM_REQUEST: begin
                    nextMSHR[i].victimValid = FALSE;
                    port.mshrMemReq[i] = TRUE;
                    port.mshrMemMuxIn[i].we = FALSE;
                    port.mshrMemMuxIn[i].addr = HybToLineAddrFromFullAddr(mshr[i].newAddr);
                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                        nextMSHR[i].memSerial = port.mshrMemMuxOut[i].serial;
                        // Arm the level-armed line capture for this
                        // serial (first-match-wins from here on).
                        nextMSHR[i].lineArrived = FALSE;
                        // FA-mode cachable misses probe region N under
                        // the memory shadow; SA and uncachable go
                        // straight to the receive wait.
                        nextMSHR[i].phase =
                            (port.activeFA && !mshr[i].isUncachable)
                                ? MSHR_PHASE_PROBE_REQUEST
                                : MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                    end
                    else
                        nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                end

                // --- FA fill probe (design doc §5.3) ---
                // Runs between the fetch issue and the receive wait; every
                // phase also latches the memory result on a serial match
                // (level-armed, first-match-wins), so a probe stall can
                // never lose the one-cycle memAccessResult pulse.
                MSHR_PHASE_PROBE_REQUEST: begin
                    if (!mshr[i].lineArrived && port.memAccessResult.valid &&
                        mshr[i].memSerial == port.memAccessResult.serial) begin
`ifdef RSD_HYB_DCACHE_TRACE
                        $display("[DC-MEMDATA] mshr=%0d addr=%08x data=%016x",
                            i, HybToLineAddrFromFullAddr(mshr[i].newAddr),
                            port.memAccessResult.data);
`endif
                        nextMSHR[i].line = port.memAccessResult.data;
                        nextMSHR[i].newValid = TRUE;
                        nextMSHR[i].lineArrived = TRUE;
                    end
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].indexIn =
                        HybSA_ToIndexPartFromFullAddr(mshr[i].newAddr);
                    port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                    port.mshrCacheMuxIn[i].tagWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].isProbeReq = TRUE;
                    nextMSHR[i].phase = port.mshrCacheGrt[i] ?
                        MSHR_PHASE_PROBE_RECEIVE_TAG : MSHR_PHASE_PROBE_REQUEST;
                end

                MSHR_PHASE_PROBE_RECEIVE_TAG: begin
                    if (!mshr[i].lineArrived && port.memAccessResult.valid &&
                        mshr[i].memSerial == port.memAccessResult.serial) begin
`ifdef RSD_HYB_DCACHE_TRACE
                        $display("[DC-MEMDATA] mshr=%0d addr=%08x data=%016x",
                            i, HybToLineAddrFromFullAddr(mshr[i].newAddr),
                            port.memAccessResult.data);
`endif
                        nextMSHR[i].line = port.memAccessResult.data;
                        nextMSHR[i].newValid = TRUE;
                        nextMSHR[i].lineArrived = TRUE;
                    end
                    if (port.mshrVictimReadCollided[i]) begin
                        nextMSHR[i].phase = MSHR_PHASE_PROBE_REQUEST;
                    end
                    else begin
                        nextMSHR[i].probeMatchValid = FALSE;
                        nextMSHR[i].probeMatchWay = '0;
                        for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                            if (port.mshrCacheMuxTagOut[i].tagValidOut[w] &&
                                port.mshrCacheMuxTagOut[i].tagDataOut[w] ==
                                HybSA_ToTagPartFromFullAddr(mshr[i].newAddr)
                            ) begin
                                nextMSHR[i].probeMatchValid = TRUE;
                                nextMSHR[i].probeMatchWay = DCacheWayPath'(w);
                            end
                        end
                        nextMSHR[i].phase = MSHR_PHASE_PROBE_INVALIDATE;
                    end
                end

                MSHR_PHASE_PROBE_INVALIDATE: begin
                    if (!mshr[i].lineArrived && port.memAccessResult.valid &&
                        mshr[i].memSerial == port.memAccessResult.serial) begin
`ifdef RSD_HYB_DCACHE_TRACE
                        $display("[DC-MEMDATA] mshr=%0d addr=%08x data=%016x",
                            i, HybToLineAddrFromFullAddr(mshr[i].newAddr),
                            port.memAccessResult.data);
`endif
                        nextMSHR[i].line = port.memAccessResult.data;
                        nextMSHR[i].newValid = TRUE;
                        nextMSHR[i].lineArrived = TRUE;
                    end
                    // Unconditional write ACCESS (uniform port traffic for
                    // every address and every region-N state); tagWE only
                    // on a region-N match, and hard-killed here at the
                    // source for SA indexes inside region W — a zero-
                    // extended 13-bit compare must never be able to
                    // invalidate a live 19-bit-tagged FA line.
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].indexIn =
                        HybSA_ToIndexPartFromFullAddr(mshr[i].newAddr);
                    /* verilator lint_off UNSIGNED */
                    port.mshrCacheMuxIn[i].tagWE =
                        mshr[i].probeMatchValid &&
                        (32'(HybSA_ToIndexPartFromFullAddr(mshr[i].newAddr))
                            >= DCACHE_FA_ROW_NUM);
                    /* verilator lint_on UNSIGNED */
                    port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                    port.mshrCacheMuxIn[i].tagDataIn = '0;
                    port.mshrCacheMuxIn[i].dataWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].probeMatchWay;
                    port.mshrCacheMuxIn[i].isProbeInv = TRUE;
                    if (port.mshrCacheGrt[i]) begin
                        // The invalidated copy was clean by invariant
                        // (region N is clean throughout FA mode), so
                        // discarding it is safe in any order.
                        if (mshr[i].lineArrived)
                            nextMSHR[i].phase = mshr[i].isAllocatedByStore ?
                                MSHR_PHASE_MISS_MERGE_STORE_DATA :
                                MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                        else
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_PROBE_INVALIDATE;
                    end
                end

                MSHR_PHASE_MISS_READ_MEM_RECEIVE: begin
`ifdef RSD_HYB_DCACHE_TRACE
                    if (!mshr[i].lineArrived && port.memAccessResult.valid &&
                        mshr[i].memSerial == port.memAccessResult.serial)
                        $display("[DC-MEMDATA] mshr=%0d addr=%08x data=%016x",
                            i, HybToLineAddrFromFullAddr(mshr[i].newAddr),
                            port.memAccessResult.data);
`endif
                    if (!mshr[i].lineArrived &&
                        !(port.memAccessResult.valid &&
                          mshr[i].memSerial == port.memAccessResult.serial))
                        nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                    else begin
                        // Either the line arrives this cycle, or it was
                        // already captured during the probe phases.
                        if (!mshr[i].lineArrived) begin
                            nextMSHR[i].line = port.memAccessResult.data;
                            nextMSHR[i].lineArrived = TRUE;
                        end
                        nextMSHR[i].newValid = TRUE;
                        if (mshr[i].isAllocatedByStore)
                            nextMSHR[i].phase = MSHR_PHASE_MISS_MERGE_STORE_DATA;
                        else if (mshr[i].isUncachable)
                            nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                        else
                            nextMSHR[i].phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                    end
                end

                MSHR_PHASE_MISS_MERGE_STORE_DATA: begin
                    HybMergeStoreDataToLine(mergedLine[i], mshr[i].line,
                        portStoredLineData, portStoredLineByteWE);
                    nextMSHR[i].line = mergedLine[i];
                    if (mshr[i].isUncachable)
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                end

                MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM: begin
                    port.mshrMemReq[i] = TRUE;
                    port.mshrMemMuxIn[i].we = TRUE;
                    port.mshrMemMuxIn[i].addr = HybToLineAddrFromFullAddr(mshr[i].newAddr);
                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                        nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE;
                    end
                    else
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM;
                end

                MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE: begin
                    port.mshrMemReq[i] = FALSE;
                    if (mshr[i].newValid &&
                        !(port.memAccessResponse.valid &&
                          mshr[i].memWSerial == port.memAccessResponse.serial))
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                end

                MSHR_PHASE_MISS_WRITE_CACHE_REQUEST: begin
`ifdef RSD_HYB_DCACHE_TRACE
                    if (port.mshrCacheGrt[i])
                        $display("[DC-FILLDATA] mshr=%0d addr=%08x data=%016x dirty=%0d",
                            i, HybToLineAddrFromFullAddr(mshr[i].newAddr),
                            mshr[i].line, mshr[i].isAllocatedByStore);
`endif
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].tagWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = mshr[i].isAllocatedByStore;
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].evictWay;
                    if (port.mshrCacheGrt[i])
                        nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    else if (mshr[i].isAllocatorLoadFlushed)
                        nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    else
                        nextMSHR[i].phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                end

                MSHR_PHASE_MISS_HANDLING_COMPLETE: begin
                    if (mshr[i].canBeInvalid || mshr[i].isAllocatedByStore) begin
                        nextMSHR[i].phase = MSHR_PHASE_INVALID;
                        nextMSHR[i].valid = FALSE;
                    end
                end
            endcase
        end
    end

`ifdef RSD_FUNCTIONAL_SIMULATION
    localparam MSHR_DEADLOCK_DETECT_CYCLES = 500;
    integer cycles[MSHR_NUM];
    always_ff @(posedge port.clk) begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            if (port.rst || !mshr[i].valid)
                cycles[i] <= 0;
            else
                cycles[i] <= cycles[i] + 1;
        end
    end

    generate
        for (genvar i = 0; i < MSHR_NUM; i++) begin
            `RSD_ASSERT_CLK(
                port.clk,
                !(cycles[i] > MSHR_DEADLOCK_DETECT_CYCLES),
                "MSHR deadlock detected (SA)"
            );
        end
    endgenerate

    // FENCE.I-in-FA loaded-gun guard (design doc §5.1): an FA-mode walk
    // must never find a valid DIRTY line at a region-N row. Region-N
    // lines are guaranteed clean throughout FA mode (eager writeback at
    // the SA->FA switch; nothing dirties them in FA mode) — if this
    // fires, that invariant is broken and the walk would otherwise write
    // the line back via an address rebuilt from an SA-format tag.
    always_ff @(posedge port.clk) begin
        if (!port.rst && port.activeFA) begin
            for (int i = 0; i < MSHR_NUM; i++) begin
                /* verilator lint_off UNSIGNED */
                if (mshr[i].phase == MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA &&
                    !port.mshrVictimReadCollided[i] &&
                    32'(mshr[i].flushIndex) >= DCACHE_FA_ROW_NUM &&
                    mshr[i].victimValid &&
                    port.mshrCacheMuxDataOut[i].dataDirtyOut
                ) begin
                    $error("HybDCacheMissHandler: FA-mode walk found a valid dirty region-N line (row %0d way %0d) — clean-region-N invariant broken",
                        mshr[i].flushIndex, mshr[i].flushWay);
                end
                /* verilator lint_on UNSIGNED */
            end
        end
    end
`endif

endmodule : HybDCacheMissHandler


// =========================================================================
// HybDCache top module (Phase 3, combined SA/FA controllers)
//
// Combined SA/FA sub-modules select behavior via activeFA signal.
// The FA controller uses DCACHE_FA_ROW_NUM for search/addressing.
// The shared HybDCacheArray provides the physical SRAM arrays.
// =========================================================================

module HybDCache(
    LoadStoreUnitIF.DCache lsu,
    CacheSystemIF.DCache cacheSystem,
    ControllerIF.DCache ctrl,
    RecoveryManagerIF.DCacheMissHandler recovery
);
    // dcacheFA_Mode_in assigned in the CacheFlushManager always_comb block

    // =========================================================================
    // Switch controller FSM
    // =========================================================================
    typedef enum logic [1:0] {
        HYB_NORMAL,
        HYB_FLUSH_WAIT,
        HYB_FLUSH_ACTIVE,
        HYB_SWAP
    } HybSwitchPhase;

    // Pure-FA build (RSD_USE_FA_DCACHE): FA is active from reset and
    // mcachectl mode changes are ignored (the CSR-triggered flush still
    // runs; only the SA<->FA swap is disabled).
`ifdef RSD_USE_HYB_DCACHE
    localparam logic HYB_PURE_FA = FALSE;
`else
    localparam logic HYB_PURE_FA = TRUE;
`endif

    logic activeFA;
    logic pendingFA;
    HybSwitchPhase switchPhase;

    // Internal interface for shared arrays
    HybDCacheIF hybPort(lsu.clk, lsu.rst, lsu.rstStart);
    assign hybPort.activeFA = activeFA;

    // Flush kind for the walker: FENCE.I always runs the FULL
    // writeback+invalidate walk; mode switches use the direction-specific
    // kinds. Pure-FA: mode switching is inert, every flush is FULL.
    assign hybPort.flushKind =
        (HYB_PURE_FA || cacheSystem.dcFlushIsFenceI) ? DC_FLUSH_FULL
                                                     : (pendingFA ? DC_FLUSH_TO_FA
                                                                  : DC_FLUSH_TO_SA);

    // Switch tail (post-flush, pre-swap): keep LSU blocked until activeFA
    // has actually flipped. NOT asserted during HYB_FLUSH_WAIT — in-flight
    // MSHR misses must drain (their loads need to replay) before the
    // flush can be acked, so blocking there would deadlock.
    assign hybPort.switchTailActive =
        (switchPhase == HYB_FLUSH_ACTIVE) || (switchPhase == HYB_SWAP);

    // Shared array
    HybDCacheArray array(hybPort);

    // Shared sub-modules (identical logic for SA and FA)
    HybCacheController controller(hybPort);
    HybMemoryReqPortArbiter memArbiter(hybPort);
    HybMemoryReqPortMultiplexer memMux(hybPort);

    // Combined SA/FA controller sub-modules (select on activeFA)
    HybDCacheArbiter arbiter(hybPort);
    HybDCacheMux mux(hybPort);
    HybDCacheMissHandler missHandler(hybPort, recovery);


    // =========================================================================
    // SA top-level wiring (derived from DCache top module)
    // =========================================================================
    logic hit[DCACHE_LSU_PORT_NUM];
    logic missReq[DCACHE_LSU_PORT_NUM];
    PhyAddrPath missAddr[DCACHE_LSU_PORT_NUM];
    logic missIsUncachable[DCACHE_LSU_PORT_NUM];
    ActiveListIndexPath missActiveListPtr[DCACHE_LSU_PORT_NUM];

    DCacheLinePath storedLineData;
    logic [DCACHE_LINE_BYTE_NUM-1:0] storedLineByteWE;

    PhyAddrPath dcReadAddrRegTagStg[DCACHE_LSU_READ_PORT_NUM];
    PhyAddrPath dcReadAddrRegDataStg[DCACHE_LSU_READ_PORT_NUM];
    logic dcReadReqReg[DCACHE_LSU_READ_PORT_NUM];
    logic lsuCacheGrtReg[DCACHE_LSU_PORT_NUM];
    logic dcReadUncachableReg[DCACHE_LSU_READ_PORT_NUM];
    ActiveListIndexPath dcReadActiveListPtrReg[DCACHE_LSU_READ_PORT_NUM];

    logic dcWriteReqReg;
    PhyAddrPath dcWriteAddrReg;
    logic dcWriteUncachableReg;

    logic lsuLoadHasAllocatedMSHR[DCACHE_LSU_READ_PORT_NUM];
    MSHR_IndexPath lsuLoadMSHRID[DCACHE_LSU_READ_PORT_NUM];
    logic lsuStoreHasAllocatedMSHR[DCACHE_LSU_WRITE_PORT_NUM];
    MSHR_IndexPath lsuStoreMSHRID[DCACHE_LSU_WRITE_PORT_NUM];

    logic lsuMSHRAddrHit[DCACHE_LSU_READ_PORT_NUM];
    MSHR_IndexPath lsuMSHRAddrHitMSHRID[DCACHE_LSU_READ_PORT_NUM];
    logic lsuMSHRReadHit[DCACHE_LSU_READ_PORT_NUM];
    DCacheLinePath lsuMSHRReadData[DCACHE_LSU_READ_PORT_NUM];

    logic lsuMakeMSHRCanBeInvalidDirect[MSHR_NUM];
    logic mshrConflict[DCACHE_LSU_PORT_NUM];

    logic portInitMSHR[MSHR_NUM];
    PhyAddrPath portInitMSHR_Addr[MSHR_NUM];
    ActiveListIndexPath portInitMSHR_ActiveListPtr[MSHR_NUM];
    logic portIsAllocatedByStore[MSHR_NUM];
    logic portIsUncachable[MSHR_NUM];

`ifndef RSD_SYNTHESIS
    `ifndef RSD_VIVADO_SIMULATION
        initial begin
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                dcReadAddrRegTagStg[i] = '0;
                dcReadAddrRegDataStg[i] = '0;
                dcReadUncachableReg[i] = '0;
                dcReadActiveListPtrReg[i] = '0;
            end
            dcWriteAddrReg = '0;
            dcWriteUncachableReg = '0;
        end
    `endif
`endif

    // Pipeline registers
    always_ff @(posedge lsu.clk) begin
        if (lsu.rst) begin
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++)
                dcReadReqReg[i] <= FALSE;
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++)
                lsuCacheGrtReg[i] <= FALSE;
            dcWriteReqReg <= '0;
        end
        else begin
            lsuCacheGrtReg <= hybPort.lsuCacheGrt;

            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                dcReadReqReg[i] <= lsu.dcReadReq[i];
                dcReadAddrRegTagStg[i] <= lsu.dcReadAddr[i];
                dcReadUncachableReg[i] <= lsu.dcReadUncachable[i];
                dcReadActiveListPtrReg[i] <= lsu.dcReadActiveListPtr[i];
            end

            dcReadAddrRegDataStg <= dcReadAddrRegTagStg;

            dcWriteReqReg <= lsu.dcWriteReq;
            dcWriteAddrReg <= lsu.dcWriteAddr;
            dcWriteUncachableReg <= lsu.dcWriteUncachable;
        end
    end

    `RSD_STATIC_ASSERT(
        $bits(LSQ_BlockDataPath) <= $bits(DCacheLinePath),
        "The width of a DCache line must be same or greater than that of an LSQ block."
    );

    // Load/Store request wiring and hit detection
    always_comb begin

        // --- Load request (MemoryExecutionStage) ---
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            hybPort.lsuCacheReq[(i+DCACHE_LSU_READ_PORT_BEGIN)] = lsu.dcReadReq[i];
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagWE = FALSE;
            if (activeFA) begin
                hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].indexIn = HybFA_ToIndexPartFromFullAddr(lsu.dcReadAddr[i]);
                hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagDataIn = HybFA_ToTagPartFromFullAddr(lsu.dcReadAddr[i]);
            end
            else begin
                hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].indexIn = HybSA_ToIndexPartFromFullAddr(lsu.dcReadAddr[i]);
                hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagDataIn = HybSA_ToTagPartFromFullAddr(lsu.dcReadAddr[i]);
            end
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagValidIn = TRUE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDataIn = '0;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataByteWE = '0;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE_OnTagHit = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDirtyIn = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].evictWay = '0;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isVictimEviction = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isFlushReq = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isProbeReq = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isProbeInv = FALSE;
        end

        // --- Load hit detection (MemoryTagAccessStage) ---
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            hit[i] = FALSE;
            if (hybPort.lsuMuxTagOut[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagHit &&
                lsuCacheGrtReg[(i+DCACHE_LSU_READ_PORT_BEGIN)])
                hit[i] = TRUE;
        end

        // --- Load data output (MemoryAccessStage) ---
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.dcReadData[i] = hybPort.lsuMuxDataOut[i].dataDataOut;
            lsu.dcReadHit[i] = hit[i];
        end

        // --- Store request (commit stage) ---
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            assert(DCACHE_LSU_WRITE_PORT_NUM == 1);
            storedLineData = lsu.dcWriteData;
            storedLineByteWE = lsu.dcWriteByteWE;

            hybPort.lsuCacheReq[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = lsu.dcWriteReq;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagWE = FALSE;
            if (activeFA) begin
                hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].indexIn = HybFA_ToIndexPartFromFullAddr(lsu.dcWriteAddr);
                hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagDataIn = HybFA_ToTagPartFromFullAddr(lsu.dcWriteAddr);
            end
            else begin
                hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].indexIn = HybSA_ToIndexPartFromFullAddr(lsu.dcWriteAddr);
                hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagDataIn = HybSA_ToTagPartFromFullAddr(lsu.dcWriteAddr);
            end
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagValidIn = TRUE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDataIn = storedLineData;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataByteWE = storedLineByteWE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE_OnTagHit = TRUE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDirtyIn = TRUE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].evictWay = '0;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isVictimEviction = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isFlushReq = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isProbeReq = FALSE;
            hybPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isProbeInv = FALSE;

            lsu.dcWriteReqAck = hybPort.lsuCacheGrt[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
        end

        // --- Store hit detection ---
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            assert(DCACHE_LSU_WRITE_PORT_NUM == 1);
            hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = FALSE;
            if (hybPort.lsuMuxTagOut[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagHit &&
                lsuCacheGrtReg[(i+DCACHE_LSU_WRITE_PORT_BEGIN)])
                hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = TRUE;
            lsu.dcWriteHit = hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
        end

    end

    always_comb begin
        hybPort.storedLineData = storedLineData;
        hybPort.storedLineByteWE = storedLineByteWE;
    end

    // Miss request generation
    always_comb begin
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            missReq[i] =
                !hit[i] &&
                !hybPort.lsuMuxTagOut[i].mshrConflict &&
                dcReadReqReg[i] &&
                lsuCacheGrtReg[i];
            missAddr[i] = dcReadAddrRegTagStg[i];
            missIsUncachable[i] = dcReadUncachableReg[i];
            missActiveListPtr[i] = dcReadActiveListPtrReg[i];
        end

        for (int i = DCACHE_LSU_WRITE_PORT_BEGIN; i < DCACHE_LSU_WRITE_PORT_NUM + DCACHE_LSU_READ_PORT_NUM; i++) begin
            assert(DCACHE_LSU_WRITE_PORT_NUM == 1);
            missReq[i] = !hit[i] && !hybPort.lsuMuxTagOut[i].mshrConflict &&
                         dcWriteReqReg && lsuCacheGrtReg[i];
            missAddr[i] = dcWriteAddrReg;
            missIsUncachable[i] = dcWriteUncachableReg;
            missActiveListPtr[i] = '0;
        end
    end

    // MSHR allocation
    always_comb begin
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsuLoadHasAllocatedMSHR[i] = FALSE;
            lsuLoadMSHRID[i] = '0;
        end
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsuStoreHasAllocatedMSHR[i] = FALSE;
            lsuStoreMSHRID[i] = '0;
        end

        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsuMSHRAddrHit[i] = hybPort.lsuMuxTagOut[i].mshrAddrHit;
            lsuMSHRAddrHitMSHRID[i] = hybPort.lsuMuxTagOut[i].mshrAddrHitMSHRID;
            lsuMSHRReadHit[i] = hybPort.lsuMuxTagOut[i].mshrReadHit;
            lsuMSHRReadData[i] = hybPort.lsuMuxTagOut[i].mshrReadData;
        end

        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++)
            mshrConflict[i] = hybPort.lsuMuxTagOut[i].mshrConflict;

        // Check address conflict in missed accesses this cycle
        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            for (int m = 0; m < i; m++) begin
                if (missReq[m]) begin
                    if (activeFA ?
                        (HybFA_ToIndexPartFromFullAddr(missAddr[i]) == HybFA_ToIndexPartFromFullAddr(missAddr[m])) :
                        (HybSA_ToIndexPartFromFullAddr(missAddr[i]) == HybSA_ToIndexPartFromFullAddr(missAddr[m])))
                        mshrConflict[i] = TRUE;
                end
            end
        end

        for (int i = 0; i < MSHR_NUM; i++) begin
            portInitMSHR[i] = FALSE;
            portInitMSHR_Addr[i] = '0;
            portInitMSHR_ActiveListPtr[i] = '0;
            portIsAllocatedByStore[i] = FALSE;
            portIsUncachable[i] = FALSE;
        end

        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            automatic logic dupLine;
            if (!missReq[i] || mshrConflict[i])
                continue;

            // Same-cycle same-line duplicate suppression: with concurrent
            // misses allowed (victim reservation), a load and a store to one line can both
            // reach GENUINE MISS in the same cycle; only one may allocate.
            dupLine = FALSE;
            for (int j = 0; j < i; j++) begin
                if (missReq[j] && !mshrConflict[j] &&
                    (missAddr[j] >> DCACHE_LINE_BYTE_NUM_BIT_WIDTH) ==
                    (missAddr[i] >> DCACHE_LINE_BYTE_NUM_BIT_WIDTH))
                    dupLine = TRUE;
            end
            if (dupLine)
                continue;

            for (int m = 0; m < MSHR_NUM; m++) begin
                if (!hybPort.mshrValid[m] && !portInitMSHR[m]) begin
                    portInitMSHR[m] = TRUE;
                    portInitMSHR_Addr[m] = missAddr[i];
                    portInitMSHR_ActiveListPtr[m] = missActiveListPtr[i];
                    portIsUncachable[m] = missIsUncachable[i];
                    if (i < DCACHE_LSU_READ_PORT_NUM) begin
                        lsuLoadHasAllocatedMSHR[i] = TRUE;
                        lsuLoadMSHRID[i] = m;
                    end
                    else begin
                        lsuStoreHasAllocatedMSHR[i-DCACHE_LSU_READ_PORT_NUM] = TRUE;
                        lsuStoreMSHRID[i-DCACHE_LSU_READ_PORT_NUM] = m;
                        portIsAllocatedByStore[m] = TRUE;
                    end
                    break;
                end
            end
        end

        for (int i = 0; i < MSHR_NUM; i++) begin
            hybPort.initMSHR[i] = portInitMSHR[i];
            hybPort.initMSHR_Addr[i] = portInitMSHR_Addr[i];
            hybPort.initMSHR_ActiveListPtr[i] = portInitMSHR_ActiveListPtr[i];
            hybPort.isAllocatedByStore[i] = portIsAllocatedByStore[i];
            hybPort.isUncachable[i] = portIsUncachable[i];
        end

        hybPort.lsuCacheGrtReg = lsuCacheGrtReg;

        // Output control signals to LSU
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++)
            lsu.dcReadBusy[i] = mshrConflict[i];
        lsu.dcWriteBusy = mshrConflict[DCACHE_LSU_WRITE_PORT_BEGIN];

        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.mshrAddrHit[i] = lsuMSHRAddrHit[i];
            lsu.mshrAddrHitMSHRID[i] = lsuMSHRAddrHitMSHRID[i];
            lsu.mshrReadHit[i] = lsuMSHRReadHit[i];
            lsu.mshrReadData[i] = lsuMSHRReadData[i];
        end

        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.loadHasAllocatedMSHR[i] = lsuLoadHasAllocatedMSHR[i];
            lsu.loadMSHRID[i] = lsuLoadMSHRID[i];
        end

        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsu.storeHasAllocatedMSHR[i] = lsuStoreHasAllocatedMSHR[i];
            lsu.storeMSHRID[i] = lsuStoreMSHRID[i];
        end
    end

    always_comb begin
        for (int i = 0; i < MSHR_NUM; i++)
            lsuMakeMSHRCanBeInvalidDirect[i] = lsu.makeMSHRCanBeInvalidDirect[i];
        for (int i = 0; i < MSHR_NUM; i++)
            hybPort.mshrCanBeInvalidDirect[i] = lsuMakeMSHRCanBeInvalidDirect[i];
    end

`ifdef RSD_HYB_DCACHE_TRACE
    // DC-DATA: value-level trace (loads served, store-hit writes,
    // fills, victim writebacks) for data-path debugging.
    longint trTopCycle;
    logic trHitDataStg[DCACHE_LSU_READ_PORT_NUM];
    always_ff @(posedge lsu.clk) begin
        if (lsu.rst) begin
            trTopCycle <= 0;
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++)
                trHitDataStg[i] <= FALSE;
        end
        else begin
            trTopCycle <= trTopCycle + 1;
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                // hit[] is TAG-stage; delay it so the print is gated by
                // the DATA-stage hit of the SAME load whose address
                // (dcReadAddrRegDataStg) and data are presented.
                trHitDataStg[i] <= hit[i];
                if (trHitDataStg[i])
                    $display("[DC-LDDATA %6d] addr=%08x data=%016x",
                        trTopCycle, dcReadAddrRegDataStg[i],
                        hybPort.lsuMuxDataOut[i].dataDataOut);
            end
            if (lsu.dcWriteReq && hybPort.lsuCacheGrt[DCACHE_LSU_WRITE_PORT_BEGIN])
                $display("[DC-STDATA %6d] addr=%08x data=%016x be=%02x",
                    trTopCycle, lsu.dcWriteAddr, lsu.dcWriteData,
                    lsu.dcWriteByteWE);
            // MSHR bypass serves: data delivered via mshrReadData at the
            // TAG stage, not through the mux data output.
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                if (lsuMSHRReadHit[i] && lsuCacheGrtReg[i])
                    $display("[DC-BYDATA %6d] addr=%08x data=%016x",
                        trTopCycle, dcReadAddrRegTagStg[i],
                        lsuMSHRReadData[i]);
            end
        end
    end
`endif

    // =========================================================================
    // Switch FSM
    // =========================================================================
    // Trigger is LEVEL-based on the mode disagreement (activeFA !=
    // mcachectl.fa_mode), not edge-based: an edge landing while a switch
    // is in flight would be silently absorbed, leaving activeFA
    // permanently inconsistent with the CSR (design doc §4.2.4). A
    // mismatch that survives a completed switch (a second CSR write
    // mid-switch) simply starts the next switch from HYB_NORMAL.
    //
    // The exported dcacheModeMismatch is masked once the switch has
    // advanced past HYB_FLUSH_WAIT: CacheFlushManager returns to
    // PHASE_FREE off dcFlushComplete BEFORE activeFA flips at HYB_SWAP,
    // and an unmasked level would re-trigger a spurious second flush in
    // that window. It stays asserted through HYB_FLUSH_WAIT so the
    // request cannot be lost if the manager is busy (e.g. a FENCE.I
    // flush in flight) when the CSR write lands.
    //
    // Pure-FA build: mode switching is disabled (the FSM never leaves
    // HYB_NORMAL); a CSR write still triggers the flush via the
    // ModeChanged pulse — "CSR write flushes, swap inert" — and the
    // level form would flush-storm on the permanent activeFA=1 vs
    // fa_mode=0 disagreement.
    assign cacheSystem.dcacheModeMismatch = HYB_PURE_FA
        ? cacheSystem.dcacheFA_ModeChanged
        : ((switchPhase == HYB_NORMAL || switchPhase == HYB_FLUSH_WAIT) &&
           (activeFA != cacheSystem.dcacheFA_Mode));

    always_ff @(posedge lsu.clk) begin
        if (lsu.rst) begin
            activeFA <= HYB_PURE_FA;
            pendingFA <= HYB_PURE_FA;
            switchPhase <= HYB_NORMAL;
        end
        else begin
            case (switchPhase)
                HYB_NORMAL: begin
                    if (!HYB_PURE_FA && activeFA != cacheSystem.dcacheFA_Mode) begin
                        pendingFA <= cacheSystem.dcacheFA_Mode;
                        switchPhase <= HYB_FLUSH_WAIT;
                    end
                end
                HYB_FLUSH_WAIT: begin
                    if (hybPort.dcFlushing)
                        switchPhase <= HYB_FLUSH_ACTIVE;
                end
                HYB_FLUSH_ACTIVE: begin
                    if (hybPort.dcFlushComplete)
                        switchPhase <= HYB_SWAP;
                end
                HYB_SWAP: begin
                    activeFA <= pendingFA;
                    switchPhase <= HYB_NORMAL;
                end
                default: switchPhase <= HYB_NORMAL;
            endcase
        end
    end

`ifndef RSD_SYNTHESIS
    // Steady-state consistency (HYB builds only — the pure-FA build has
    // a permanent, intended disagreement): a mode mismatch observed in
    // HYB_NORMAL must launch a switch within a cycle; if it persists,
    // the level trigger is broken and FA protection may silently be off.
    generate
        if (!HYB_PURE_FA) begin : gen_switch_watchdog
            logic [3:0] mismatchStuckCnt;
            always_ff @(posedge lsu.clk) begin
                if (lsu.rst) begin
                    mismatchStuckCnt <= '0;
                end
                else if (switchPhase == HYB_NORMAL &&
                         activeFA != cacheSystem.dcacheFA_Mode) begin
                    mismatchStuckCnt <= mismatchStuckCnt + 1;
                    if (mismatchStuckCnt >= 8) begin
                        $error("HybDCache: activeFA disagrees with mcachectl.fa_mode but no switch is launching");
                    end
                end
                else begin
                    mismatchStuckCnt <= '0;
                end
            end
        end
    endgenerate
`endif

    // =========================================================================
    // CacheFlushManager and memory bus wiring
    // =========================================================================
    always_comb begin
        cacheSystem.dcFlushReqAck = hybPort.dcFlushReqAck;
        cacheSystem.dcFlushComplete = hybPort.dcFlushComplete;
        hybPort.dcFlushReq = cacheSystem.dcFlushReq;
        hybPort.flushComplete = cacheSystem.flushComplete;
    end

    always_comb begin
        cacheSystem.dcMemAccessReq.valid = hybPort.memValid;
        cacheSystem.dcMemAccessReq.we = hybPort.memWE;
        cacheSystem.dcMemAccessReq.addr = hybPort.memAddr;
        cacheSystem.dcMemAccessReq.data = hybPort.memData;
        hybPort.memReqAck = cacheSystem.dcMemAccessReqAck.ack;
        hybPort.memSerial = cacheSystem.dcMemAccessReqAck.serial;
        hybPort.memAccessResult = cacheSystem.dcMemAccessResult;
        hybPort.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
        hybPort.memAccessResponse = cacheSystem.dcMemAccessResponse;
    end


    // MSHR phase/valid to LSU (for ReplayQueue gating)
    always_comb begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            lsu.mshrPhase[i] = hybPort.mshrPhase[i];
            lsu.mshrValid[i] = hybPort.mshrValid[i];
        end
    end

endmodule : HybDCache

`endif // RSD_HYB_DCACHE_COMPILE

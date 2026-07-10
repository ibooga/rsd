// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Hybrid Data Cache — shared arrays, SA+FA controller mux
//
// This entire file is only compiled when RSD_USE_HYB_DCACHE is defined.
// All FA types (FaDCacheEntryPath, FaDCacheGlobalLRU_StatePath, etc.)
// are guaranteed to be available under that define.
//

`ifdef RSD_USE_HYB_DCACHE

`include "BasicMacros.sv"

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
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
    // Tag array signals
    // =========================================================================
    logic tagArrayWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath tagArrayIndex[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayIn[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic [$bits(DCacheTagValidPath)-1:0] tagArrayOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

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
    FaDCacheGlobalLRU_StatePath globalLRU_State;
    FaDCacheEntryPath globalEvictEntry;
    logic [FADCACHE_TOTAL_ENTRIES-1:0] tagValidBitmap;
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
            end
            else begin
                dataArrayReadWayReg[p] <= port.dataArrayReadWay[p];
                dataArrayDoesReadEvictedWayReg[p] <= port.dataArrayDoesReadEvictedWay[p];
            end
        end
    end

    // FA global LRU register update
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            globalLRU_State <= FaGlobalLRU_GetPhantomClampMask();
        end
        else if (port.activeFA) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (port.replArrayWE[p]) begin
                    automatic FaDCacheGlobalLRU_StatePath we_mask;
                    automatic FaDCacheGlobalLRU_StatePath new_val;
                    automatic FaDCacheEntryPath entry;
                    entry = FaRowWayToEntry(port.replArrayIndexIn[p], port.replArrayDataIn[p]);
                    we_mask = FaGlobalLRU_CalcWriteEnable(1'b1, entry);
                    new_val = FaGlobalLRU_CalcUpdatedState(entry);
                    for (int b = 0; b < FADCACHE_GLOBAL_LRU_BIT_NUM; b++) begin
                        if (we_mask[b])
                            globalLRU_State[b] <= new_val[b];
                    end
                end
            end
            // Re-apply phantom clamp
            begin
                automatic FaDCacheGlobalLRU_StatePath phantom_mask;
                phantom_mask = FaGlobalLRU_GetPhantomClampMask();
                for (int b = 0; b < FADCACHE_GLOBAL_LRU_BIT_NUM; b++) begin
                    if (phantom_mask[b])
                        globalLRU_State[b] <= 1'b1;
                end
            end
        end
    end

    // Tag valid bitmap
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            tagValidBitmap <= '0;
        end
        else if (port.activeFA) begin
            for (int i = 0; i < MSHR_NUM; i++) begin
                if (port.initMSHR[i])
                    tagValidBitmap[globalEvictEntry] <= 1'b1;
            end
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                    if (tagArrayWE[way][p]) begin
                        tagValidBitmap[FaRowWayToEntry(tagArrayIndex[p], DCacheWayPath'(way))]
                            <= tagArrayIn[p].valid;
                    end
                end
            end
        end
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

            // Tag array (per-way, FA-width tag + valid)
            BlockTrueDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( $bits(DCacheTagValidPath) )
            ) tagArray (
                .clk( port.clk ),
                .we( tagArrayWE[way] ),
                .rwa( tagArrayIndex ),
                .wv( tagArrayIn ),
                .rv( tagArrayOutTmp[way] )
            );
        end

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

        // --- FA global LRU ---
        if (|(~tagValidBitmap)) begin
            globalEvictEntry = FaFindFirstInvalidEntry(tagValidBitmap);
        end
        else begin
            globalEvictEntry = FaGlobalLRU_CalcEvictedEntry(globalLRU_State);
        end
        port.globalLRU_EvictEntry = globalEvictEntry;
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

        // Vivado hack
        tagArrayOut = tagArrayOutTmp;

        // --- Way select and output extraction ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayReadWay[p] =
                dataArrayDoesReadEvictedWayReg[p] ? replArrayResult[p] : dataArrayReadWayReg[p];
            port.dataArrayDataOut[p] = dataArrayOut[dataArrayReadWay[p]][p];
            port.dataArrayDirtyOut[p] = dataArrayDirtyOut[dataArrayReadWay[p]][p];
        end

        // --- Tag signals ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            tagArrayIndex[p]    = port.tagArrayIndexIn[p];
            tagArrayIn[p].tag   = port.tagArrayDataIn[p];
            tagArrayIn[p].valid = port.tagArrayValidIn[p];

            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                tagArrayWE[way][p] =
                    port.tagArrayWE[p] && (way == port.tagArrayWriteWay[p]);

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
    end

endmodule : HybDCacheArray


// =========================================================================
// Shared sub-modules for HybDCache (copies of DCache originals,
// adapted to use HybDCacheIF modports)
// =========================================================================

module HybCacheController(HybDCacheIF.HybDCacheController port);
    DCachePhase regPhase, nextPhase;
    logic dcFlushReqAck, dcFlushComplete, mshrBusy, loadStoreBusy;

    always_ff @(posedge port.clk) begin
        if (port.rst) regPhase <= DCACHE_PHASE_NORMAL;
        else          regPhase <= nextPhase;
    end

    always_comb begin
        nextPhase = regPhase;
        dcFlushReqAck = FALSE;
        dcFlushComplete = FALSE;
        mshrBusy = FALSE;
        loadStoreBusy = FALSE;

        case (regPhase)
        default: nextPhase = DCACHE_PHASE_NORMAL;
        DCACHE_PHASE_NORMAL: begin
            for (int i = 0; i < MSHR_NUM; i++)
                if (port.mshrPhase[i] != MSHR_PHASE_INVALID) mshrBusy = TRUE;
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++)
                if (port.lsuCacheGrtReg[i] || port.lsuCacheGrt[i]) loadStoreBusy = TRUE;
            dcFlushReqAck = !mshrBusy;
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
// Derived from DCache.sv (SA) and FaDCache.sv (FA).
// =========================================================================

module HybDCacheArbiter(HybDCacheIF.HybDCacheArbiter port);

    logic req[DCACHE_MUX_PORT_NUM];
    logic grant[DCACHE_MUX_PORT_NUM];

    DCacheMuxPortIndexPath cacheArrayInSel[DCACHE_ARRAY_PORT_NUM];
    DCacheArrayPortIndex   cacheArrayOutSel[DCACHE_MUX_PORT_NUM];
    logic                  cacheArrayInGrant[DCACHE_ARRAY_PORT_NUM];

    // Same-index interlock classification (see the grant loop)
    DCacheIndexPath reqIndex[DCACHE_MUX_PORT_NUM];
    logic reqIsWriter[DCACHE_MUX_PORT_NUM];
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
                reqIsWriter[r] = (r >= DCACHE_LSU_READ_PORT_NUM);
            end
            else begin
                reqIndex[r] = port.mshrCacheMuxIn[r - DCACHE_LSU_PORT_NUM].indexIn;
                reqIsWriter[r] =
                    port.mshrCacheMuxIn[r - DCACHE_LSU_PORT_NUM].tagWE ||
                    port.mshrCacheMuxIn[r - DCACHE_LSU_PORT_NUM].dataWE;
            end
        end

        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            if (port.dcFlushing) begin
                req[r] = FALSE;
            end
            else if (port.activeFA &&
                     r >= DCACHE_LSU_READ_PORT_NUM &&
                     (port.pendingSearchActive[r] ||
                      (port.mshrCacheReq[0] || port.mshrCacheReq[1]))) begin
                // FA mode: block store port during search or when MSHR needs port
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
            // FA mode: skip ports locked by search controller
            if (port.activeFA && port.searchPortBusy[p])
                continue;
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

    // --- FA sequential search controller ---
    typedef enum logic [1:0] {
        SEARCH_IDLE,
        SEARCH_ACTIVE,
        SEARCH_DONE
    } SearchState;

    SearchState searchState[DCACHE_LSU_PORT_NUM];
    DCacheIndexPath searchRow[DCACHE_LSU_PORT_NUM];
    DCacheTagPath searchReqTag[DCACHE_LSU_PORT_NUM];
    logic searchResultHit[DCACHE_LSU_PORT_NUM];
    DCacheWayPath searchHitWay[DCACHE_LSU_PORT_NUM];
    DCacheIndexPath searchHitRow[DCACHE_LSU_PORT_NUM];
    logic searchResultValid[DCACHE_LSU_PORT_NUM];
    logic searchMissWriteDetected[DCACHE_LSU_PORT_NUM];
    logic lastRowChecked[DCACHE_LSU_PORT_NUM];
    logic [6:0] staleCounter[DCACHE_LSU_PORT_NUM];

    // Per-rule searchResultValid invalidation counters (simulation stats).
    // R0 ACTIVE-end hit row+way / R1 ACTIVE-end no-hit row-only /
    // R2 ACTIVE-end missWrite / R3 DONE-first no-hit row-only /
    // R4 DONE-first hit row+way / R5 DONE-steady hit row+way /
    // R6 DONE missWrite (re-asserts per cycle while condition holds)
    DataPath statInvRule[7];
    int dInvRule[7];
    localparam STALE_TIMEOUT = 32;
    logic searchPortBusy[DCACHE_ARRAY_PORT_NUM];
    DCacheArrayPortIndex searchArrayPort[DCACHE_LSU_PORT_NUM];

    logic currentReqValid[DCACHE_LSU_PORT_NUM];
    logic currentReqOrPending[DCACHE_LSU_PORT_NUM];
    logic searchMissWriteDetectedComb[DCACHE_LSU_PORT_NUM];
    logic searchPortConflict[DCACHE_LSU_PORT_NUM];
    logic muxMshrNeedsCachePort;

    DCacheTagPath capturedReqTag[DCACHE_LSU_PORT_NUM];
    DCacheArrayPortIndex capturedArrayPort[DCACHE_LSU_PORT_NUM];

    // FA perf counters
    DataPath realLoadHitCount, realLoadMissCount;
    DataPath realStoreHitCount, realStoreMissCount;
    DataPath uniqueLoadHitCount, uniqueLoadMissCount;
    DataPath uniqueStoreHitCount, uniqueStoreMissCount;
    logic prevGrantTagStg[DCACHE_ARRAY_PORT_NUM];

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

        // Per-rule invalidation accumulators (simulation statistics;
        // pruned in synthesis — no readers there)
        for (int k = 0; k < 7; k++)
            dInvRule[k] = 0;

        // FA search FSM (only active when activeFA)
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            if (port.rst || !port.activeFA) begin
                searchState[r] <= SEARCH_IDLE;
                searchRow[r] <= '0;
                searchReqTag[r] <= '0;
                searchResultHit[r] <= FALSE;
                searchResultValid[r] <= FALSE;
                searchMissWriteDetected[r] <= FALSE;
                lastRowChecked[r] <= FALSE;
                searchHitWay[r] <= '0;
                searchHitRow[r] <= '0;
                staleCounter[r] <= '0;
                searchArrayPort[r] <= '0;
            end
            else begin
                case (searchState[r])
                    SEARCH_IDLE: begin
                        if (currentReqOrPending[r] && !searchPortConflict[r]
                            && !(DCACHE_FA_ROW_NUM > 1 && muxMshrNeedsCachePort)) begin
                            searchState[r] <= SEARCH_ACTIVE;
                            searchRow[r] <= '0;
                            searchReqTag[r] <= capturedReqTag[r];
                            searchResultHit[r] <= FALSE;
                            searchResultValid[r] <= FALSE;
                            searchMissWriteDetected[r] <= FALSE;
                            lastRowChecked[r] <= FALSE;
                            searchHitWay[r] <= '0;
                            searchHitRow[r] <= '0;
                            staleCounter[r] <= '0;
                            searchArrayPort[r] <= capturedArrayPort[r];
                        end
                    end
                    SEARCH_ACTIVE: begin
                        if (searchRow[r] > 0) begin
                            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                if (tagArrayDataOutTmp[w][searchArrayPort[r]] == searchReqTag[r] &&
                                    tagArrayValidOutTmp[w][searchArrayPort[r]] &&
                                    !searchResultHit[r]) begin
                                    searchResultHit[r] <= TRUE;
                                    searchHitWay[r] <= w[DCACHE_WAY_BIT_NUM-1:0];
                                    searchHitRow[r] <= searchRow[r] - 1;
                                end
                            end
                        end
                        if (DCACHE_FA_ROW_NUM > 1) begin
                            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                    muxInReg[p].tagDataIn == searchReqTag[r])
                                    searchMissWriteDetected[r] <= TRUE;
                            end
                        end
                        if (searchRow[r] == DCACHE_FA_ROW_NUM - 1) begin
                            searchState[r] <= SEARCH_DONE;
                            searchResultValid[r] <= TRUE;
                            if (searchResultHit[r]) begin
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == searchHitRow[r] &&
                                        muxInReg[p].evictWay == searchHitWay[r]) begin
                                        searchResultValid[r] <= FALSE;
                                        dInvRule[0]++;
                                    end
                                end
                            end
                            else if (searchRow[r] > 0) begin
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == (searchRow[r] - 1)) begin
                                        searchResultValid[r] <= FALSE;
                                        dInvRule[1]++;
                                    end
                                end
                            end
                            if (searchMissWriteDetected[r] && !searchResultHit[r]) begin
                                searchResultValid[r] <= FALSE;
                                dInvRule[2]++;
                            end
                        end
                        else begin
                            searchRow[r] <= searchRow[r] + 1;
                        end
                    end
                    SEARCH_DONE: begin
                        if (!lastRowChecked[r]) begin
                            lastRowChecked[r] <= TRUE;
                            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                if (tagArrayDataOutTmp[w][searchArrayPort[r]] == searchReqTag[r] &&
                                    tagArrayValidOutTmp[w][searchArrayPort[r]] &&
                                    !searchResultHit[r]) begin
                                    searchResultHit[r] <= TRUE;
                                    searchHitWay[r] <= w[DCACHE_WAY_BIT_NUM-1:0];
                                    searchHitRow[r] <= DCacheIndexPath'(DCACHE_FA_ROW_NUM - 1);
                                end
                            end
                            if (!searchResultHit[r]) begin
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == DCacheIndexPath'(DCACHE_FA_ROW_NUM - 1)) begin
                                        searchResultValid[r] <= FALSE;
                                        dInvRule[3]++;
                                    end
                                end
                            end
                            else begin
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == searchHitRow[r] &&
                                        muxInReg[p].evictWay == searchHitWay[r]) begin
                                        searchResultValid[r] <= FALSE;
                                        dInvRule[4]++;
                                    end
                                end
                            end
                        end
                        else begin
                            if (searchResultHit[r]) begin
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == searchHitRow[r] &&
                                        muxInReg[p].evictWay == searchHitWay[r]) begin
                                        searchResultValid[r] <= FALSE;
                                        dInvRule[5]++;
                                    end
                                end
                            end
                        end
                        if (DCACHE_FA_ROW_NUM > 1) begin
                            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                    muxInReg[p].tagDataIn == searchReqTag[r])
                                    searchMissWriteDetected[r] <= TRUE;
                            end
                            if (searchMissWriteDetected[r] && !searchResultHit[r]) begin
                                searchResultValid[r] <= FALSE;
                                dInvRule[6]++;
                            end
                        end

                        if (currentReqValid[r]) begin
                            if (searchPortConflict[r]) begin
                                searchState[r] <= SEARCH_IDLE;
                            end
                            else if (DCACHE_FA_ROW_NUM > 1 && muxMshrNeedsCachePort) begin
                                staleCounter[r] <= '0;
                            end
                            else if (DCACHE_FA_ROW_NUM > 1 &&
                                     searchReqTag[r] != capturedReqTag[r]) begin
                                if (r >= DCACHE_LSU_READ_PORT_NUM) begin
                                    // Store port: restart immediately for the
                                    // new tag. Stores commit in order, so the
                                    // mismatched original tag can never be
                                    // requested again — camping for it (the
                                    // load-port policy below) wasted ~40
                                    // store-port cycles per tag alternation
                                    // (126k replay passes in the steady
                                    // kernel; see Investigation 7).
                                    // capturedReqTag is genuine here: this
                                    // branch requires currentReqValid, i.e. a
                                    // granted request at TAG stage.
                                    searchState[r] <= SEARCH_ACTIVE;
                                    searchRow[r] <= '0;
                                    searchReqTag[r] <= capturedReqTag[r];
                                    searchResultHit[r] <= FALSE;
                                    searchResultValid[r] <= FALSE;
                                    searchMissWriteDetected[r] <= FALSE;
                                    lastRowChecked[r] <= FALSE;
                                    searchHitWay[r] <= '0;
                                    searchHitRow[r] <= '0;
                                    staleCounter[r] <= '0;
                                    searchArrayPort[r] <= capturedArrayPort[r];
                                end
                                else begin
                                    // Load port: stay in DONE so the original
                                    // load's replay can still be served —
                                    // restarting here livelocks alternating
                                    // loads. STALE_TIMEOUT bounds the wait.
                                    staleCounter[r] <= staleCounter[r] + 1;
                                    if (staleCounter[r] >= STALE_TIMEOUT)
                                        searchState[r] <= SEARCH_IDLE;
                                end
                            end
                            else begin
                                if (DCACHE_FA_ROW_NUM <= 1 || lastRowChecked[r]) begin
                                    searchState[r] <= SEARCH_ACTIVE;
                                    searchRow[r] <= '0;
                                    searchReqTag[r] <= capturedReqTag[r];
                                    searchResultHit[r] <= FALSE;
                                    searchResultValid[r] <= FALSE;
                                    searchMissWriteDetected[r] <= FALSE;
                                    lastRowChecked[r] <= FALSE;
                                    searchHitWay[r] <= '0;
                                    searchHitRow[r] <= '0;
                                    staleCounter[r] <= '0;
                                    searchArrayPort[r] <= capturedArrayPort[r];
                                end
                            end
                        end
                        else begin
                            staleCounter[r] <= staleCounter[r] + 1;
                            if (staleCounter[r] >= STALE_TIMEOUT)
                                searchState[r] <= SEARCH_IDLE;
                        end
                    end
                    default: searchState[r] <= SEARCH_IDLE;
                endcase
            end
        end

        for (int k = 0; k < 7; k++) begin
            if (port.rst)
                statInvRule[k] <= '0;
            else
                statInvRule[k] <= statInvRule[k] + dInvRule[k];
        end

        // FA perf counters (only when activeFA)
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            if (port.rst)
                prevGrantTagStg[p] <= FALSE;
            else
                prevGrantTagStg[p] <= portInRegGrantTagStg[p];
        end
        if (port.rst) begin
            realLoadHitCount <= '0; realLoadMissCount <= '0;
            realStoreHitCount <= '0; realStoreMissCount <= '0;
            uniqueLoadHitCount <= '0; uniqueLoadMissCount <= '0;
            uniqueStoreHitCount <= '0; uniqueStoreMissCount <= '0;
        end
        else if (port.activeFA) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegGrantTagStg[p] && !prevGrantTagStg[p]) begin
                    if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
                        if ((searchState[portInRegTagStg[p]] != SEARCH_DONE) || mshrConflict[p]) begin
                            // replay — don't count
                        end
                        else if (portInRegTagStg[p] < DCACHE_LSU_READ_PORT_NUM) begin
                            if (searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]])
                                realLoadHitCount <= realLoadHitCount + 1;
                            else
                                realLoadMissCount <= realLoadMissCount + 1;
                            uniqueLoadHitCount <= uniqueLoadHitCount +
                                ((searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]]) ? 1 : 0);
                            uniqueLoadMissCount <= uniqueLoadMissCount +
                                ((searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]]) ? 0 : 1);
                        end
                        else if (portInRegTagStg[p] == DCACHE_LSU_WRITE_PORT_BEGIN) begin
                            if (searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]])
                                realStoreHitCount <= realStoreHitCount + 1;
                            else
                                realStoreMissCount <= realStoreMissCount + 1;
                            uniqueStoreHitCount <= uniqueStoreHitCount +
                                ((searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]]) ? 1 : 0);
                            uniqueStoreMissCount <= uniqueStoreMissCount +
                                ((searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]]) ? 0 : 1);
                        end
                    end
                end
            end
        end
    end


    always_comb begin

        // Merge inputs
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++)
            muxIn[r] = port.lsuMuxIn[r];
        for (int r = 0; r < MSHR_NUM; r++)
            muxIn[r + DCACHE_LSU_PORT_NUM] = port.mshrCacheMuxIn[r];

        for (int r = 0; r < MSHR_NUM; r++)
            portMSHRData[r] = port.mshrData[r];

        // FA: detect MSHR needing cache port
        muxMshrNeedsCachePort = FALSE;
        if (port.activeFA) begin
            for (int m = 0; m < MSHR_NUM; m++)
                if (port.mshrCacheReq[m]) muxMshrNeedsCachePort = TRUE;
        end

        // --- ADDR stage: tag array inputs ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            portIn = port.cacheArrayInSel[p];
            port.tagArrayWE[p]       = muxIn[ portIn ].tagWE;
            port.tagArrayWriteWay[p] = muxIn[ portIn ].evictWay;
            port.tagArrayIndexIn[p]  = muxIn[ portIn ].indexIn;
            port.tagArrayDataIn[p]   = muxIn[ portIn ].tagDataIn;
            port.tagArrayValidIn[p]  = muxIn[ portIn ].tagValidIn;
        end

        // --- FA search: capture request tag and array port ---
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            capturedReqTag[r] = '0;
            capturedArrayPort[r] = '0;
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                    capturedReqTag[r] = muxInReg[p].tagDataIn;
                    capturedArrayPort[r] = p[DCACHE_ARRAY_PORT_NUM_BIT_WIDTH-1:0];
                end
            end
            if (port.activeFA && r >= DCACHE_LSU_READ_PORT_NUM &&
                port.lsuCacheReq[r] && searchState[r] == SEARCH_IDLE) begin
                capturedReqTag[r] = muxIn[r].tagDataIn;
                capturedArrayPort[r] = r[DCACHE_ARRAY_PORT_NUM_BIT_WIDTH-1:0];
            end

            searchPortConflict[r] = FALSE;
            if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
                for (int other = 0; other < DCACHE_LSU_PORT_NUM; other++) begin
                    if (other != r &&
                        searchState[other] != SEARCH_IDLE &&
                        searchArrayPort[other] == capturedArrayPort[r])
                        searchPortConflict[r] = TRUE;
                end
            end
        end

        // FA search: port locking and tag array override
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++)
            searchPortBusy[p] = FALSE;
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                if (searchState[r] == SEARCH_ACTIVE)
                    searchPortBusy[searchArrayPort[r]] = TRUE;
            end
        end
        port.searchPortBusy = searchPortBusy;

        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (searchPortBusy[p]) begin
                    for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                        if (searchState[r] == SEARCH_ACTIVE && searchArrayPort[r] == p) begin
                            port.tagArrayIndexIn[p] = searchRow[r];
                            port.tagArrayWE[p] = FALSE;
                        end
                    end
                end
            end
        end

        // --- TAG stage: hit/miss detection ---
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

        // FA search state detection
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            currentReqValid[r] = FALSE;
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegTagStg[p] == r && portInRegGrantTagStg[p])
                    currentReqValid[r] = TRUE;
            end
            if (port.activeFA && r >= DCACHE_LSU_READ_PORT_NUM &&
                port.lsuCacheReq[r] && searchState[r] == SEARCH_IDLE)
                currentReqOrPending[r] = TRUE;
            else
                currentReqOrPending[r] = currentReqValid[r];

            port.pendingSearchActive[r] = port.activeFA &&
                (searchState[r] != SEARCH_DONE);
        end

        // Combinational searchMissWriteDetected
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            searchMissWriteDetectedComb[r] = searchMissWriteDetected[r];
            if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                        muxInReg[p].tagDataIn == searchReqTag[r])
                        searchMissWriteDetectedComb[r] = TRUE;
                end
            end
        end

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
            else if (searchState[r] == SEARCH_DONE) begin
                if (DCACHE_FA_ROW_NUM > 1) begin
                    if (searchReqTag[r] == capturedReqTag[r]) begin
                        if (searchResultHit[r] && searchResultValid[r] &&
                            (r >= DCACHE_LSU_READ_PORT_NUM ||
                             !mshrAddrHit[portOutRegTagStg[r]] ||
                             mshrReadHit[portOutRegTagStg[r]])) begin
                            muxTagOut[r].tagHit = TRUE;
                            muxTagOut[r].mshrConflict = FALSE;
                        end
                        else if (searchResultHit[r] && searchResultValid[r]) begin
                            muxTagOut[r].tagHit = FALSE;
                            muxTagOut[r].mshrConflict = TRUE;
                        end
                        else if (!searchResultHit[r] && searchResultValid[r] &&
                                 !mshrAddrHit[portOutRegTagStg[r]] &&
                                 !mshrConflict[portOutRegTagStg[r]] &&
                                 !searchMissWriteDetectedComb[r] &&
                                 lastRowChecked[r]) begin
                            muxTagOut[r].tagHit = FALSE;
                            muxTagOut[r].mshrConflict = FALSE;
                        end
                        else begin
                            muxTagOut[r].tagHit = FALSE;
                            muxTagOut[r].mshrConflict = TRUE;
                        end
                    end
                    else begin
                        muxTagOut[r].tagHit = FALSE;
                        muxTagOut[r].mshrConflict = TRUE;
                    end
                end
                else begin
                    // Single-row FA: pass through live result
                    muxTagOut[r].tagHit = repIsHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrConflict = mshrConflict[portOutRegTagStg[r]];
                end
                muxTagOut[r].mshrReadHit = mshrReadHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrAddrHit = mshrAddrHit[portOutRegTagStg[r]];
                muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[portOutRegTagStg[r]];
                muxTagOut[r].mshrReadData = mshrReadData[portOutRegTagStg[r]];
            end
            else begin
                // FA BLOCK: IDLE or ACTIVE — force replay
                muxTagOut[r].tagHit = FALSE;
                muxTagOut[r].mshrConflict = TRUE;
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

        // --- TAG stage: data array inputs ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            port.dataArrayDataIn[p]    = muxInReg[p].dataDataIn;
            port.dataArrayDirtyIn[p]   = muxInReg[p].dataDirtyIn;
            port.dataArrayWriteWay[p]  = muxInReg[p].tagWE ? muxInReg[p].evictWay : repHitWay[p];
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

        // FA multi-row: data array override on search hit
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (searchState[r] == SEARCH_DONE && currentReqValid[r] &&
                        searchResultHit[r] && searchResultValid[r] &&
                        (searchReqTag[r] == capturedReqTag[r]) &&
                        (r >= DCACHE_LSU_READ_PORT_NUM || !mshrAddrHit[p] || mshrReadHit[p]) &&
                        portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                        port.dataArrayIndexIn[p] = searchHitRow[r];
                        port.dataArrayReadWay[p] = searchHitWay[r];
                        port.dataArrayWriteWay[p] = searchHitWay[r];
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
                if (muxInReg[p].tagWE) begin
                    port.replArrayWE[p] = TRUE;
                    port.replArrayDataIn[p] = muxInReg[p].evictWay;
                end
                else if (muxInReg[p].isVictimEviction) begin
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

        // FA multi-row: LRU override on search hit
        if (port.activeFA && DCACHE_FA_ROW_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (searchState[r] == SEARCH_DONE && currentReqValid[r] &&
                        searchResultHit[r] && searchResultValid[r] &&
                        (searchReqTag[r] == capturedReqTag[r]) &&
                        (r >= DCACHE_LSU_READ_PORT_NUM || !mshrAddrHit[p] || mshrReadHit[p]) &&
                        portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                        port.replArrayWE[p] = TRUE;
                        port.replArrayIndexIn[p] = searchHitRow[r];
                        port.replArrayDataIn[p] = searchHitWay[r];
                    end
                end
            end
        end

        // --- DATA stage: data array outputs ---
        dataArrayDataOutTmp = port.dataArrayDataOut;
        dataArrayDirtyOutTmp = port.dataArrayDirtyOut;
        replArrayDataOutTmp = port.replArrayDataOut;
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            muxDataOut[r].dataDataOut = dataArrayDataOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].dataDirtyOut = dataArrayDirtyOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].replDataOut = replArrayDataOutTmp[ portOutRegDataStg[r] ];
        end

        // Export FA perf counters
        port.realLoadHitCount = realLoadHitCount;
        port.realLoadMissCount = realLoadMissCount;
        port.realStoreHitCount = realStoreHitCount;
        port.realStoreMissCount = realStoreMissCount;
        port.uniqueLoadHitCount = uniqueLoadHitCount;
        port.uniqueLoadMissCount = uniqueLoadMissCount;
        port.uniqueStoreHitCount = uniqueStoreHitCount;
        port.uniqueStoreMissCount = uniqueStoreMissCount;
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
                if (port.activeFA && DCACHE_FA_ROW_NUM > 1 &&
                    searchState[r] == SEARCH_DONE && currentReqValid[r] &&
                    searchResultHit[r] && searchResultValid[r] &&
                    (searchReqTag[r] == capturedReqTag[r]) &&
                    (!mshrAddrHit[p] || mshrReadHit[p]) &&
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

        // (3) FA search scan: tag read on the locked port vs tag writes on
        // the other port (a corrupted compare can cause false hit/miss)
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            if (port.activeFA && DCACHE_FA_ROW_NUM > 1 && searchState[r] == SEARCH_ACTIVE) begin
                for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                    if (q != searchArrayPort[r] && port.tagArrayWE[q] &&
                        port.tagArrayIndexIn[q] == port.tagArrayIndexIn[searchArrayPort[r]])
                        $display("[FA-SEARCH-TAG-COLLISION @%0t] searchLsuPort=%0d row=%0h writerPort=%0d writerMux=%0d",
                            $time, r, port.tagArrayIndexIn[searchArrayPort[r]], q, portInRegTagStg[q]);
                end
            end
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
                         muxIn[port.cacheArrayInSel[p]].isFlushReq) &&
                        !muxIn[port.cacheArrayInSel[p]].tagWE;
                    if (isVictimReadAddr) begin
                        w1 = FALSE;
                        for (int q = 0; q < DCACHE_ARRAY_PORT_NUM; q++) begin
                            if (q != p && port.tagArrayWE[q] &&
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
    DataPath statServedLoadHit, statServedStoreHit;
    DataPath statLoadMissAlloc, statStoreMissAlloc;
    DataPath statLoadReplayPass, statStoreReplayPass;
    DataPath statLoadBypassReady;      // granted loads with MSHR data ready
    DataPath statSearchStarted;        // IDLE/DONE -> ACTIVE transitions
    DataPath statSearchAbandoned;      // DONE -> IDLE (stale timeout or port conflict)
    DataPath statMuxGuardReplay;       // load replays forced by the same-index write guard
    DataPath statCyclesFA;             // cycles with activeFA
    DataPath statCyclesSearchActive;   // FA cycles with any search in ACTIVE

    // Replay-pass cause breakdown (FA mode; index [0]=load, [1]=store class)
    DataPath statReplayBlock[2];       // search not DONE yet
    DataPath statReplayMismatch[2];    // DONE, but for a different tag
    DataPath statReplayInvalid[2];     // DONE, tag matches, result miss/invalid
    DataPath statReplayMSHRWait[2];    // DONE hit, waiting on own MSHR data
    DataPath statReplaySA[2];          // SA-mode mshrConflict passthrough

    SearchState searchStatePrev[DCACHE_LSU_PORT_NUM];

    always_ff @(posedge port.clk) begin
        int dLoadHit, dStoreHit, dLoadMiss, dStoreMiss;
        int dLoadReplay, dStoreReplay, dBypass, dGuard;
        int dStarted, dAbandoned;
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
            statSearchAbandoned <= '0;
            statMuxGuardReplay <= '0;
            statCyclesFA <= '0;
            statCyclesSearchActive <= '0;
            for (int c = 0; c < 2; c++) begin
                statReplayBlock[c] <= '0;
                statReplayMismatch[c] <= '0;
                statReplayInvalid[c] <= '0;
                statReplayMSHRWait[c] <= '0;
                statReplaySA[c] <= '0;
            end
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++)
                searchStatePrev[i] <= SEARCH_IDLE;
        end
        else begin
            dLoadHit = 0; dStoreHit = 0; dLoadMiss = 0; dStoreMiss = 0;
            dLoadReplay = 0; dStoreReplay = 0; dBypass = 0; dGuard = 0;
            dStarted = 0; dAbandoned = 0;

            // Disposition of every granted LSU pass
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegGrantTagStg[p] && portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
                    r = portInRegTagStg[p];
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
                        else if (searchState[r] != SEARCH_DONE)
                            statReplayBlock[cls] <= statReplayBlock[cls] + 1;
                        else if (searchReqTag[r] != capturedReqTag[r])
                            statReplayMismatch[cls] <= statReplayMismatch[cls] + 1;
                        else if (searchResultHit[r] && searchResultValid[r])
                            statReplayMSHRWait[cls] <= statReplayMSHRWait[cls] + 1;
                        else
                            statReplayInvalid[cls] <= statReplayInvalid[cls] + 1;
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

            // Search FSM transitions (observed, not intrusive)
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                if (searchStatePrev[i] != SEARCH_ACTIVE && searchState[i] == SEARCH_ACTIVE)
                    dStarted++;
                if (searchStatePrev[i] == SEARCH_DONE && searchState[i] == SEARCH_IDLE)
                    dAbandoned++;
                searchStatePrev[i] <= searchState[i];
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
            statSearchAbandoned <= statSearchAbandoned + dAbandoned;

            if (port.activeFA) begin
                statCyclesFA <= statCyclesFA + 1;
                for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                    if (searchState[i] == SEARCH_ACTIVE) begin
                        statCyclesSearchActive <= statCyclesSearchActive + 1;
                        break;
                    end
                end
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
            $display("Searches started: %0d, abandoned from DONE (stale/conflict): %0d",
                statSearchStarted, statSearchAbandoned);
            $display("Replay causes  load : block %0d, mismatch %0d, invalid %0d, mshrWait %0d",
                statReplayBlock[0], statReplayMismatch[0],
                statReplayInvalid[0], statReplayMSHRWait[0]);
            $display("Replay causes  store: block %0d, mismatch %0d, invalid %0d, mshrWait %0d",
                statReplayBlock[1], statReplayMismatch[1],
                statReplayInvalid[1], statReplayMSHRWait[1]);
            $display("Invalidation rules R0..R6: %0d %0d %0d %0d %0d %0d %0d",
                statInvRule[0], statInvRule[1], statInvRule[2], statInvRule[3],
                statInvRule[4], statInvRule[5], statInvRule[6]);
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

            port.mshrMemReq[i] = FALSE;
            port.mshrMemMuxIn[i].data = mshr[i].line;
            port.mshrMemMuxIn[i].we = FALSE;
            port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;

            mshrFlushComplete[i] = FALSE;
            mergedLine[i] = '0;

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
                        nextMSHR[i].canBeInvalid = FALSE;
                        nextMSHR[i].isAllocatorLoadFlushed = FALSE;
                        nextMSHR[i].isAllocatedByStore = portIsAllocatedByStore[i];
                        nextMSHR[i].isUncachable = port.isUncachable[i];
                        if (port.activeFA) begin
                            nextMSHR[i].evictWay = FaEntryToWay(port.globalLRU_EvictEntry);
                            nextMSHR[i].evictRow = FaEntryToRow(port.globalLRU_EvictEntry);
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
                        if (port.activeFA)
                            nextMSHR[i].victimAddr =
                                HybFA_BuildFullAddr(
                                    mshr[i].flushIndex,
                                    port.mshrCacheMuxTagOut[i].tagDataOut[mshr[i].flushWay]);
                        else
                            nextMSHR[i].victimAddr =
                                HybSA_BuildFullAddr(
                                    mshr[i].flushIndex,
                                    port.mshrCacheMuxTagOut[i].tagDataOut[mshr[i].flushWay]);
                        nextMSHR[i].victimValid = TRUE;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA;
                    end
                    else begin
                        nextMSHR[i].victimValid = FALSE;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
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
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
                    end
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
                    // Always iterate all ways × all rows for complete flush.
                    // This ensures all valid bits are cleared during mode
                    // switches (SA flush with way-0-only would leave stale
                    // entries in ways 1-7 visible to FA mode).
                    if (mshr[i].flushWay == DCACHE_WAY_NUM - 1) begin
                        nextMSHR[i].flushWay = '0;
                        if (&(mshr[i].flushIndex)) begin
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
                    if (TRUE) begin
                        nextMSHR[i].victimValid = FALSE;
                        port.mshrMemReq[i] = TRUE;
                        port.mshrMemMuxIn[i].we = FALSE;
                        port.mshrMemMuxIn[i].addr = HybToLineAddrFromFullAddr(mshr[i].newAddr);
                        if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                            nextMSHR[i].memSerial = port.mshrMemMuxOut[i].serial;
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                        end
                        else
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    end
                end

                MSHR_PHASE_MISS_READ_MEM_RECEIVE: begin
                    if (!(port.memAccessResult.valid &&
                          mshr[i].memSerial == port.memAccessResult.serial))
                        nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                    else begin
                        nextMSHR[i].line = port.memAccessResult.data;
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

    logic activeFA;
    logic pendingFA;
    HybSwitchPhase switchPhase;
    logic prevFA_Mode;

    // Internal interface for shared arrays
    HybDCacheIF hybPort(lsu.clk, lsu.rst, lsu.rstStart);
    assign hybPort.activeFA = activeFA;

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
            if (!missReq[i] || mshrConflict[i])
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

    // =========================================================================
    // Switch FSM
    // =========================================================================
    // Detect mode change from CSR


    always_ff @(posedge lsu.clk) begin
        if (lsu.rst) begin
            activeFA <= FALSE;
            pendingFA <= FALSE;
            switchPhase <= HYB_NORMAL;
            prevFA_Mode <= FALSE;
        end
        else begin
            prevFA_Mode <= cacheSystem.dcacheFA_Mode;
            case (switchPhase)
                HYB_NORMAL: begin
                    if (cacheSystem.dcacheFA_Mode != prevFA_Mode) begin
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

`endif // RSD_USE_HYB_DCACHE

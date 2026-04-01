// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Hybrid Data Cache — shared arrays, SA+FA controller mux
//

`include "BasicMacros.sv"

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
import MemoryMapTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;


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
`ifdef RSD_USE_HYB_DCACHE
    FaDCacheGlobalLRU_StatePath globalLRU_State;
    FaDCacheEntryPath globalEvictEntry;
    logic [FADCACHE_TOTAL_ENTRIES-1:0] tagValidBitmap;
    DCacheWayPath faReplResult[DCACHE_ARRAY_PORT_NUM];
`endif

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

`ifdef RSD_USE_HYB_DCACHE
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
`endif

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
                .ENTRY_BIT_SIZE( 1 )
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
                .ENTRY_BIT_SIZE( 1 )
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
`ifdef RSD_USE_HYB_DCACHE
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
`endif

        // --- Select active LRU result ---
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
`ifdef RSD_USE_HYB_DCACHE
            replArrayResult[p] = port.activeFA ? faReplResult[p] : saReplResult[p];
`else
            replArrayResult[p] = saReplResult[p];
`endif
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


`ifdef RSD_USE_HYB_DCACHE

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
// HybDCache top module (Phase 3, isolated controllers)
//
// Strategy: SA and FA controller logic are written inline within this
// module. The FA controller uses DCACHE_FA_ROW_NUM for search/addressing
// instead of DCACHE_INDEX_NUM. The shared HybDCacheArray provides the
// physical SRAM arrays.
//
// This is a work-in-progress. The SA controller path is implemented
// first, with the FA controller path to follow.
// =========================================================================

module HybDCache(
    LoadStoreUnitIF.DCache lsu,
    CacheSystemIF.DCache cacheSystem,
    ControllerIF.DCache ctrl,
    RecoveryManagerIF.DCacheMissHandler recovery
);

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

    // Internal interface for shared arrays
    HybDCacheIF hybPort(lsu.clk, lsu.rst, lsu.rstStart);
    assign hybPort.activeFA = activeFA;

    // Shared array
    HybDCacheArray array(hybPort);

    // Shared sub-modules (identical logic for SA and FA)
    HybCacheController controller(hybPort);
    HybMemoryReqPortArbiter memArbiter(hybPort);
    HybMemoryReqPortMultiplexer memMux(hybPort);

    // TODO: Phase 3 implementation
    // The following shared and per-controller modules need to be implemented
    // as isolated logic within this module (or as sub-modules accepting
    // HybDCacheIF modports):
    //
    // SHARED (identical for SA/FA):
    //   - Cache controller (flush FSM) — 81 lines from DCacheController
    //   - Memory req arbiter — 34 lines from DCacheMemoryReqPortArbiter
    //   - Memory req multiplexer — 19 lines from DCacheMemoryReqPortMultiplexer
    //
    // SA CONTROLLER PATH:
    //   - SA arbiter — 68 lines from DCacheArrayPortArbiter
    //   - SA multiplexer — 248 lines from DCacheArrayPortMultiplexer
    //   - SA miss handler — 615 lines from DCacheMissHandler
    //   - SA top-level wiring — 414 lines from DCache top module
    //
    // FA CONTROLLER PATH:
    //   - FA arbiter — 68 lines from FaDCacheArrayPortArbiter
    //   - FA multiplexer+search — ~600 lines from FaDCacheArrayPortMultiplexer
    //   - FA miss handler — 705 lines from FaDCacheMissHandler
    //   - FA top-level wiring — ~450 lines from FaDCache top module
    //
    // The FA controller uses DCACHE_FA_ROW_NUM instead of DCACHE_INDEX_NUM
    // for search row count, addressing, and flush iteration.
    //
    // This is a significant implementation task (~2500 lines).
    // For now, the module compiles but is non-functional.

    // =========================================================================
    // Switch FSM
    // =========================================================================
    always_ff @(posedge lsu.clk) begin
        if (lsu.rst) begin
            activeFA <= FALSE;
            pendingFA <= FALSE;
            switchPhase <= HYB_NORMAL;
        end
        else begin
            case (switchPhase)
                HYB_NORMAL: begin
                    if (cacheSystem.dcacheFA_ModeChanged) begin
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

    // fadcacheSearchDone — not applicable to HybDCache (managed internally)
    always_comb begin
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++)
            lsu.fadcacheSearchDone[r] = TRUE;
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


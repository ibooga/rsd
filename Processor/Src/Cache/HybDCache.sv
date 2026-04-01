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
//
// --- HybDCache top module ---
//
// Instantiates both SA and FA controller paths on separate internal interfaces,
// a shared array on HybDCacheIF, and muxes signals based on activeFA.
//
// Strategy B: combined always_comb with mode-dependent address functions.
// The sub-modules (arbiter, multiplexer, miss handler) are from existing
// DCache/FaDCache code, connected through DCacheIF/FaDCacheIF respectively.
//

// Address splitting helpers — select SA or FA based on mode
function automatic DCacheIndexPath HybToIndexPartFromFullAddr(
    input PhyAddrPath addr, input logic faMode
);
    if (faMode)
        return FaToIndexPartFromFullAddr(addr);
    else
        return ToIndexPartFromFullAddr(addr);
endfunction

function automatic DCacheTagPath HybToTagPartFromFullAddr(
    input PhyAddrPath addr, input logic faMode
);
    if (faMode)
        return FaToTagPartFromFullAddr(addr);
    else begin
        // SA tag is narrower — zero-extend to FA tag width
        automatic DCacheTagPath tag;
        tag = '0;
        tag[DCACHE_SA_TAG_BIT_WIDTH-1:0] = addr[PHY_ADDR_WIDTH-1 : PHY_ADDR_WIDTH-DCACHE_SA_TAG_BIT_WIDTH];
        return tag;
    end
endfunction

module HybDCache(
    LoadStoreUnitIF.DCache lsu,
    CacheSystemIF.DCache cacheSystem,
    ControllerIF.DCache ctrl,
    RecoveryManagerIF.DCacheMissHandler recovery
);

    // =========================================================================
    // Switch controller — flush → swap → resume
    // =========================================================================
    typedef enum logic [1:0] {
        HYB_NORMAL,       // Normal operation, activeFA selects controller
        HYB_FLUSH_WAIT,   // Mode change requested, waiting for flush to start
        HYB_FLUSH_ACTIVE, // Flush in progress
        HYB_SWAP          // Flush complete, toggle mode and resume
    } HybSwitchPhase;

    logic activeFA;           // 0 = SA, 1 = FA
    logic pendingFA;          // Target mode after switch completes
    HybSwitchPhase switchPhase;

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
                        // CSR write detected — begin switch sequence
                        pendingFA <= cacheSystem.dcacheFA_Mode;
                        switchPhase <= HYB_FLUSH_WAIT;
                    end
                end
                HYB_FLUSH_WAIT: begin
                    // The CacheFlushManager picks up dcacheFA_ModeChanged
                    // and drives dcFlushReq to the active controller.
                    // Wait for the controller to accept it (dcFlushReqAck)
                    // and enter flushing mode.
                    if (activeFA ? faPort.dcFlushing : saPort.dcFlushing)
                        switchPhase <= HYB_FLUSH_ACTIVE;
                end
                HYB_FLUSH_ACTIVE: begin
                    // Wait for flush to complete
                    if (activeFA ? faPort.dcFlushComplete : saPort.dcFlushComplete)
                        switchPhase <= HYB_SWAP;
                end
                HYB_SWAP: begin
                    // Toggle mode and return to normal
                    activeFA <= pendingFA;
                    switchPhase <= HYB_NORMAL;
                end
                default: switchPhase <= HYB_NORMAL;
            endcase
        end
    end

    // =========================================================================
    // Internal interfaces
    // =========================================================================
    // SA controller's interface (connects to SA arbiter, mux, miss handler)
    DCacheIF saPort(lsu.clk, lsu.rst, lsu.rstStart);
    // FA controller's interface (connects to FA arbiter, mux, miss handler)
    FaDCacheIF faPort(lsu.clk, lsu.rst, lsu.rstStart);
    // Shared array interface
    HybDCacheIF hybPort(lsu.clk, lsu.rst, lsu.rstStart);

    // =========================================================================
    // Shared array
    // =========================================================================
    assign hybPort.activeFA = activeFA;
    HybDCacheArray array(hybPort);

    // =========================================================================
    // SA sub-modules (connected to saPort)
    // =========================================================================
    DCacheController saController(saPort);
    DCacheArrayPortArbiter saArbiter(saPort);
    DCacheArrayPortMultiplexer saMux(saPort);
    DCacheMemoryReqPortArbiter saMemArbiter(saPort);
    DCacheMemoryReqPortMultiplexer saMemMux(saPort);
    DCacheMissHandler saMissHandler(saPort, recovery);

    // =========================================================================
    // FA sub-modules (connected to faPort)
    // =========================================================================
    FaDCacheController faController(faPort);
    FaDCacheArrayPortArbiter faArbiter(faPort);
    FaDCacheArrayPortMultiplexer faMux(faPort);
    FaDCacheMemoryReqPortArbiter faMemArbiter(faPort);
    FaDCacheMemoryReqPortMultiplexer faMemMux(faPort);
    FaDCacheMissHandler faMissHandler(faPort, recovery);

    // =========================================================================
    // Bridge: active controller's interface ↔ shared array (HybDCacheIF)
    // =========================================================================
    // Array inputs: mux active controller's outputs → shared array inputs
    always_comb begin
        if (activeFA) begin
            // FA → shared array
            hybPort.tagArrayWE        = faPort.tagArrayWE;
            hybPort.tagArrayWriteWay  = faPort.tagArrayWriteWay;
            hybPort.tagArrayIndexIn   = faPort.tagArrayIndexIn;
            hybPort.tagArrayDataIn    = faPort.tagArrayDataIn;
            hybPort.tagArrayValidIn   = faPort.tagArrayValidIn;
            hybPort.dataArrayWE       = faPort.dataArrayWE;
            hybPort.dataArrayIndexIn  = faPort.dataArrayIndexIn;
            hybPort.dataArrayDataIn   = faPort.dataArrayDataIn;
            hybPort.dataArrayDirtyIn  = faPort.dataArrayDirtyIn;
            hybPort.dataArrayByteWE_In = faPort.dataArrayByteWE_In;
            hybPort.dataArrayWriteWay = faPort.dataArrayWriteWay;
            hybPort.dataArrayReadWay  = faPort.dataArrayReadWay;
            hybPort.dataArrayDoesReadEvictedWay = faPort.dataArrayDoesReadEvictedWay;
            hybPort.replArrayWE       = faPort.replArrayWE;
            hybPort.replArrayIndexIn  = faPort.replArrayIndexIn;
            hybPort.replArrayDataIn   = faPort.replArrayDataIn;
            hybPort.initMSHR          = faPort.initMSHR;
        end
        else begin
            // SA → shared array
            hybPort.tagArrayWE        = saPort.tagArrayWE;
            hybPort.tagArrayWriteWay  = saPort.tagArrayWriteWay;
            hybPort.tagArrayIndexIn   = saPort.tagArrayIndexIn;
            hybPort.tagArrayDataIn    = saPort.tagArrayDataIn;
            hybPort.tagArrayValidIn   = saPort.tagArrayValidIn;
            hybPort.dataArrayWE       = saPort.dataArrayWE;
            hybPort.dataArrayIndexIn  = saPort.dataArrayIndexIn;
            hybPort.dataArrayDataIn   = saPort.dataArrayDataIn;
            hybPort.dataArrayDirtyIn  = saPort.dataArrayDirtyIn;
            hybPort.dataArrayByteWE_In = saPort.dataArrayByteWE_In;
            hybPort.dataArrayWriteWay = saPort.dataArrayWriteWay;
            hybPort.dataArrayReadWay  = saPort.dataArrayReadWay;
            hybPort.dataArrayDoesReadEvictedWay = saPort.dataArrayDoesReadEvictedWay;
            hybPort.replArrayWE       = saPort.replArrayWE;
            hybPort.replArrayIndexIn  = saPort.replArrayIndexIn;
            hybPort.replArrayDataIn   = saPort.replArrayDataIn;
            hybPort.initMSHR          = saPort.initMSHR;
        end
    end

    // Array outputs: broadcast to both controllers (read-only, both can receive)
    always_comb begin
        // SA port reads array outputs
        saPort.tagArrayDataOut  = hybPort.tagArrayDataOut;
        saPort.tagArrayValidOut = hybPort.tagArrayValidOut;
        saPort.dataArrayDataOut = hybPort.dataArrayDataOut;
        saPort.dataArrayDirtyOut = hybPort.dataArrayDirtyOut;
        saPort.replArrayDataOut = hybPort.replArrayDataOut;

        // FA port reads array outputs
        faPort.tagArrayDataOut  = hybPort.tagArrayDataOut;
        faPort.tagArrayValidOut = hybPort.tagArrayValidOut;
        faPort.dataArrayDataOut = hybPort.dataArrayDataOut;
        faPort.dataArrayDirtyOut = hybPort.dataArrayDirtyOut;
        faPort.replArrayDataOut = hybPort.replArrayDataOut;
`ifdef RSD_USE_HYB_DCACHE
        faPort.globalLRU_EvictEntry = hybPort.globalLRU_EvictEntry;
`endif
    end

    // =========================================================================
    // Bridge: active controller ↔ LSU and memory interfaces
    // =========================================================================
    // This is the top-level wiring from DCache/FaDCache top modules.
    // Since both produce identical lsu.* assignments (Investigation 4),
    // we select the active controller's internal signals.

    logic hit[DCACHE_LSU_PORT_NUM];
    logic missReq[DCACHE_LSU_PORT_NUM];
    PhyAddrPath missAddr[DCACHE_LSU_PORT_NUM];
    logic missIsUncachable[DCACHE_LSU_PORT_NUM];
    ActiveListIndexPath missActiveListPtr[DCACHE_LSU_PORT_NUM];

    DCacheLinePath storedLineData;
    logic [DCACHE_LINE_BYTE_NUM-1:0] storedLineByteWE;

    // Pipeline registers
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

    // Select active port for reading
    // (macros to reduce repetition — activePort references)
    `define ACTIVE_PORT (activeFA ? faPort : saPort)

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

    always_ff @(posedge lsu.clk) begin
        if (lsu.rst) begin
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                dcReadReqReg[i] <= FALSE;
            end
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                lsuCacheGrtReg[i] <= FALSE;
            end
            dcWriteReqReg <= '0;
        end
        else begin
            lsuCacheGrtReg <= activeFA ? faPort.lsuCacheGrt : saPort.lsuCacheGrt;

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

    // --- LSU request wiring (address functions selected by mode) ---
    always_comb begin
        // Active controller's internal interface
        // (The inactive controller gets the same inputs but its outputs are ignored
        //  by the array mux above)

        // Load request → both interfaces (active one's outputs are used)
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            // SA port
            saPort.lsuCacheReq[(i+DCACHE_LSU_READ_PORT_BEGIN)] = lsu.dcReadReq[i];
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagWE = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].indexIn = ToIndexPartFromFullAddr(lsu.dcReadAddr[i]);
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagDataIn = HybToTagPartFromFullAddr(lsu.dcReadAddr[i], FALSE);
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagValidIn = TRUE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDataIn = '0;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataByteWE = '0;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE_OnTagHit = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDirtyIn = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].evictWay = '0;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isVictimEviction = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isFlushReq = FALSE;

            // FA port
            faPort.lsuCacheReq[(i+DCACHE_LSU_READ_PORT_BEGIN)] = lsu.dcReadReq[i];
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagWE = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].indexIn = FaToIndexPartFromFullAddr(lsu.dcReadAddr[i]);
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagDataIn = FaToTagPartFromFullAddr(lsu.dcReadAddr[i]);
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagValidIn = TRUE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDataIn = '0;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataByteWE = '0;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE_OnTagHit = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDirtyIn = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].evictWay = '0;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isVictimEviction = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isFlushReq = FALSE;
        end

        // Hit detection from active controller
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            if (activeFA) begin
                hit[i] = faPort.lsuMuxTagOut[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagHit &&
                         lsuCacheGrtReg[(i+DCACHE_LSU_READ_PORT_BEGIN)];
            end
            else begin
                hit[i] = saPort.lsuMuxTagOut[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagHit &&
                         lsuCacheGrtReg[(i+DCACHE_LSU_READ_PORT_BEGIN)];
            end
        end

        // Load data output
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            if (activeFA) begin
                lsu.dcReadData[i] = faPort.lsuMuxDataOut[i].dataDataOut;
            end
            else begin
                lsu.dcReadData[i] = saPort.lsuMuxDataOut[i].dataDataOut;
            end
            lsu.dcReadHit[i] = hit[i];
        end

        // Store request → both interfaces
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            storedLineData = lsu.dcWriteData;
            storedLineByteWE = lsu.dcWriteByteWE;

            // SA port
            saPort.lsuCacheReq[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = lsu.dcWriteReq;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagWE = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].indexIn = ToIndexPartFromFullAddr(lsu.dcWriteAddr);
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagDataIn = HybToTagPartFromFullAddr(lsu.dcWriteAddr, FALSE);
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagValidIn = TRUE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDataIn = storedLineData;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataByteWE = storedLineByteWE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE_OnTagHit = TRUE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDirtyIn = TRUE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].evictWay = '0;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isVictimEviction = FALSE;
            saPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isFlushReq = FALSE;

            // FA port
            faPort.lsuCacheReq[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = lsu.dcWriteReq;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagWE = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].indexIn = FaToIndexPartFromFullAddr(lsu.dcWriteAddr);
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagDataIn = FaToTagPartFromFullAddr(lsu.dcWriteAddr);
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagValidIn = TRUE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDataIn = storedLineData;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataByteWE = storedLineByteWE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE_OnTagHit = TRUE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDirtyIn = TRUE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].evictWay = '0;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isVictimEviction = FALSE;
            faPort.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isFlushReq = FALSE;

            if (activeFA)
                lsu.dcWriteReqAck = faPort.lsuCacheGrt[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
            else
                lsu.dcWriteReqAck = saPort.lsuCacheGrt[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
        end

        // Store hit detection
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            if (activeFA) begin
                hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] =
                    faPort.lsuMuxTagOut[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagHit &&
                    lsuCacheGrtReg[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
            end
            else begin
                hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] =
                    saPort.lsuMuxTagOut[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagHit &&
                    lsuCacheGrtReg[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
            end
            lsu.dcWriteHit = hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
        end
    end

    // --- Stored data → active controller ---
    always_comb begin
        saPort.storedLineData = storedLineData;
        saPort.storedLineByteWE = storedLineByteWE;
        faPort.storedLineData = storedLineData;
        faPort.storedLineByteWE = storedLineByteWE;
    end

    // --- Miss requests ---
    logic mshrConflict[DCACHE_LSU_PORT_NUM];
    logic portInitMSHR[MSHR_NUM];
    PhyAddrPath portInitMSHR_Addr[MSHR_NUM];
    ActiveListIndexPath portInitMSHR_ActiveListPtr[MSHR_NUM];
    logic portIsAllocatedByStore[MSHR_NUM];
    logic portIsUncachable[MSHR_NUM];

    always_comb begin
        // Miss detection
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            missReq[i] = !hit[i] &&
                !(activeFA ? faPort.lsuMuxTagOut[i].mshrConflict : saPort.lsuMuxTagOut[i].mshrConflict) &&
                dcReadReqReg[i] && lsuCacheGrtReg[i];
            missAddr[i] = dcReadAddrRegTagStg[i];
            missIsUncachable[i] = dcReadUncachableReg[i];
            missActiveListPtr[i] = dcReadActiveListPtrReg[i];
        end
        for (int i = DCACHE_LSU_WRITE_PORT_BEGIN; i < DCACHE_LSU_WRITE_PORT_NUM + DCACHE_LSU_READ_PORT_NUM; i++) begin
            missReq[i] = !hit[i] &&
                !(activeFA ? faPort.lsuMuxTagOut[i].mshrConflict : saPort.lsuMuxTagOut[i].mshrConflict) &&
                dcWriteReqReg && lsuCacheGrtReg[i];
            missAddr[i] = dcWriteAddrReg;
            missIsUncachable[i] = dcWriteUncachableReg;
            missActiveListPtr[i] = '0;
        end
    end

    always_comb begin
        // MSHR allocation
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsuLoadHasAllocatedMSHR[i] = FALSE;
            lsuLoadMSHRID[i] = '0;
        end
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsuStoreHasAllocatedMSHR[i] = FALSE;
            lsuStoreMSHRID[i] = '0;
        end

        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            if (activeFA) begin
                lsuMSHRAddrHit[i] = faPort.lsuMuxTagOut[i].mshrAddrHit;
                lsuMSHRAddrHitMSHRID[i] = faPort.lsuMuxTagOut[i].mshrAddrHitMSHRID;
                lsuMSHRReadHit[i] = faPort.lsuMuxTagOut[i].mshrReadHit;
                lsuMSHRReadData[i] = faPort.lsuMuxTagOut[i].mshrReadData;
            end
            else begin
                lsuMSHRAddrHit[i] = saPort.lsuMuxTagOut[i].mshrAddrHit;
                lsuMSHRAddrHitMSHRID[i] = saPort.lsuMuxTagOut[i].mshrAddrHitMSHRID;
                lsuMSHRReadHit[i] = saPort.lsuMuxTagOut[i].mshrReadHit;
                lsuMSHRReadData[i] = saPort.lsuMuxTagOut[i].mshrReadData;
            end
        end

        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            mshrConflict[i] = activeFA ? faPort.lsuMuxTagOut[i].mshrConflict
                                       : saPort.lsuMuxTagOut[i].mshrConflict;
        end

        // Address conflict check
        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            for (int m = 0; m < i; m++) begin
                if (missReq[m] &&
                    HybToIndexPartFromFullAddr(missAddr[i], activeFA) ==
                    HybToIndexPartFromFullAddr(missAddr[m], activeFA))
                    mshrConflict[i] = TRUE;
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
            if (!missReq[i] || mshrConflict[i]) continue;
            for (int m = 0; m < MSHR_NUM; m++) begin
                if (!(activeFA ? faPort.mshrValid[m] : saPort.mshrValid[m]) && !portInitMSHR[m]) begin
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

        // Drive active controller's MSHR init signals
        if (activeFA) begin
            for (int i = 0; i < MSHR_NUM; i++) begin
                faPort.initMSHR[i] = portInitMSHR[i];
                faPort.initMSHR_Addr[i] = portInitMSHR_Addr[i];
                faPort.initMSHR_ActiveListPtr[i] = portInitMSHR_ActiveListPtr[i];
                faPort.isAllocatedByStore[i] = portIsAllocatedByStore[i];
                faPort.isUncachable[i] = portIsUncachable[i];
                // Inactive SA
                saPort.initMSHR[i] = FALSE;
                saPort.initMSHR_Addr[i] = '0;
                saPort.initMSHR_ActiveListPtr[i] = '0;
                saPort.isAllocatedByStore[i] = FALSE;
                saPort.isUncachable[i] = FALSE;
            end
        end
        else begin
            for (int i = 0; i < MSHR_NUM; i++) begin
                saPort.initMSHR[i] = portInitMSHR[i];
                saPort.initMSHR_Addr[i] = portInitMSHR_Addr[i];
                saPort.initMSHR_ActiveListPtr[i] = portInitMSHR_ActiveListPtr[i];
                saPort.isAllocatedByStore[i] = portIsAllocatedByStore[i];
                saPort.isUncachable[i] = portIsUncachable[i];
                // Inactive FA
                faPort.initMSHR[i] = FALSE;
                faPort.initMSHR_Addr[i] = '0;
                faPort.initMSHR_ActiveListPtr[i] = '0;
                faPort.isAllocatedByStore[i] = FALSE;
                faPort.isUncachable[i] = FALSE;
            end
        end

        // Grant reg → active controller
        if (activeFA)
            faPort.lsuCacheGrtReg = lsuCacheGrtReg;
        else
            saPort.lsuCacheGrtReg = lsuCacheGrtReg;

        // LSU output signals
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.dcReadBusy[i] = mshrConflict[i];
            lsu.mshrAddrHit[i] = lsuMSHRAddrHit[i];
            lsu.mshrAddrHitMSHRID[i] = lsuMSHRAddrHitMSHRID[i];
            lsu.mshrReadHit[i] = lsuMSHRReadHit[i];
            lsu.mshrReadData[i] = lsuMSHRReadData[i];
            lsu.loadHasAllocatedMSHR[i] = lsuLoadHasAllocatedMSHR[i];
            lsu.loadMSHRID[i] = lsuLoadMSHRID[i];
        end
        lsu.dcWriteBusy = mshrConflict[DCACHE_LSU_WRITE_PORT_BEGIN];
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsu.storeHasAllocatedMSHR[i] = lsuStoreHasAllocatedMSHR[i];
            lsu.storeMSHRID[i] = lsuStoreMSHRID[i];
        end
    end

    // --- MSHR can-be-invalid ---
    always_comb begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            lsuMakeMSHRCanBeInvalidDirect[i] = lsu.makeMSHRCanBeInvalidDirect[i];
        end
        if (activeFA) begin
            for (int i = 0; i < MSHR_NUM; i++)
                faPort.mshrCanBeInvalidDirect[i] = lsuMakeMSHRCanBeInvalidDirect[i];
            for (int i = 0; i < MSHR_NUM; i++)
                saPort.mshrCanBeInvalidDirect[i] = FALSE;
        end
        else begin
            for (int i = 0; i < MSHR_NUM; i++)
                saPort.mshrCanBeInvalidDirect[i] = lsuMakeMSHRCanBeInvalidDirect[i];
            for (int i = 0; i < MSHR_NUM; i++)
                faPort.mshrCanBeInvalidDirect[i] = FALSE;
        end
    end

    // --- Memory interface (from active controller) ---
    always_comb begin
        if (activeFA) begin
            cacheSystem.dcMemAccessReq.valid = faPort.memValid;
            cacheSystem.dcMemAccessReq.we = faPort.memWE;
            cacheSystem.dcMemAccessReq.addr = faPort.memAddr;
            cacheSystem.dcMemAccessReq.data = faPort.memData;
            for (int i = 0; i < MSHR_NUM; i++) begin
                lsu.mshrPhase[i] = faPort.mshrPhase[i];
                lsu.mshrValid[i] = faPort.mshrValid[i];
            end
            faPort.memReqAck = cacheSystem.dcMemAccessReqAck.ack;
            faPort.memSerial = cacheSystem.dcMemAccessReqAck.serial;
            faPort.memAccessResult = cacheSystem.dcMemAccessResult;
            faPort.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
            faPort.memAccessResponse = cacheSystem.dcMemAccessResponse;
            // Inactive SA gets no acks
            saPort.memReqAck = FALSE;
            saPort.memSerial = '0;
            saPort.memAccessResult = '0;
            saPort.memWSerial = '0;
            saPort.memAccessResponse = '0;
        end
        else begin
            cacheSystem.dcMemAccessReq.valid = saPort.memValid;
            cacheSystem.dcMemAccessReq.we = saPort.memWE;
            cacheSystem.dcMemAccessReq.addr = saPort.memAddr;
            cacheSystem.dcMemAccessReq.data = saPort.memData;
            for (int i = 0; i < MSHR_NUM; i++) begin
                lsu.mshrPhase[i] = saPort.mshrPhase[i];
                lsu.mshrValid[i] = saPort.mshrValid[i];
            end
            saPort.memReqAck = cacheSystem.dcMemAccessReqAck.ack;
            saPort.memSerial = cacheSystem.dcMemAccessReqAck.serial;
            saPort.memAccessResult = cacheSystem.dcMemAccessResult;
            saPort.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
            saPort.memAccessResponse = cacheSystem.dcMemAccessResponse;
            // Inactive FA gets no acks
            faPort.memReqAck = FALSE;
            faPort.memSerial = '0;
            faPort.memAccessResult = '0;
            faPort.memWSerial = '0;
            faPort.memAccessResponse = '0;
        end

        // No search done signal for SA mode
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++)
            lsu.fadcacheSearchDone[r] = TRUE;
    end

    // --- CacheFlushManager (from active controller) ---
    always_comb begin
        if (activeFA) begin
            cacheSystem.dcFlushReqAck = faPort.dcFlushReqAck;
            cacheSystem.dcFlushComplete = faPort.dcFlushComplete;
            faPort.dcFlushReq = cacheSystem.dcFlushReq;
            faPort.flushComplete = cacheSystem.flushComplete;
            saPort.dcFlushReq = FALSE;
            saPort.flushComplete = FALSE;
        end
        else begin
            cacheSystem.dcFlushReqAck = saPort.dcFlushReqAck;
            cacheSystem.dcFlushComplete = saPort.dcFlushComplete;
            saPort.dcFlushReq = cacheSystem.dcFlushReq;
            saPort.flushComplete = cacheSystem.flushComplete;
            faPort.dcFlushReq = FALSE;
            faPort.flushComplete = FALSE;
        end
    end

endmodule : HybDCache
`endif // RSD_USE_HYB_DCACHE

// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Fully Associative Data Cache - Modular Architecture
//
// Features:
// - Sequential row search (Variable Latency)
// - Parallel way search within a row
// - Fully Associative mapping
// - Global Replacement (Round-Robin)
// - Internal Miss Handling (Hidden from Core as long latency Hit)
//
// Architecture:
// - FaDCacheController: Manages flush phases
// - FaDCacheSearchController: Handles sequential row search
// - FaDCacheMissHandler: Single MSHR lifecycle management
// - FaDCacheArray: Tag/Data/Dirty storage
//

`include "BasicMacros.sv"

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import FaCacheTypes::*;
import OpFormatTypes::*;
import MemoryMapTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;

//
// Array Module for Fully Associative Cache
// Uses BlockDualPortRAM (simple dual port) since we only need 1 read + 1 write port
//
module FaDCacheArray(
    input logic clk,
    input logic rst,

    input logic we [DCACHE_WAY_NUM],
    input FaDCacheRowPath index, // Which row to read/write
    input FaDCacheTagValidPath wdata [DCACHE_WAY_NUM],
    input DCacheLinePath wlinedata [DCACHE_WAY_NUM],
    input logic [DCACHE_LINE_BYTE_NUM-1:0] wbyte_en [DCACHE_WAY_NUM], // Byte enable for data
    input logic wdirty [DCACHE_WAY_NUM],

    output FaDCacheTagValidPath rdata [DCACHE_WAY_NUM],
    output DCacheLinePath rlinedata [DCACHE_WAY_NUM],
    output logic rdirty [DCACHE_WAY_NUM]
);

    DCacheIndexPath addr;
    assign addr = index;

    generate
        for (genvar way = 0; way < DCACHE_WAY_NUM; way++) begin : gen_way
            // Data Array (Split by bytes for byte enables)
            for (genvar i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin : gen_byte
                logic dataWE;
                assign dataWE = we[way] && wbyte_en[way][i];

                BlockDualPortRAM #(
                    .ENTRY_NUM( DCACHE_INDEX_NUM ),
                    .ENTRY_BIT_SIZE( 8 )
                ) dataArray (
                    .clk( clk ),
                    .we( dataWE ),
                    .wa( addr ),
                    .wv( wlinedata[way][i*8 +: 8] ),
                    .ra( addr ),
                    .rv( rlinedata[way][i*8 +: 8] )
                );
            end

            // Dirty Array
            BlockDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( 1 )
            ) dirtyArray (
                .clk( clk ),
                .we( we[way] ),
                .wa( addr ),
                .wv( wdirty[way] ),
                .ra( addr ),
                .rv( rdirty[way] )
            );

            // Tag Array (Wider Tag)
            BlockDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( $bits(FaDCacheTagValidPath) )
            ) tagArray (
                .clk( clk ),
                .we( we[way] ),
                .wa( addr ),
                .wv( wdata[way] ),
                .ra( addr ),
                .rv( rdata[way] )
            );
        end
    endgenerate

endmodule


module FaDCache(
    LoadStoreUnitIF.DCache lsu,
    CacheSystemIF.DCache cacheSystem,
    ControllerIF.DCache ctrl,
    RecoveryManagerIF.DCacheMissHandler recovery
);

    // ---------------------------------------------------------
    // Helper Functions
    // ---------------------------------------------------------

    // To a line address (index+tag) part from a full address.
    function automatic DCacheLineAddr ToLinePartFromFullAddr(input PhyAddrPath addr);
        return addr[PHY_ADDR_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
    endfunction

    // To a line address from a full address (zero out offset bits)
    function automatic PhyAddrPath ToLineAddrFromFullAddr(input PhyAddrPath addr);
        return {
            addr[PHY_ADDR_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH],
            { DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0} }
        };
    endfunction

    // Internal Signals
    logic clk, rst;
    assign clk = lsu.clk;
    assign rst = lsu.rst;

    // ---------------------------------------------------------
    // Parameters
    // ---------------------------------------------------------
    localparam TOTAL_LINES = DCACHE_INDEX_NUM * DCACHE_WAY_NUM;
    localparam TOTAL_LINES_BITS = (TOTAL_LINES > 1) ? $clog2(TOTAL_LINES) : 1;

    // ---------------------------------------------------------
    // Internal Interface
    // ---------------------------------------------------------
    FaDCacheIF port(clk, rst, lsu.rstStart);

    // ---------------------------------------------------------
    // Submodule Instantiation
    // ---------------------------------------------------------

    // Controller - manages flush phases
    logic dcFlushReqAck;
    logic dcFlushComplete;
    FaDCacheController controller(
        .port(port),
        .dcFlushReq(cacheSystem.dcFlushReq),
        .dcFlushReqAck(dcFlushReqAck),
        .dcFlushComplete(dcFlushComplete)
    );

    // Search Controller - handles sequential row search
    FaDCacheSearchController searchCtrl(.port(port));

    // Miss Handler - single MSHR lifecycle management
    FaDCacheMissHandler missHandler(
        .port(port),
        .cacheSystem(cacheSystem),
        .recovery(recovery)
    );

    // Array - tag/data/dirty storage
    FaDCacheArray array(
        .clk(clk),
        .rst(rst),
        .we(port.arrayWE),
        .index(port.arrayIndex),
        .wdata(port.arrayTagIn),
        .wlinedata(port.arrayDataIn),
        .wbyte_en(port.arrayByteWE),
        .wdirty(port.arrayDirtyIn),
        .rdata(port.arrayTagOut),
        .rlinedata(port.arrayDataOut),
        .rdirty(port.arrayDirtyOut)
    );

    // ---------------------------------------------------------
    // Global Eviction Pointer (Round-Robin)
    // ---------------------------------------------------------
    logic [TOTAL_LINES_BITS-1:0] globalEvictPtr;
    logic evictionOccurred;

    always_ff @(posedge clk) begin
        if (rst) begin
            globalEvictPtr <= '0;
        end
        else if (evictionOccurred) begin
            globalEvictPtr <= (globalEvictPtr == TOTAL_LINES - 1) ? '0 : globalEvictPtr + 1;
        end
    end

    assign port.globalEvictPtr = globalEvictPtr;

    // ---------------------------------------------------------
    // Request State Machine
    // ---------------------------------------------------------
    typedef enum logic [2:0] {
        REQ_IDLE,
        REQ_SEARCHING,
        REQ_HIT_PROCESSING,
        REQ_WAIT_MSHR,
        REQ_COMPLETE
    } ReqState;

    ReqState reqState, nextReqState;

    // Request buffering
    logic regReqValid;
    logic regReqIsWrite;
    PhyAddrPath regReqAddr;
    DCacheLinePath regReqStoreData;
    DCacheByteEnablePath regReqStoreByteWE;
    logic regReqUncachable;
    ActiveListIndexPath regReqActiveListPtr;

    // Pipeline registers for MSHR hit detection
    logic regMshrReadHit [LOAD_ISSUE_WIDTH];
    DCacheLinePath regMshrReadData [LOAD_ISSUE_WIDTH];
    logic regMshrAddrHit [LOAD_ISSUE_WIDTH];
    logic regLoadHasAllocatedMSHR [DCACHE_LSU_READ_PORT_NUM];
    logic regLoadIsNewMSHRAlloc [DCACHE_LSU_READ_PORT_NUM];

    // Hit detection
    logic hitDetected;
    FaDCacheRowPath hitRow;
    DCacheWayPath hitWay;
    DCacheLinePath hitData;  // Latched hit data

    // ---------------------------------------------------------
    // Sequential Logic
    // ---------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            reqState <= REQ_IDLE;
            regReqValid <= FALSE;
            regReqIsWrite <= FALSE;
            regReqAddr <= '0;
            regReqStoreData <= '0;
            regReqStoreByteWE <= '0;
            regReqUncachable <= FALSE;
            regReqActiveListPtr <= '0;

            for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
                regMshrReadHit[i] <= FALSE;
                regMshrReadData[i] <= '0;
                regMshrAddrHit[i] <= FALSE;
            end
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                regLoadHasAllocatedMSHR[i] <= FALSE;
                regLoadIsNewMSHRAlloc[i] <= FALSE;
            end

            hitDetected <= FALSE;
            hitRow <= '0;
            hitWay <= '0;
            hitData <= '0;
        end
        else begin
            reqState <= nextReqState;

            // Latch search results including hit data
            if (port.searchComplete) begin
                hitDetected <= port.searchHit;
                hitRow <= port.searchHitRow;
                hitWay <= port.searchHitWay;
                // Latch the data from the hit way - array data is valid this cycle
                if (port.searchHit) begin
                    hitData <= port.arrayDataOut[port.searchHitWay];
                end
            end

            // Latch request on new request
            if (reqState == REQ_IDLE && (lsu.dcReadReq[0] || lsu.dcWriteReq)) begin
                regReqValid <= TRUE;
                regReqIsWrite <= lsu.dcWriteReq;
                regReqAddr <= lsu.dcWriteReq ? lsu.dcWriteAddr : lsu.dcReadAddr[0];
                regReqStoreData <= lsu.dcWriteData;
                regReqStoreByteWE <= lsu.dcWriteByteWE;
                regReqUncachable <= lsu.dcWriteReq ? lsu.dcWriteUncachable : lsu.dcReadUncachable[0];
                regReqActiveListPtr <= lsu.dcWriteReq ? '0 : lsu.dcReadActiveListPtr[0];
            end
            else if (reqState == REQ_COMPLETE) begin
                regReqValid <= FALSE;
            end

            // Update MSHR hit signals for pipeline timing
            // These signals are registered because the load reads them in MemoryTagAccessStage
            // (one cycle after issuing dcReadReq in MemoryExecutionStage)
            for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
                // MSHR read hit: data is ready to be read from MSHR
                regMshrReadHit[i] <= (port.mshrValid &&
                    (port.mshrPhase == MSHR_PHASE_MISS_HANDLING_COMPLETE) &&
                    lsu.dcReadReq[i] &&
                    (ToLinePartFromFullAddr(lsu.dcReadAddr[i]) == ToLinePartFromFullAddr(port.mshrAddr)));
                regMshrReadData[i] <= port.mshrLine;

                // MSHR address hit: load request matches an outstanding MSHR for a load
                regMshrAddrHit[i] <= (port.mshrValid &&
                    !port.mshrIsStore &&
                    lsu.dcReadReq[i] &&
                    (ToLinePartFromFullAddr(lsu.dcReadAddr[i]) == ToLinePartFromFullAddr(port.mshrAddr)));
            end

            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                // loadHasAllocatedMSHR: must be registered to align with MemoryTagAccessStage timing
                // Following original FaDCache logic - load "owns" MSHR if:
                // 1. MSHR has data ready for this load's address (allows flushed+re-issued loads)
                // 2. MSHR is allocated for this specific load (compare activeListPtr)
                // 3. We're allocating MSHR right now for a new load miss
                regLoadHasAllocatedMSHR[i] <=
                    // Condition 1: MSHR has data ready for this load's address
                    (port.mshrValid && !port.mshrIsStore && (i == 0) &&
                     (port.mshrPhase == MSHR_PHASE_MISS_WRITE_CACHE_REQUEST ||
                      port.mshrPhase == MSHR_PHASE_MISS_HANDLING_COMPLETE) &&
                     lsu.dcReadReq[i] &&
                     (ToLinePartFromFullAddr(lsu.dcReadAddr[i]) == ToLinePartFromFullAddr(port.mshrAddr))) ||
                    // Condition 2: MSHR is allocated for this specific load
                    (port.mshrValid && !port.mshrIsStore && (i == 0) &&
                     (port.mshrActiveListPtr == lsu.dcReadActiveListPtr[i]) &&
                     lsu.dcReadReq[i]) ||
                    // Condition 3: Allocating MSHR this cycle for a new load
                    (port.mshrAllocate && !port.mshrAllocIsStore && (i == 0));
            end
        end
    end

    // ---------------------------------------------------------
    // Request State Machine Combinational Logic
    // ---------------------------------------------------------
    always_comb begin
        nextReqState = reqState;
        evictionOccurred = FALSE;

        // Default interface outputs
        port.searchStart = FALSE;
        port.searchAddr = '0;
        port.searchIsStore = FALSE;
        port.mshrAllocate = FALSE;
        port.mshrAllocAddr = '0;
        port.mshrAllocIsStore = FALSE;
        port.mshrAllocIsUncachable = FALSE;
        port.mshrAllocActiveListPtr = '0;
        port.mshrAllocIsHit = FALSE;
        port.mshrAllocHitData = '0;
        port.mshrMakeCanBeInvalid = FALSE;
        port.flushComplete = cacheSystem.flushComplete;

        // Default array muxing - search controller has priority
        if (port.searchBusy) begin
            port.arrayIndex = port.searchArrayIndex;
        end
        else if (port.searchComplete && port.searchHit) begin
            // On the cycle searchComplete fires, hold the hit row for data latching
            port.arrayIndex = port.searchHitRow;
        end
        else if (port.missHandlerArrayReq) begin
            port.arrayIndex = port.missHandlerArrayIndex;
        end
        else if (port.flushArrayReq) begin
            port.arrayIndex = port.flushArrayIndex;
        end
        else if (port.hitProcessingReq) begin
            port.arrayIndex = port.hitProcessingRow;
        end
        else if (reqState == REQ_HIT_PROCESSING || reqState == REQ_COMPLETE) begin
            // Keep array index at hit row for data access
            port.arrayIndex = hitRow;
        end
        else begin
            port.arrayIndex = '0;
        end

        // Array write control - only MissHandler, Flush, or HitProcessing writes
        for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
            if (port.missHandlerArrayReq) begin
                port.arrayWE[way] = port.missHandlerArrayWE[way];
                port.arrayTagIn[way] = port.missHandlerTagIn[way];
                port.arrayDataIn[way] = port.missHandlerDataIn[way];
                port.arrayByteWE[way] = port.missHandlerByteWE[way];
                port.arrayDirtyIn[way] = port.missHandlerDirtyIn[way];
            end
            else if (port.flushArrayReq) begin
                port.arrayWE[way] = port.flushArrayWE[way];
                port.arrayTagIn[way] = port.flushTagIn[way];
                port.arrayDataIn[way] = '0;  // Flush doesn't write data
                port.arrayByteWE[way] = '0;
                port.arrayDirtyIn[way] = port.flushDirtyIn[way];
            end
            else if (port.hitProcessingReq && way == port.hitProcessingWay) begin
                // Store hit - update data and set dirty
                port.arrayWE[way] = TRUE;
                port.arrayTagIn[way] = port.arrayTagOut[way];  // Keep tag
                port.arrayDataIn[way] = port.hitProcessingData;
                port.arrayByteWE[way] = port.hitProcessingByteWE;
                port.arrayDirtyIn[way] = TRUE;
            end
            else begin
                port.arrayWE[way] = FALSE;
                port.arrayTagIn[way] = '0;
                port.arrayDataIn[way] = '0;
                port.arrayByteWE[way] = '0;
                port.arrayDirtyIn[way] = FALSE;
            end
        end

        // Hit processing signals (default)
        port.hitProcessingReq = FALSE;
        port.hitProcessingRow = '0;
        port.hitProcessingWay = '0;
        port.hitProcessingData = '0;
        port.hitProcessingByteWE = '0;

        case (reqState)
            REQ_IDLE: begin
                // Check for new request
                if (!port.dcFlushing && !port.mshrValid) begin
                    if (lsu.dcWriteReq) begin
                        // Store request - start search
                        port.searchStart = TRUE;
                        port.searchAddr = lsu.dcWriteAddr;
                        port.searchIsStore = TRUE;
                        nextReqState = REQ_SEARCHING;
                    end
                    else if (lsu.dcReadReq[0]) begin
                        // Load request - check MSHR first
                        if (regMshrReadHit[0]) begin
                            // MSHR hit - data already available
                            nextReqState = REQ_COMPLETE;
                        end
                        else begin
                            // Need to search cache
                            port.searchStart = TRUE;
                            port.searchAddr = lsu.dcReadAddr[0];
                            port.searchIsStore = FALSE;
                            nextReqState = REQ_SEARCHING;
                        end
                    end
                end
                else if (port.mshrValid && port.mshrCanBeInvalid) begin
                    // MSHR cleanup - handled in MissHandler
                end

                // Handle canBeInvalid signal from LSU
                if (lsu.makeMSHRCanBeInvalidDirect[0]) begin
                    port.mshrMakeCanBeInvalid = TRUE;
                end
            end

            REQ_SEARCHING: begin
                // Wait for search to complete
                if (port.searchComplete) begin
                    if (regReqIsWrite) begin
                        // STORE: Handle hit/miss differently
                        if (port.searchHit) begin
                            // Store hit - update cache directly, no MSHR needed
                            // StoreCommitter uses dcWriteHit for hits, not MSHR
                            port.hitProcessingReq = TRUE;
                            port.hitProcessingRow = port.searchHitRow;
                            port.hitProcessingWay = port.searchHitWay;
                            port.hitProcessingData = regReqStoreData;
                            port.hitProcessingByteWE = regReqStoreByteWE;
                            // Go directly to COMPLETE - dcWriteHit will be set
                            nextReqState = REQ_COMPLETE;
                        end
                        else begin
                            // Store miss - allocate MSHR
                            port.mshrAllocate = TRUE;
                            port.mshrAllocAddr = regReqAddr;
                            port.mshrAllocIsStore = TRUE;
                            port.mshrAllocIsUncachable = regReqUncachable;
                            port.mshrAllocActiveListPtr = '0;
                            port.mshrAllocIsHit = FALSE;
                            nextReqState = REQ_WAIT_MSHR;
                        end
                    end
                    else begin
                        // LOAD: Both hit and miss go through MSHR path
                        port.mshrAllocate = TRUE;
                        port.mshrAllocAddr = regReqAddr;
                        port.mshrAllocIsStore = FALSE;
                        port.mshrAllocIsUncachable = regReqUncachable;
                        port.mshrAllocActiveListPtr = regReqActiveListPtr;
                        if (port.searchHit) begin
                            // Load hit - allocate MSHR with hit data
                            // Use CURRENT array output directly - hitData won't be valid until next cycle
                            port.mshrAllocIsHit = TRUE;
                            port.mshrAllocHitData = port.arrayDataOut[port.searchHitWay];
                        end
                        else begin
                            // Load miss - allocate MSHR for fetch
                            port.mshrAllocIsHit = FALSE;
                        end
                        nextReqState = REQ_WAIT_MSHR;
                    end
                end

                // Handle canBeInvalid signal from LSU
                if (lsu.makeMSHRCanBeInvalidDirect[0]) begin
                    port.mshrMakeCanBeInvalid = TRUE;
                end
            end

            REQ_HIT_PROCESSING: begin
                // This state is no longer used for load hits (all go through MSHR)
                // Keep for potential future use
                nextReqState = REQ_COMPLETE;
            end

            REQ_WAIT_MSHR: begin
                // Wait for MSHR to complete miss handling
                if (port.mshrPhase == MSHR_PHASE_MISS_HANDLING_COMPLETE) begin
                    if (port.mshrCanBeInvalid || port.mshrIsStore) begin
                        nextReqState = REQ_COMPLETE;
                    end
                end

                // Handle canBeInvalid signal from LSU
                if (lsu.makeMSHRCanBeInvalidDirect[0]) begin
                    port.mshrMakeCanBeInvalid = TRUE;
                end
            end

            REQ_COMPLETE: begin
                // Request complete - return to idle
                nextReqState = REQ_IDLE;
            end

            default: begin
                nextReqState = REQ_IDLE;
            end
        endcase
    end

    // ---------------------------------------------------------
    // LSU Interface Outputs
    // ---------------------------------------------------------
    always_comb begin
        // Default outputs
        for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
            lsu.dcReadHit[i] = FALSE;
            lsu.dcReadData[i] = '0;
            lsu.dcReadBusy[i] = FALSE;
            lsu.loadHasAllocatedMSHR[i] = FALSE;
            lsu.loadMSHRID[i] = '0;  // Single MSHR = ID 0
            lsu.mshrAddrHit[i] = FALSE;
            lsu.mshrAddrHitMSHRID[i] = '0;
            lsu.mshrReadHit[i] = FALSE;
            lsu.mshrReadData[i] = '0;
        end

        lsu.dcWriteHit = FALSE;
        lsu.dcWriteBusy = FALSE;
        lsu.dcWriteReqAck = FALSE;
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsu.storeHasAllocatedMSHR[i] = FALSE;
            lsu.storeMSHRID[i] = '0;
        end

        // Read handling
        // FaDCache uses sequential search, so loads take multiple cycles.
        // dcReadBusy = FALSE when:
        // 1. Cache is completely idle (can start processing this load), OR
        // 2. MSHR has data ready (any load can try - address check happens later)
        // dcReadBusy = TRUE otherwise (cache busy with something else)
        for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
            logic cacheCanAcceptLoad;  // Cache is idle and can start processing
            logic mshrHasDataReady;     // MSHR has data ready for consumption

            // Cache can accept a new load if:
            // - We're in REQ_IDLE state
            // - No MSHR is valid (not processing anything)
            // - No store is requesting (stores have priority)
            // - Not flushing
            cacheCanAcceptLoad = (reqState == REQ_IDLE) &&
                !port.mshrValid &&
                !lsu.dcWriteReq &&
                !port.dcFlushing;

            // MSHR has data ready if:
            // - MSHR is valid
            // - MSHR is for a load (not store)
            // - Phase indicates data is ready
            // NOTE: We don't check dcReadReq here to avoid livelock:
            //       Load needs dcReadBusy=FALSE to issue, but checking dcReadReq
            //       would keep dcReadBusy=TRUE if load hasn't issued yet.
            //       Address matching happens in regMshrReadHit when load issues.
            mshrHasDataReady = port.mshrValid &&
                !port.mshrIsStore &&
                (port.mshrPhase == MSHR_PHASE_MISS_HANDLING_COMPLETE);

            // Block loads unless we can accept a new load OR MSHR has data ready
            lsu.dcReadBusy[i] = !(cacheCanAcceptLoad || mshrHasDataReady) || port.dcFlushing;

            // MSHR signals - all registered to align with MemoryTagAccessStage timing
            // (load reads these one cycle after issuing dcReadReq in MemoryExecutionStage)
            lsu.mshrReadHit[i] = regMshrReadHit[i];
            lsu.mshrReadData[i] = regMshrReadData[i];
            lsu.mshrAddrHit[i] = regMshrAddrHit[i];
            lsu.loadHasAllocatedMSHR[i] = regLoadHasAllocatedMSHR[i];

            // NOTE: In FaDCache, dcReadHit is never TRUE (sequential search, no single-cycle hit)
            // All loads get data via mshrReadHit path
            lsu.dcReadHit[i] = regMshrReadHit[i];
            lsu.dcReadData[i] = regMshrReadData[i];
        end

        // Write handling
        lsu.dcWriteBusy = port.mshrValid || port.searchBusy || port.dcFlushing;
        lsu.dcWriteReqAck = (reqState == REQ_IDLE) && !port.dcFlushing && !port.mshrValid;

        if (reqState == REQ_COMPLETE && regReqIsWrite) begin
            lsu.dcWriteHit = TRUE;
        end

        // Store MSHR allocation tracking
        if (port.mshrValid && port.mshrIsStore) begin
            for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
                lsu.storeHasAllocatedMSHR[i] = TRUE;
            end
        end

        // MSHR status outputs (single MSHR in FaDCache)
        for (int i = 0; i < MSHR_NUM; i++) begin
            if (i == 0) begin
                lsu.mshrValid[i] = port.mshrValid;
                lsu.mshrPhase[i] = port.mshrPhase;
            end
            else begin
                lsu.mshrValid[i] = FALSE;
                lsu.mshrPhase[i] = MSHR_PHASE_INVALID;
            end
        end

        // Load new MSHR allocation tracking (for performance counters)
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.loadIsNewMSHRAlloc[i] = regLoadIsNewMSHRAlloc[i];
        end
    end

    // ---------------------------------------------------------
    // CacheSystem Interface
    // ---------------------------------------------------------
    // Memory interface is handled by MissHandler
    assign cacheSystem.dcMemAccessReq.valid = port.memReqValid;
    assign cacheSystem.dcMemAccessReq.we = port.memReqWE;
    assign cacheSystem.dcMemAccessReq.addr = port.memReqAddr;
    assign cacheSystem.dcMemAccessReq.data = port.memReqData;

    assign cacheSystem.dcFlushComplete = dcFlushComplete;

    // ---------------------------------------------------------
    // CacheFlushManager Interface
    // ---------------------------------------------------------
    assign cacheSystem.dcFlushReqAck = dcFlushReqAck;

    // ---------------------------------------------------------
    // Performance Counter Interface
    // ---------------------------------------------------------
`ifdef RSD_FUNCTIONAL_SIMULATION
    // Track cache hit/miss for performance counters
    logic perfCountReadHit, perfCountReadMiss;
    logic perfCountWriteHit, perfCountWriteMiss;

    always_comb begin
        perfCountReadHit = (reqState == REQ_COMPLETE) && !regReqIsWrite && hitDetected;
        perfCountReadMiss = (reqState == REQ_SEARCHING) && port.searchComplete && !port.searchHit && !regReqIsWrite;
        perfCountWriteHit = (reqState == REQ_COMPLETE) && regReqIsWrite && hitDetected;
        perfCountWriteMiss = (reqState == REQ_SEARCHING) && port.searchComplete && !port.searchHit && regReqIsWrite;
    end
`endif

    // ---------------------------------------------------------
    // Debug Output
    // ---------------------------------------------------------
`ifdef RSD_FUNCTIONAL_SIMULATION
    integer debug_cycles;
    integer total_cycles;
    ReqState prev_state;

    always_ff @(posedge clk) begin
        if (rst) begin
            debug_cycles <= 0;
            total_cycles <= 0;
            prev_state <= REQ_IDLE;
        end
        else begin
            prev_state <= reqState;
            total_cycles <= total_cycles + 1;

            if (reqState != prev_state) begin
                debug_cycles <= 0;
            end
            else begin
                debug_cycles <= debug_cycles + 1;
            end

            // Reduced debug - only stuck detection
            if (debug_cycles == 10000) begin
                $display("[FaDCache DEBUG] Stuck in state=%0d for %0d cycles", reqState, debug_cycles);
                $display("  mshr: valid=%0d phase=%0d canBeInvalid=%0d isStore=%0d addr=%h",
                    port.mshrValid, port.mshrPhase, port.mshrCanBeInvalid, port.mshrIsStore, port.mshrAddr);
            end
        end
    end
`endif

endmodule

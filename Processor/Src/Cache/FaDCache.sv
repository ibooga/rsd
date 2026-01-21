// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Fully Associative Data Cache (FaDCache)
//
// This is a direct refactoring of DCache.sv to serve as a baseline for
// implementing fully-associative cache features. Currently functionally
// identical to DCache - will be modified to add sequential row search
// and other fully-associative characteristics.
//

// --- Uncachable load/store
// Uncachable loads always receive data from a data bus. They never update cache.
// Uncachable stores always write data directly to memory. 
// They first receive data from the data bus in a cache line granularity, 
// update the cache line, and then send it back to the data bus. They never update cache.
//
// MSHRs play a key role as below:
// Every uncachable load/store misses in cache and allocates an MSHR.
// The MSHR issues a memory read request to the data bus in a cache line granularity.
// A load receives data from the MSHR and deallocates it.
// A store merges its data and the loaded cache line, and then the MSHR sends the merged data to the data bus.
//
// Uncachable stores must firstly load data from a data bus for simplicity of the current implementation, 
// in which the current implementation always send a write request to the AXI data bus in cache line granularity.

`include "BasicMacros.sv"

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import FaCacheTypes::*;
import MemoryMapTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;

// Merge stored data and fetched line.
function automatic void FaMergeStoreDataToLine(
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



// To a line address (index+tag) from a full address.
function automatic PhyAddrPath FaToLineAddrFromFullAddr(input PhyAddrPath addr);
    return {
        addr[PHY_ADDR_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH],
        { DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0} }
    };
endfunction

// To a line address (index+tag) part from a full address.
function automatic DCacheLineAddr FaToLinePartFromFullAddr(input PhyAddrPath addr);
    return addr[PHY_ADDR_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
endfunction

// To a line index from a full address.
function automatic DCacheIndexPath FaToIndexPartFromFullAddr(input PhyAddrPath addr);
    return addr[PHY_ADDR_WIDTH-DCACHE_TAG_BIT_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
endfunction

// To a line tag from a full address.
function automatic DCacheTagPath FaToTagPartFromFullAddr(input PhyAddrPath addr);
    return addr[PHY_ADDR_WIDTH - 1 : PHY_ADDR_WIDTH - DCACHE_TAG_BIT_WIDTH];
endfunction

// Build a full address from index and tag parts.
function automatic PhyAddrPath FaBuildFullAddr(input DCacheIndexPath index, input DCacheTagPath tag);
    return {
        tag,
        index,
        { DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0} }
    };
endfunction

// To a part of a line index from a full address.
function automatic DCacheIndexSubsetPath FaToIndexSubsetPartFromFullAddr(input PhyAddrPath addr);
    return addr[DCACHE_LINE_BYTE_NUM_BIT_WIDTH+DCACHE_INDEX_SUBSET_BIT_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
endfunction

// 0-cleared MSHR entry.
function automatic MissStatusHandlingRegister FaClearedMSHR();
    MissStatusHandlingRegister mshr;
    mshr = '0;
    return mshr;
endfunction

//
// Tree-LRU replacement
// https://en.wikipedia.org/wiki/Pseudo-LRU
//

// Calculate an evicted way based on the current state.
function automatic DCacheWayPath 
FaTreeLRU_CalcEvictedWay(DCacheTreeLRU_StatePath state);
    DCacheWayPath evicted = 0;  // An evicted way number
    int pos = 0;                // A head position of the current level
    for (int i = 0; i < DCACHE_WAY_BIT_NUM; i++) begin
        evicted = (evicted << 1) + (state[pos + evicted] ? 0 : 1);
        pos += (1 << i);    // Each level has (1<<i) bits
    end
    return evicted;
endfunction

// Calculate an updated bit vector that represents a binary tree of tree-LRU
function automatic DCacheTreeLRU_StatePath
FaTreeLRU_CalcUpdatedState(DCacheWayPath way);
    DCacheTreeLRU_StatePath next = 0;
    int pos = 0;    // A head position of the current level
    // A way number bits are scanned from the MSB
    for (int i = 0; i < DCACHE_WAY_BIT_NUM; i++) begin
        for (int j = 0; j < (1 << i); j++) begin
            next[pos + j] = way[DCACHE_WAY_BIT_NUM - 1 - i];    
        end
        pos += (1 << i);
    end
    return next;
endfunction

// Calculate a bit vector that represents write enable signals
function automatic DCacheTreeLRU_StatePath
FaTreeLRU_CalcWriteEnable(logic weIn, DCacheWayPath way);
    int pos = 0;
    int c = 0;  // The next updated pos
    DCacheTreeLRU_StatePath we = '0;
    // A way number bits are scanned from the MSB
    for (int i = 0; i < DCACHE_WAY_BIT_NUM; i++) begin
        we[pos + c] = weIn;
        c = (c << 1) + way[DCACHE_WAY_BIT_NUM - 1 - i];
        pos += (1 << i);
    end
    return we;
endfunction

// ============================================================
// Global victim selection for fully-associative cache
// Uses Invalid-First + Random replacement policy:
// - Always prefer invalid entries as victims
// - When all entries valid, use random selection via LFSR
// ============================================================

//
// Controller to handle the state of DCache.
//
module FaDCacheController(DCacheIF.DCacheController port);

    // DCache state
    DCachePhase regPhase, nextPhase;

    // For flush
    logic dcFlushReqAck;
    logic dcFlushComplete;
    logic mshrBusy;
    logic loadStoreBusy;

    // DCache phase
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            regPhase <= DCACHE_PHASE_NORMAL;
        end
        else begin
            regPhase <= nextPhase;
        end
    end

    always_comb begin
        nextPhase = regPhase;
        dcFlushReqAck = FALSE;
        dcFlushComplete = FALSE;
        mshrBusy = FALSE;
        loadStoreBusy = FALSE;

        case (regPhase)
        default: begin
            nextPhase = DCACHE_PHASE_NORMAL;
        end
        DCACHE_PHASE_NORMAL: begin
            for (int i = 0; i < MSHR_NUM; i++) begin
                if (port.mshrPhase[i] != MSHR_PHASE_INVALID) begin
                    // MSHRs are not free
                    mshrBusy = TRUE;
                end
            end
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                if (port.lsuCacheGrtReg[i] || port.lsuCacheGrt[i]) begin
                    // Load or store inflight
                    loadStoreBusy = TRUE;
                end
            end

            // DCache can enter the flush phase when MSHRs are free.
            // MSHR can be busy when a preceding load of fence.i allocated the MSHR 
            // but was subsequently flushed.
            dcFlushReqAck = !mshrBusy;
            if (port.dcFlushReq && dcFlushReqAck) begin
                nextPhase = DCACHE_PHASE_FLUSH_PROCESSING;
            end
        end
        DCACHE_PHASE_FLUSH_PROCESSING: begin
            if (port.mshrFlushComplete) begin
                nextPhase = DCACHE_PHASE_FLUSH_COMPLETE;
            end
        end
        DCACHE_PHASE_FLUSH_COMPLETE: begin
            dcFlushComplete = TRUE;
            if (port.flushComplete) begin
                nextPhase = DCACHE_PHASE_NORMAL;
            end
        end
        endcase

        // DCache -> cacheFlushManagemer
        port.dcFlushReqAck = dcFlushReqAck;
        port.dcFlushComplete = dcFlushComplete;

        // DCache controller -> DCache submodules
        port.dcFlushing = (regPhase == DCACHE_PHASE_FLUSH_PROCESSING);
    end

    `RSD_ASSERT_CLK(
        port.clk,
        !(loadStoreBusy && port.dcFlushReq && dcFlushReqAck),
        "Inflight load or store is found on DC flush request acquirement."
    );

endmodule : FaDCacheController

//
// The arbiter of the ports of the main memory.
//
module FaDCacheMemoryReqPortArbiter(DCacheIF.DCacheMemoryReqPortArbiter port);

    logic req[MSHR_NUM];
    logic grant[MSHR_NUM];
    MSHR_IndexPath memInSel;
    logic memValid;

    always_comb begin
        // Clear
        for (int r = 0; r < MSHR_NUM; r++) begin
            grant[r] = FALSE;
            req[r] = port.mshrMemReq[r];
        end

        // Arbitrate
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

        // Outputs
        port.memInSel = memInSel;
        port.memValid = memValid;
        for (int r = 0; r < MSHR_NUM; r++) begin
            port.mshrMemGrt[r] = grant[r];
        end
    end

endmodule : FaDCacheMemoryReqPortArbiter

//
// Multiplexer for a memory signals
//

module FaDCacheMemoryReqPortMultiplexer(DCacheIF.DCacheMemoryReqPortMultiplexer port);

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

endmodule : FaDCacheMemoryReqPortMultiplexer


//
// An arbiter of the ports of the tag/data array.
//
// 以下2カ所から来る合計 R 個のアクセス要求に対して，最大 DCache のポート分だけ grant を返す
//   load unit/store unit: port.lsuCacheReq 
//   mshr の全エントリ:     mshrCacheReq    
//
//   cacheArrayInGrant[p]=TRUE or FALSE 
//     割り当ての結果，キャッシュの p 番目のポートに要求が来たかどうか
//   cacheArrayInSel[P] = r: 
//     上記の R 個 リクエストのうち，r 番目 が
//     キャッシュの p 番目のポートに割り当てられた
//   cacheArrayOutSel[r] = p: 
//     上記の R 個 リクエストのうち，r 番目 が
//     キャッシュの p 番目のポートに割り当てられた
//
// 典型的には，
//   grant[0]: load, grant[1]: store, grant[2],grant[3]...: mshr
//
module FaDCacheArrayPortArbiter(DCacheIF.DCacheArrayPortArbiter port);

    logic req[DCACHE_MUX_PORT_NUM];
    logic grant[DCACHE_MUX_PORT_NUM];
    logic faSearchAnyActive;    // TRUE when any port is doing FA search
    logic lsuGrantedThisCycle;  // Used to serialize LSU grants (at most one per cycle)

    DCacheMuxPortIndexPath cacheArrayInSel[DCACHE_ARRAY_PORT_NUM];
    DCacheArrayPortIndex   cacheArrayOutSel[DCACHE_MUX_PORT_NUM];
    logic                  cacheArrayInGrant[DCACHE_ARRAY_PORT_NUM];

    always_comb begin
        // Clear
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            cacheArrayOutSel[r] = '0;
            grant[r] = FALSE;
        end

        // Merge inputs.
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            if (port.dcFlushing) begin
                // Only MSHRs can be processed during flush.
                req[r] = FALSE;
            end
            else begin
            req[r] = port.lsuCacheReq[r];
        end
        end
        for (int r = 0; r < MSHR_NUM; r++) begin
            req[r + DCACHE_LSU_PORT_NUM] = port.mshrCacheReq[r];
        end

        // Compute faSearchAnyActive - TRUE if any physical port is doing FA search
        // Use faSearchBusyPhysical which is indexed by physical port number
        faSearchAnyActive = FALSE;
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            faSearchAnyActive = faSearchAnyActive || port.faSearchBusyPhysical[p];
        end

        // Arbitrate
        // Skip ports doing FA search (faSearchBusyPhysical is based on registered FSM state).
        // Block ALL LSU requests when ANY FA search is in progress.
        // This ensures only one FA search runs at a time, keeping a port available for MSHR.
        lsuGrantedThisCycle = FALSE;

        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++ ) begin
            cacheArrayInGrant[p] = FALSE;
            cacheArrayInSel[p] = '0;

            // Skip physical ports doing FA search - don't overwrite muxInReg
            // Use faSearchBusyPhysical which is indexed by physical port number
            if (port.faSearchBusyPhysical[p]) begin
                // Skip this port, continue to next
            end
            else begin
                for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
                    // Block LSU requests if any FA search is in progress, or if we already granted one this cycle
                    if (r < DCACHE_LSU_PORT_NUM && (faSearchAnyActive || lsuGrantedThisCycle)) begin
                        // Skip this LSU request
                    end
                    else if (req[r]) begin
                        req[r] = FALSE;
                        grant[r] = TRUE;
                        cacheArrayInSel[p] = r;
                        cacheArrayOutSel[r] = p;
                        cacheArrayInGrant[p] = TRUE;
                        if (r < DCACHE_LSU_PORT_NUM) begin
                            lsuGrantedThisCycle = TRUE;
                        end
                        break;
                    end
                end
            end
        end

        // Outputs
        port.cacheArrayInSel = cacheArrayInSel;
        port.cacheArrayInGrant = cacheArrayInGrant;
        port.cacheArrayOutSel = cacheArrayOutSel;

`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
        if (port.lsuCacheReq[0] || port.lsuCacheReq[1] || faSearchAnyActive) begin
            $display("ARBITER t=%0t: lsuReq[0]=%b, lsuReq[1]=%b, faSearchAnyAct=%b, faBusyPhys[0]=%b, faBusyPhys[1]=%b, grant[0]=%b, grant[1]=%b",
                $time, port.lsuCacheReq[0], port.lsuCacheReq[1], faSearchAnyActive,
                port.faSearchBusyPhysical[0], port.faSearchBusyPhysical[1],
                grant[0], grant[1]);
        end
`endif

        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            port.lsuCacheGrt[r] = grant[r];
        end
        for (int r = 0; r < MSHR_NUM; r++) begin
            port.mshrCacheGrt[r] = grant[r + DCACHE_LSU_PORT_NUM];
        end
    end

endmodule : FaDCacheArrayPortArbiter



//
// Multiplexer for d-cache signals
//
// DCacheArrayPortArbiter でアービトレーションした結果に基づき，
// DCache の各ポートと load/store/mshr の各ユニットをスイッチする．
// DCache アクセスはパイプライン化されているため，スイッチもパイプラインの各ステージ
// にあわせて行われる．
//
module FaDCacheArrayPortMultiplexer(DCacheIF.DCacheArrayPortMultiplexer port);

    DCacheMuxPortIndexPath portIn;
    DCacheMuxPortIndexPath portInRegTagStg[DCACHE_ARRAY_PORT_NUM];
    logic                  portInRegGrantTagStg[DCACHE_ARRAY_PORT_NUM];

    DCacheArrayPortIndex portOutRegTagStg[DCACHE_MUX_PORT_NUM];
    DCacheArrayPortIndex portOutRegDataStg[DCACHE_MUX_PORT_NUM];

    // アドレスステージで LRU/MSHR から入力された要求をマージしたもの
    DCachePortMultiplexerIn muxIn[DCACHE_MUX_PORT_NUM];

    // ADDR<>TAG の間にあるレジスタ
    // マージした要求をアービトレーションして選んだ結果
    DCachePortMultiplexerIn muxInReg[DCACHE_ARRAY_PORT_NUM];    // DCACHE_ARRAY_PORT_NUM!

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

    // *** Hack for Synplify...
    // Signals in an interface are set to temporally signals for avoiding
    // errors outputted by Synplify.
    DCacheTagPath   tagArrayDataOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic           tagArrayValidOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDirtyOutTmp[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayDataOutTmp[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   replArrayDataOutTmp[DCACHE_ARRAY_PORT_NUM];

    // 置き換え情報のインデクスが被ってるかどうか
    logic isReplSameIndex[DCACHE_ARRAY_PORT_NUM];

    // =========================================================================
    // FA Search Controller State (per port)
    // =========================================================================
    // Search FSM state
    FaSearchState searchState[DCACHE_ARRAY_PORT_NUM];
    FaSearchState nextSearchState[DCACHE_ARRAY_PORT_NUM];

    // Flag: TRUE in the cycle after FA search completes (COMPLETE->IDLE transition)
    // Used to allow new requests to be captured after search completes
    logic faSearchJustCompleted[DCACHE_ARRAY_PORT_NUM];

    // Current row being searched
    DCacheIndexPath searchRow[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath nextSearchRow[DCACHE_ARRAY_PORT_NUM];

    // Registered tag for comparison during search
    FaDCacheTagPath searchTag[DCACHE_ARRAY_PORT_NUM];

    // Search results (accumulated across rows)
    logic searchFoundHit[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath searchHitRow[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath searchHitWay[DCACHE_ARRAY_PORT_NUM];

    // First invalid slot found during search (for allocation without eviction)
    logic searchFoundInvalid[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath searchFirstInvalidRow[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath searchFirstInvalidWay[DCACHE_ARRAY_PORT_NUM];

    // Search control signals
    logic searchBusy[DCACHE_ARRAY_PORT_NUM];
    logic searchComplete[DCACHE_ARRAY_PORT_NUM];

    // Flag to track cached hit shortcut (IDLE -> COMPLETE)
    // When TRUE, COMPLETE state needs to signal searchComplete
    logic cachedHitPending[DCACHE_ARRAY_PORT_NUM];

    // Combinational signals for current row comparison
    logic rowHasHit[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath rowHitWay[DCACHE_ARRAY_PORT_NUM];
    logic rowHasInvalid[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath rowFirstInvalidWay[DCACHE_ARRAY_PORT_NUM];

    // FA hit detection: combines rowHasHit (current row) and searchFoundHit (earlier row)
    logic faHit[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath faHitWay[DCACHE_ARRAY_PORT_NUM];

    // Variables for replacement index computation (declared here since Verilator
    // doesn't support variable declarations inside always_comb for loops)
    DCacheIndexPath replActualIndex[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath replOtherIndex[DCACHE_ARRAY_PORT_NUM];

    // FA tag variables for MSHR conflict detection
    FaDCacheTagPath reqFaTag[DCACHE_ARRAY_PORT_NUM];
    FaDCacheTagPath mshrFaTag[MSHR_NUM];

    // Debug cycle counter
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
    int debugCycleCount = 0;
`endif

    always_ff @(posedge port.clk) begin
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
        debugCycleCount <= debugCycleCount + 1;
`endif

        for (int i = 0; i < DCACHE_ARRAY_PORT_NUM; i++) begin
            if (port.rst) begin
                portInRegTagStg[i] <= '0;
                muxInReg[i] <= '0;
                portInRegGrantTagStg[i] <= FALSE;
            end
            else if (searchState[i] == FA_SEARCH_READ_ROW || searchState[i] == FA_SEARCH_CHECK_ROW ||
                     searchState[i] == FA_SEARCH_COMPLETE) begin
                // Hold requester info during ENTIRE FA search including COMPLETE state
                // COMPLETE is when we deliver results and check mshrAddrHit - must have
                // correct request address in muxInReg for the comparison!
            end
            else if (searchState[i] == FA_SEARCH_IDLE &&
                     portInRegGrantTagStg[i] &&
                     portInRegTagStg[i] < DCACHE_LSU_PORT_NUM &&
                     !muxInReg[i].tagWE && !muxInReg[i].isVictimEviction && !muxInReg[i].isFlushReq &&
                     !faSearchJustCompleted[i]) begin
                // BUG FIX: Also check faSearchJustCompleted[i].
                // After FA search completes (COMPLETE->IDLE), the old grant is "consumed"
                // and should not trigger this hold. Allow new requests to be captured.
                // BUG FIX: Hold the registered grant while in IDLE until the FSM can
                // process it and transition. Without this, the grant can be overwritten
                // with 0 before the FSM sees it, because:
                // Cycle N: arbiter grants, register updated at end of cycle
                // Cycle N+1: FSM in IDLE (not READ_ROW/CHECK_ROW), old condition clears grant
                // This prevents the grant from being lost.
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
            else if (i < DCACHE_LSU_PORT_NUM &&
                     (searchState[portOutRegTagStg[i]] == FA_SEARCH_READ_ROW ||
                      searchState[portOutRegTagStg[i]] == FA_SEARCH_CHECK_ROW ||
                      searchState[portOutRegTagStg[i]] == FA_SEARCH_COMPLETE)) begin
                // Hold requester-to-port mapping during ENTIRE FA search including COMPLETE
                // COMPLETE state is when data becomes ready - we MUST hold the mapping!
                // Only LSU requesters (0=load, 1=store) do FA search
                // portOutRegDataStg continues to track portOutRegTagStg (which is held)
                portOutRegDataStg[i] <= portOutRegTagStg[i];
            end
            else begin
                portOutRegTagStg[i] <= port.cacheArrayOutSel[i];
                portOutRegDataStg[i] <= portOutRegTagStg[i];
            end
        end

        // =====================================================================
        // FA Search FSM State Update
        // =====================================================================
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            if (port.rst) begin
                searchState[p] <= FA_SEARCH_IDLE;
                searchRow[p] <= '0;
                searchTag[p] <= '0;
                searchFoundHit[p] <= FALSE;
                searchHitRow[p] <= '0;
                searchHitWay[p] <= '0;
                searchFoundInvalid[p] <= FALSE;
                searchFirstInvalidRow[p] <= '0;
                searchFirstInvalidWay[p] <= '0;
                cachedHitPending[p] <= FALSE;  // Track if we need to signal in COMPLETE
                faSearchJustCompleted[p] <= FALSE;
            end
            else begin
                // Track when FA search just completed (COMPLETE->IDLE transition)
                // This flag is TRUE for one cycle after COMPLETE, allowing new requests
                // to be captured even if portInRegGrantTagStg is still TRUE from old grant
                if (searchState[p] == FA_SEARCH_COMPLETE && nextSearchState[p] == FA_SEARCH_IDLE) begin
                    faSearchJustCompleted[p] <= TRUE;
                end
                else begin
                    faSearchJustCompleted[p] <= FALSE;
                end

                searchState[p] <= nextSearchState[p];
                searchRow[p] <= nextSearchRow[p];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                // Debug: trace state update in sequential block (unconditionally for p=0)
                if (p == 0) begin
                    $display("FA_SEQ[%0d] cycle=%0d: curState=%0d, nextState=%0d",
                        p, debugCycleCount, searchState[p], nextSearchState[p]);
                end
`endif

                // Capture search tag when starting a new search (different address)
                // Also clear cached results since this is a NEW address
                if (searchState[p] == FA_SEARCH_IDLE && nextSearchState[p] == FA_SEARCH_READ_ROW) begin
                    // Use the full FA tag (includes former index bits)
                    searchTag[p] <= ToFaTag({muxInReg[p].tagDataIn, muxInReg[p].indexIn, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}});
                    // Clear cached results - this is a NEW search (different address)
                    // Note: If same address with cached hit, we go to COMPLETE not READ_ROW
                    searchFoundHit[p] <= FALSE;
                    searchFoundInvalid[p] <= FALSE;
                end

                // Clear stale cached hit when current request is for a DIFFERENT address
                // This prevents deadlock when:
                // 1. A load hits at address A, setting searchFoundHit=TRUE with searchTag=A
                // 2. A new load requests address B (B != A)
                // 3. The cached hit check fails (addresses don't match)
                // 4. The arbiter doesn't grant (MSHR has priority)
                // 5. Without this fix, searchFoundHit stays TRUE forever with stale searchTag=A
                // The fix: Clear searchFoundHit when we detect a stale cached hit, so the
                // next cycle can grant a fresh search for the new address.
                if (p == DCACHE_LSU_READ_PORT_BEGIN &&
                    searchState[p] == FA_SEARCH_IDLE &&
                    searchFoundHit[p] &&
                    port.dcReadReqRaw[0]) begin
                    // Compute current request tag
                    logic [FA_DCACHE_TAG_BIT_WIDTH-1:0] currTag;
                    currTag = ToFaTag({port.lsuMuxIn[DCACHE_LSU_READ_PORT_BEGIN].tagDataIn,
                                      port.lsuMuxIn[DCACHE_LSU_READ_PORT_BEGIN].indexIn,
                                      {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}});
                    // If current request is for a DIFFERENT address, clear stale cached hit
                    if (currTag != searchTag[p]) begin
                        searchFoundHit[p] <= FALSE;
                        searchFoundInvalid[p] <= FALSE;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                        $display("CLEAR_STALE_HIT[%0d]: currTag=0x%h != searchTag=0x%h, clearing cached hit",
                            p, currTag, searchTag[p]);
`endif
                    end
                end

                // Update hit result when hit found in current row (either READ_ROW or CHECK_ROW)
                if ((searchState[p] == FA_SEARCH_READ_ROW || searchState[p] == FA_SEARCH_CHECK_ROW) &&
                    rowHasHit[p] && !searchFoundHit[p]) begin
                    searchFoundHit[p] <= TRUE;
                    searchHitRow[p] <= searchRow[p];
                    searchHitWay[p] <= rowHitWay[p];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                    $display("SEARCH_HIT_UPDATE[%0d]: state=%0d, row=%0d, way=%0d, tag=0x%h",
                        p, searchState[p], searchRow[p], rowHitWay[p], searchTag[p]);
`endif
                end

                // Track first invalid slot found (either READ_ROW or CHECK_ROW)
                if ((searchState[p] == FA_SEARCH_READ_ROW || searchState[p] == FA_SEARCH_CHECK_ROW) &&
                    rowHasInvalid[p] && !searchFoundInvalid[p]) begin
                    searchFoundInvalid[p] <= TRUE;
                    searchFirstInvalidRow[p] <= searchRow[p];
                    searchFirstInvalidWay[p] <= rowFirstInvalidWay[p];
                end

                // Track cached hit shortcut: IDLE -> COMPLETE (skipping READ_ROW)
                // Set when going IDLE -> COMPLETE with cached hit (searchFoundHit already TRUE)
                // Clear when going COMPLETE -> IDLE or when starting new search
                if (searchState[p] == FA_SEARCH_IDLE && nextSearchState[p] == FA_SEARCH_COMPLETE) begin
                    // Going IDLE -> COMPLETE = cached hit shortcut
                    cachedHitPending[p] <= TRUE;
                end
                else if (searchState[p] == FA_SEARCH_COMPLETE && nextSearchState[p] == FA_SEARCH_IDLE) begin
                    // Going COMPLETE -> IDLE = clear the flag
                    cachedHitPending[p] <= FALSE;
                end
                else if (searchState[p] == FA_SEARCH_IDLE && nextSearchState[p] == FA_SEARCH_READ_ROW) begin
                    // Starting new search = clear the flag
                    cachedHitPending[p] <= FALSE;
                end

                // NOTE: Do NOT clear searchFoundHit when COMPLETE -> IDLE!
                // Keep it valid so replayed loads with same address can use cached result.
                // It will be cleared when a NEW search with DIFFERENT address starts (above).
            end
        end
    end


    always_comb begin

        // Merge inputs.
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            muxIn[r] = port.lsuMuxIn[r];
        end
        for (int r = 0; r < MSHR_NUM; r++) begin
            muxIn[r + DCACHE_LSU_PORT_NUM] = port.mshrCacheMuxIn[r];
        end

        for (int r = 0; r < MSHR_NUM; r++) begin
            portMSHRData[r] = port.mshrData[r];
        end

        // Tag array outputs (assigned early because FA search FSM reads them)
        tagArrayDataOutTmp = port.tagArrayDataOut;
        tagArrayValidOutTmp = port.tagArrayValidOut;

        // =====================================================================
        // FA Search FSM Next-State Logic
        // =====================================================================
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            // Local variable for cached hit detection (computed at loop start)
            logic [FA_DCACHE_TAG_BIT_WIDTH-1:0] newFaTag;
            // Variables for cached hit detection from current LSU request
            logic [FA_DCACHE_TAG_BIT_WIDTH-1:0] currentReqTag;
            logic hasPendingLsuReq;
            // Variables for inline MSHR conflict check in FA_SEARCH_COMPLETE state
            logic pendingMshrConflict_complete;
            FaDCacheTagPath inlineReqFaTag;
            FaDCacheTagPath inlineMshrFaTag;

            newFaTag = ToFaTag({muxInReg[p].tagDataIn, muxInReg[p].indexIn, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}});

            // Default: no pending LSU request for cached hit check
            hasPendingLsuReq = FALSE;
            currentReqTag = '0;

            // Check for pending load request on this physical port
            // Physical port 0 handles load requests (DCACHE_LSU_READ_PORT_BEGIN = 0)
            // Use dcReadReqRaw (un-gated) instead of lsuCacheReq (gated by MSHR priority)
            // This allows cached hit detection even when MSHR has priority for new requests
            if (p == DCACHE_LSU_READ_PORT_BEGIN && port.dcReadReqRaw[0]) begin
                // This physical port handles load requests
                // Compute tag from current load request data in port.lsuMuxIn
                currentReqTag = ToFaTag({port.lsuMuxIn[DCACHE_LSU_READ_PORT_BEGIN].tagDataIn,
                                         port.lsuMuxIn[DCACHE_LSU_READ_PORT_BEGIN].indexIn,
                                         {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}});
                hasPendingLsuReq = TRUE;
            end

`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            // Debug: trace FA search state machine for port 0
            if (p == 0 && (searchState[p] != FA_SEARCH_IDLE || port.cacheArrayInGrant[p] || portInRegGrantTagStg[p])) begin
                $display("FA_FSM[%0d]: state=%0d, grantNow=%b, grantReg=%b, requester=%0d, searchFoundHit=%b, rst=%b",
                    p, searchState[p], port.cacheArrayInGrant[p], portInRegGrantTagStg[p],
                    portInRegTagStg[p], searchFoundHit[p], port.rst);
            end
            // Debug: trace cached hit detection conditions
            if (p == 0 && searchFoundHit[p]) begin
                $display("FA_CACHED_COND[%0d]: hasPendingReq=%b, dcReadReqRaw=%b, foundHit=%b, state=%0d, currentTag=0x%h, searchTag=0x%h, match=%b",
                    p, hasPendingLsuReq, port.dcReadReqRaw[0], searchFoundHit[p], searchState[p],
                    currentReqTag, searchTag[p], (currentReqTag == searchTag[p]));
            end
`endif

            // Default: stay in current state
            nextSearchState[p] = searchState[p];
            nextSearchRow[p] = searchRow[p];
            searchBusy[p] = FALSE;
            searchComplete[p] = FALSE;

            // Row comparison signals (used in CHECK_ROW state)
            rowHasHit[p] = FALSE;
            rowHitWay[p] = '0;
            rowHasInvalid[p] = FALSE;
            rowFirstInvalidWay[p] = '0;

            // NOTE: searchBusy is now based purely on FSM state (registered).
            // This avoids combinational loop with the arbiter.
            // The 1-cycle delay is acceptable because in the grant cycle:
            // - The arbiter has already granted and the inner loop broke
            // - The muxInReg will be loaded with this request's data
            // - In the next cycle, faSearchBusy will be TRUE and arbiter skips this port

            case (searchState[p])
                FA_SEARCH_IDLE: begin
                    // Start search when registered grant arrives (one cycle after actual grant)
                    // Only LSU ports do FA search, MSHR ports use direct index
                    // IMPORTANT: Check portInRegTagStg[p] (requester number) not p (physical port)!
                    // portInRegTagStg[p] tells which requester (0=load, 1=store, 2+=MSHR) is on this port

                    // ========================================================
                    // CACHED HIT DETECTION - Check BEFORE grant requirement
                    // ========================================================
                    // For cached hits, we can return results without waiting for a new grant
                    // because we already have the data from a previous search.
                    // currentReqTag and hasPendingLsuReq were computed at loop start.

`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                    // Debug: trace cached hit check
                    if (p == 0 && hasPendingLsuReq && searchFoundHit[p]) begin
                        $display("FA_CACHED_CHECK[%0d]: currentReqTag=0x%h, searchTag=0x%h, foundHit=%b, match=%b",
                            p, currentReqTag, searchTag[p], searchFoundHit[p],
                            (currentReqTag == searchTag[p]));
                    end
`endif

                    // CACHED HIT: If there's a pending LSU request that matches
                    // the cached search result, return hit immediately
                    if (hasPendingLsuReq && searchFoundHit[p] && (currentReqTag == searchTag[p])) begin
                        // Same address as cached hit - return cached result immediately!
                        searchComplete[p] = TRUE;
                        nextSearchState[p] = FA_SEARCH_IDLE;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                        $display("FA_SEARCH[%0d]: CACHED HIT (no grant)! tag=0x%h, instant complete", p, currentReqTag);
`endif
                    end
                    // Original path: requires registered grant
                    else if (portInRegGrantTagStg[p] && portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                        if (p == 0) begin
                            $display("FA_IDLE[%0d]: grantReg=%b, requester=%0d, tagWE=%b, isVictim=%b, isFlush=%b, newTag=0x%h, oldTag=0x%h, foundHit=%b",
                                p, portInRegGrantTagStg[p], portInRegTagStg[p],
                                muxInReg[p].tagWE, muxInReg[p].isVictimEviction, muxInReg[p].isFlushReq,
                                newFaTag, searchTag[p], searchFoundHit[p]);
                        end
`endif
                        // Check if this is a tag read (not a write from MSHR)
                        if (!muxInReg[p].tagWE && !muxInReg[p].isVictimEviction && !muxInReg[p].isFlushReq) begin
                            // newFaTag computed at loop start, check for cached hit result
                            // searchTag[p] holds the tag from the previous search
                            // searchFoundHit[p] is TRUE if previous search found a hit
                            //
                            // For CACHED HIT: Don't require current grant!
                            // The registered grant proves there was a valid request.
                            // Due to combinational logic ordering, the arbiter may not have
                            // computed the new grant yet when the FSM runs. For cached hits,
                            // we can safely return the result without a new grant.

                            if (newFaTag == searchTag[p] && searchFoundHit[p]) begin
                                // Same address as cached hit - return cached result immediately!
                                // This handles replayed loads that hit the same address.
                                searchComplete[p] = TRUE;
                                nextSearchState[p] = FA_SEARCH_IDLE;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                                $display("FA_SEARCH[%0d]: CACHED HIT (with grant)! tag=0x%h, instant complete", p, newFaTag);
`endif
                            end
                            else begin
                                // New address (different from cached) - start FA search
                                // The registered grant (portInRegGrantTagStg[p]) proves we have a
                                // valid request captured in muxInReg[p]. No need to wait for
                                // another grant - start the search immediately.
                                nextSearchState[p] = FA_SEARCH_READ_ROW;
                                nextSearchRow[p] = '0;  // Start from row 0
                                // Keep busy TRUE during FSM transition
                                searchBusy[p] = TRUE;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                                $display("FA_COMB[%0d] cycle=%0d: Starting NEW search nextState=%0d",
                                    p, debugCycleCount, nextSearchState[p]);
`endif
                            end
                        end
                    end
                end

                FA_SEARCH_READ_ROW: begin
                    searchBusy[p] = TRUE;

                    // Tag array output is NOW available (indexed in previous cycle)
                    // Do comparison immediately - this is MemoryTagAccessStage timing!
                    // Compare tags for all ways in current row
                    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                        // Compare stored 18-bit tag with the upper 18 bits of searchTag
                        // searchTag[FA_DCACHE_TAG_BIT_WIDTH-1:DCACHE_INDEX_BIT_WIDTH] extracts addr[21:4]
                        // which matches the 18-bit tag stored in the array
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                        // Debug: trace FA search comparison (only for port 0 to reduce noise)
                        if (p == 0 && way == 0 && searchRow[p] == 0) begin
                            $display("FA_SEARCH[%0d] row=%0d: searchTag=0x%h, reconstructed={tag,row}=0x%h",
                                p, searchRow[p], searchTag[p], {tagArrayDataOutTmp[0][p], searchRow[p]});
                            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                $display("  way[%0d]: valid=%b, storedTag=0x%h, reconstructed=0x%h, match=%b",
                                    w, tagArrayValidOutTmp[w][p], tagArrayDataOutTmp[w][p],
                                    {tagArrayDataOutTmp[w][p], searchRow[p]},
                                    ({tagArrayDataOutTmp[w][p], searchRow[p]} == searchTag[p]));
                            end
                        end
`endif
                        // FA comparison: reconstruct full FA tag from stored tag + row index
                        // storedTag (18 bits) + row (1 bit) = FA tag (19 bits)
                        if (tagArrayValidOutTmp[way][p] &&
                            {tagArrayDataOutTmp[way][p], searchRow[p]} == searchTag[p]) begin
                            rowHasHit[p] = TRUE;
                            rowHitWay[p] = way;
                        end
                        // Track first invalid slot
                        if (!tagArrayValidOutTmp[way][p] && !rowHasInvalid[p] && !searchFoundInvalid[p]) begin
                            rowHasInvalid[p] = TRUE;
                            rowFirstInvalidWay[p] = way;
                        end
                    end

                    // Decide next state based on comparison result
                    if (rowHasHit[p] || searchFoundHit[p]) begin
                        // Hit found (either this row or earlier)
                        // Signal completion NOW so dcReadHit is valid in MemoryTagAccessStage
                        // This is the same cycle as MemTagAccess (READ_ROW), so timing is correct!
                        searchComplete[p] = TRUE;
                        nextSearchState[p] = FA_SEARCH_COMPLETE;
                    end
                    else if (searchRow[p] == DCACHE_INDEX_NUM - 1) begin
                        // Last row checked, search complete (miss)
                        searchComplete[p] = TRUE;  // Signal completion even for miss
                        nextSearchState[p] = FA_SEARCH_COMPLETE;
                    end
                    else begin
                        // Continue to next row - index next row NOW so output available next cycle
                        // (handled by tag array index logic using searchRow)
                        nextSearchState[p] = FA_SEARCH_CHECK_ROW;
                        nextSearchRow[p] = searchRow[p] + 1;
                    end
                end

                FA_SEARCH_CHECK_ROW: begin
                    // Secondary comparison for multi-row search (row 1+)
                    // Tag array output from next row is available
                    searchBusy[p] = TRUE;

                    // Compare tags for all ways in current row
                    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                        // Debug: trace FA search comparison (only for port 0 to reduce noise)
                        if (p == 0 && way == 0) begin
                            $display("FA_SEARCH[%0d] row=%0d: searchTag=0x%h, reconstructed={tag,row}=0x%h",
                                p, searchRow[p], searchTag[p], {tagArrayDataOutTmp[0][p], searchRow[p]});
                            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                $display("  way[%0d]: valid=%b, storedTag=0x%h, reconstructed=0x%h, match=%b",
                                    w, tagArrayValidOutTmp[w][p], tagArrayDataOutTmp[w][p],
                                    {tagArrayDataOutTmp[w][p], searchRow[p]},
                                    ({tagArrayDataOutTmp[w][p], searchRow[p]} == searchTag[p]));
                            end
                        end
`endif
                        // FA comparison: reconstruct full FA tag from stored tag + row index
                        // storedTag (18 bits) + row (1 bit) = FA tag (19 bits)
                        if (tagArrayValidOutTmp[way][p] &&
                            {tagArrayDataOutTmp[way][p], searchRow[p]} == searchTag[p]) begin
                            rowHasHit[p] = TRUE;
                            rowHitWay[p] = way;
                        end
                        // Track first invalid slot
                        if (!tagArrayValidOutTmp[way][p] && !rowHasInvalid[p] && !searchFoundInvalid[p]) begin
                            rowHasInvalid[p] = TRUE;
                            rowFirstInvalidWay[p] = way;
                        end
                    end

                    // Decide next state
                    if (rowHasHit[p] || searchFoundHit[p]) begin
                        // Hit found
                        searchComplete[p] = TRUE;
                        nextSearchState[p] = FA_SEARCH_COMPLETE;
                    end
                    else if (searchRow[p] == DCACHE_INDEX_NUM - 1) begin
                        // Last row checked, search complete (miss)
                        searchComplete[p] = TRUE;
                        nextSearchState[p] = FA_SEARCH_COMPLETE;
                    end
                    else begin
                        // Continue to next row
                        nextSearchRow[p] = searchRow[p] + 1;
                        // Stay in CHECK_ROW for subsequent rows
                    end
                end

                FA_SEARCH_COMPLETE: begin
                    searchBusy[p] = TRUE;  // Keep busy to maintain hold on lsuCacheGrtReg

                    // Compute MSHR conflict inline (since mshrConflict is computed later in always_comb)
                    // This uses the same logic as the main mshrConflict computation at line ~1103
                    inlineReqFaTag = ToFaTag({muxInReg[p].tagDataIn, muxInReg[p].indexIn, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}});
                    pendingMshrConflict_complete = FALSE;
                    for (int m = 0; m < MSHR_NUM; m++) begin
                        inlineMshrFaTag = ToFaTag(port.mshrAddr[m]);
                        if (port.mshrValid[m] &&
                            inlineReqFaTag == inlineMshrFaTag &&
                            port.mshrPhase[m] != MSHR_PHASE_MISS_HANDLING_COMPLETE) begin
                            pendingMshrConflict_complete = TRUE;
                        end
                    end

                    // Stay in COMPLETE state while there's a hit and MSHR conflict is active.
                    // This keeps muxInReg held so we can retry when conflict clears.
                    if (searchFoundHit[p] && pendingMshrConflict_complete) begin
                        // Hit but MSHR conflict still active - stay in COMPLETE state
                        // Do NOT transition to IDLE, do NOT signal complete
                        // nextSearchState[p] stays as searchState[p] (default set earlier)
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                        $display("FA_COMPLETE[%0d]: WAITING for mshrConflict to clear, searchFoundHit=%b", p, searchFoundHit[p]);
`endif
                    end
                    else if (searchFoundHit[p] && !pendingMshrConflict_complete) begin
                        // Hit and MSHR conflict cleared - NOW signal completion
                        searchComplete[p] = TRUE;
                        nextSearchState[p] = FA_SEARCH_IDLE;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                        $display("FA_COMPLETE[%0d]: mshrConflict CLEARED, signaling hit complete", p);
`endif
                    end
                    else begin
                        // Miss (!searchFoundHit) or cached hit shortcut (cachedHitPending)
                        // Signal complete for MSHR allocation or cached data delivery
                        if (!searchFoundHit[p] || cachedHitPending[p]) begin
                            searchComplete[p] = TRUE;
                        end
                        nextSearchState[p] = FA_SEARCH_IDLE;
                    end
                end

                default: begin
                    nextSearchState[p] = FA_SEARCH_IDLE;
                end
            endcase
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            // Debug: print final nextSearchState at end of each FSM iteration
            if (p == 0 && nextSearchState[0] != FA_SEARCH_IDLE) begin
                $display("FA_COMB_END[%0d] cycle=%0d: nextState=%0d", p, debugCycleCount, nextSearchState[0]);
            end
`endif
        end

        //
        // stage:   | ADDR    | D$TAG    | D$DATA   |
        // process: | arbiter |          |          |
        //          | tag-in  | tag-out  |          |
        //          |         | hit/miss |          |
        //          |         | data-in  | data-out |
        //          |         | repl-in  | repl-out |
        //
        // Pipeline regs between ADDR<>D$TAG:   portInRegTagStg, portOutRegTagStg, muxInReg
        // Pipeline regs between D$TAG<>D$DATA: portOutRegDataStg
        //

        // --- Address calculation stage (ADDR, MemoryExecutionStage).
        // Tag array inputs
        // For FA search: Use searchRow instead of address-derived index during search
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            portIn = port.cacheArrayInSel[p];
            port.tagArrayWE[p]       = muxIn[ portIn ].tagWE;
            port.tagArrayWriteWay[p] = muxIn[ portIn ].evictWay;
            port.tagArrayDataIn[p]   = muxIn[ portIn ].tagDataIn;
            port.tagArrayValidIn[p]  = muxIn[ portIn ].tagValidIn;

            // FA Search: Override index to iterate through all rows
            // IMPORTANT: For LSU requests in IDLE state, we need to index row 0 NOW
            // (when grant is received) so the output is available next cycle (READ_ROW).
            // This aligns FA search timing with the pipeline (MemTagAccess expects result).
            // CRITICAL: Only override for LSU requests (portIn < LSU_PORT_NUM), NOT MSHR!
            // NOTE: Tag array has 1-cycle latency. We must index NEXT row in current cycle
            // so the data is available for comparison in the NEXT state.
            if (portIn < DCACHE_LSU_PORT_NUM &&
                (searchState[p] == FA_SEARCH_READ_ROW || searchState[p] == FA_SEARCH_CHECK_ROW)) begin
                // During active search (LSU only), index the NEXT row we'll compare
                // (nextSearchRow is computed in the FSM based on current comparison results)
                port.tagArrayIndexIn[p] = nextSearchRow[p];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                if (port.tagArrayWE[p]) begin
                    $display("TAG_WRITE[%0d]: FA_SEARCH override! portIn=%0d, searchRow=%0d, way=%0d, tag=0x%h",
                        p, portIn, searchRow[p], port.tagArrayWriteWay[p], port.tagArrayDataIn[p]);
                end
`endif
            end
            else if (portIn < DCACHE_LSU_PORT_NUM &&
                     searchState[p] == FA_SEARCH_COMPLETE && portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
                // COMPLETE state for LSU requests - maintain hit row for data readout
                // searchHitRow is registered from CHECK_ROW when hit was found
                // searchRow also holds the row where we transitioned to COMPLETE
                port.tagArrayIndexIn[p] = searchFoundHit[p] ? searchHitRow[p] : searchRow[p];
            end
            else if (searchState[p] == FA_SEARCH_IDLE && port.cacheArrayInGrant[p] &&
                     port.cacheArrayInSel[p] < DCACHE_LSU_PORT_NUM) begin
                // LSU request granted in IDLE - start indexing row 0 immediately
                // This is the same cycle as MemExec, output will be available in READ_ROW (MemTagAccess)
                port.tagArrayIndexIn[p] = '0;  // Row 0
            end
            else begin
                // Normal operation (MSHR writes, etc.) use address-derived index
                port.tagArrayIndexIn[p] = muxIn[ portIn ].indexIn;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                if (port.tagArrayWE[p] && portIn >= DCACHE_LSU_PORT_NUM) begin
                    $display("TAG_WRITE[%0d]: MSHR portIn=%0d, index=%0d, way=%0d, tag=0x%h",
                        p, portIn, muxIn[portIn].indexIn, port.tagArrayWriteWay[p], port.tagArrayDataIn[p]);
                end
`endif
            end
        end

        // --- Tag access stage (D$TAG, MemoryTagAccessStage).
        // (tagArrayDataOutTmp and tagArrayValidOutTmp are assigned early, before FA search FSM)

        // Pre-compute MSHR FA tags (once, not in nested loop)
        for (int m = 0; m < MSHR_NUM; m++) begin
            mshrFaTag[m] = ToFaTag(port.mshrAddr[m]);
        end

        // Hit/miss detection
        // For FA: LSU ports use search results, MSHR ports use direct comparison
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            mshrConflict[p] = FALSE;
            mshrReadHit[p] = FALSE;
            mshrAddrHit[p] = FALSE;
            mshrAddrHitMSHRID[p] = '0;
            mshrReadData[p] = '0;

            // Pre-compute request FA tag for this port
            reqFaTag[p] = ToFaTag({muxInReg[p].tagDataIn, muxInReg[p].indexIn, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}});

            // MSHR conflict detection
            // For FA: Compare full address (tag+index combined), not just index
            for (int m = 0; m < MSHR_NUM; m++) begin
                if (port.mshrValid[m] && reqFaTag[p] == mshrFaTag[m]) begin
                    // BUG FIX: Don't set mshrConflict when MSHR is at MISS_HANDLING_COMPLETE (phase 18).
                    // At this phase, data is already in cache and load should access cache directly.
                    // Setting mshrConflict here would cause deadlock: load can't access cache,
                    // MSHR can't become invalid without load completing.
                    if (port.mshrPhase[m] != MSHR_PHASE_MISS_HANDLING_COMPLETE) begin
                        mshrConflict[p] = TRUE;
                    end

                    // When request addr hits mshr,
                    // 1. the mshr allocator load must bypass data from MSHR,
                    // 2. other loads can bypass data from MSHR if possible.
                    // To bypass data from MSHR.
                    if (port.mshrPhase[m] >= MSHR_PHASE_MISS_WRITE_CACHE_REQUEST) begin
                        mshrReadHit[p] = TRUE;
                    end
                    mshrAddrHit[p] = TRUE;
                    mshrAddrHitMSHRID[p] = m;
                    mshrReadData[p] = portMSHRData[m];
                end
            end
`ifdef RSD_FUNCTIONAL_SIMULATION
            // Debug: show MSHR comparison for port 0 when there's an active request
            if (p == 0 && portInRegGrantTagStg[p] && portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
                $display("MSHR_CHECK[%0d]: reqTag=0x%h, mshrAddrHit=%b, mshrConflict=%b",
                    p, reqFaTag[p], mshrAddrHit[p], mshrConflict[p]);
                for (int m = 0; m < MSHR_NUM; m++) begin
                    $display("  MSHR[%0d]: valid=%b, phase=%0d, tag=0x%h, match=%b",
                        m, port.mshrValid[m], port.mshrPhase[m], mshrFaTag[m],
                        (port.mshrValid[m] && reqFaTag[p] == mshrFaTag[m]));
                end
            end
`endif

            repHitWay[p] = '0;
            repIsHit[p] = FALSE;

            // Hit detection differs for LSU requests (FA search) vs MSHR requests (direct index)
            // IMPORTANT: Check portInRegTagStg[p] (requester type), not p (physical port)!
            // portInRegTagStg[p] tells which requester (0=load, 1=store, 2+=MSHR) is on this port
            // For LSU requests: Compute FA hit (combinational from current CHECK_ROW + registered from earlier)
            // faHit[p] is used for hit detection, faHitWay[p] for way selection
            faHit[p] = rowHasHit[p] || searchFoundHit[p];
            faHitWay[p] = rowHasHit[p] ? rowHitWay[p] : searchHitWay[p];

            if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
                // LSU requests: Use FA search results
                // Hit detection: TRUE when hit found AND there's an active load request
                // IMPORTANT: Only report hit when searchComplete is TRUE (fresh search complete
                // or cached hit detected this cycle), NOT just because searchFoundHit is registered.
                // searchComplete is combinational and only TRUE during the cycle when we're
                // actually delivering a hit result.
                if (searchComplete[p] && faHit[p] && !mshrConflict[p]) begin
                    repIsHit[p] = TRUE;
                    repHitWay[p] = faHitWay[p];
                end
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                // Debug: trace hit detection logic
                if (searchComplete[p] || searchFoundHit[p]) begin
                    $display("HIT_LOGIC[%0d]: searchComplete=%b, searchFoundHit=%b, faHit=%b, mshrConflict=%b, repIsHit=%b, state=%0d",
                        p, searchComplete[p], searchFoundHit[p], faHit[p], mshrConflict[p], repIsHit[p], searchState[p]);
                end
`endif
                // Set tagHit for output (used by downstream logic)
                // Only signal hit when searchComplete is TRUE
                for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                    tagHit[way][p] = (way == faHitWay[p]) && searchComplete[p] && faHit[p] && !mshrConflict[p];
                end
            end
            else begin
                // MSHR requests: Use single-cycle tag comparison (direct index access)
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
        end

        // Tag array outputs
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                muxTagOut[r].tagDataOut[w] = tagArrayDataOutTmp[w][ portOutRegTagStg[r] ];
                muxTagOut[r].tagValidOut[w] = tagArrayValidOutTmp[w][ portOutRegTagStg[r] ];
            end
            muxTagOut[r].tagHit = repIsHit[portOutRegTagStg[r]];
            muxTagOut[r].mshrConflict = mshrConflict[ portOutRegTagStg[r] ];
            muxTagOut[r].mshrReadHit = mshrReadHit[ portOutRegTagStg[r] ];
            muxTagOut[r].mshrAddrHit = mshrAddrHit[ portOutRegTagStg[r] ];
            muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[ portOutRegTagStg[r] ];
            muxTagOut[r].mshrReadData = mshrReadData[ portOutRegTagStg[r] ];
        end


        // Data array inputs
        // For FA: Use search hit row for data access when search found a hit
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            port.dataArrayDataIn[p]    = muxInReg[p].dataDataIn;
            port.dataArrayDirtyIn[p]   = muxInReg[p].dataDirtyIn;
            port.dataArrayWriteWay[p]  = muxInReg[p].tagWE ? muxInReg[p].evictWay : repHitWay[p];

            // If dataArrayDoesReadEvictedWay is valid, instead of a way of dataArrayReadWay,
            // a way specified by a replacement algorithm is read for eviction.
            // For FA search hits, NEVER use evicted way - always use the hit way
            if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM && searchFoundHit[p]) begin
                port.dataArrayDoesReadEvictedWay[p] = FALSE;  // Use hit way, not evicted way
            end
            else begin
                port.dataArrayDoesReadEvictedWay[p] = muxInReg[p].isVictimEviction;
            end

            // For FA search: Set data array read way when hit is found
            // CRITICAL: When searchFoundHit is TRUE, use the cached hit way!
            // This handles hits found in previous rows (e.g., hit in row 0 during READ_ROW,
            // now in CHECK_ROW reading row 1 but need data from row 0)
            if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM && searchFoundHit[p]) begin
                // Hit was found in a previous cycle - use cached hit way
                port.dataArrayReadWay[p] = searchHitWay[p];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                $display("DATA_ARRAY_WAY[%0d]: searchFoundHit branch, readWay=%0d, state=%0d",
                    p, searchHitWay[p], searchState[p]);
`endif
            end
            else if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM &&
                (searchState[p] == FA_SEARCH_READ_ROW || searchState[p] == FA_SEARCH_CHECK_ROW) && rowHasHit[p]) begin
                // Hit found in CURRENT row - use current row's hit way
                port.dataArrayReadWay[p] = rowHitWay[p];
            end
            else begin
                port.dataArrayReadWay[p] = repHitWay[p];
            end

            port.dataArrayByteWE_In[p] = muxInReg[p].dataByteWE;
            port.dataArrayWE[p] =
                muxInReg[p].dataWE || (muxInReg[p].dataWE_OnTagHit && repIsHit[p]);

            // FA Search: Use search row for data array read during search (same as tag array)
            // This ensures data is available when search completes
            // Check requester type, not physical port number
            // CRITICAL: When hit is found, immediately switch to reading hit row's data!
            if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM && searchFoundHit[p]) begin
                // Hit already found (either current cycle or previous cycle)
                // Read data from the row where hit was found
                port.dataArrayIndexIn[p] = searchHitRow[p];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                $display("DATA_ARRAY_READ[%0d]: searchFoundHit branch, portInReg=%0d, hitRow=%0d, hitWay=%0d, state=%0d",
                    p, portInRegTagStg[p], searchHitRow[p], searchHitWay[p], searchState[p]);
`endif
            end
            else if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM &&
                (searchState[p] == FA_SEARCH_READ_ROW || searchState[p] == FA_SEARCH_CHECK_ROW)) begin
                // Still searching, no hit found yet - read data from current search row
                port.dataArrayIndexIn[p] = searchRow[p];
            end
            else if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM &&
                     searchState[p] == FA_SEARCH_COMPLETE) begin
                // In COMPLETE state (should be a miss if we get here, since searchFoundHit handled above)
                // Use muxInReg index for MSHR operations
                port.dataArrayIndexIn[p] = muxInReg[p].indexIn;
            end
            else begin
                // Normal operation (MSHR, or FA miss, or non-search)
                port.dataArrayIndexIn[p] = muxInReg[p].indexIn;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                if (p < DCACHE_LSU_PORT_NUM && searchFoundHit[p]) begin
                    $display("DATA_ARRAY_READ[%0d]: ELSE branch despite searchFoundHit! portInReg=%0d, state=%0d",
                        p, portInRegTagStg[p], searchState[p]);
                end
`endif
            end
        end

        // 置き換え情報の更新 (Replacement info update)
        // For FA: Use search hit row for LRU update when FA hit
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            isReplSameIndex[p] = FALSE;

            // Determine the actual index being used for this port
            // Check requester type, not physical port number
            if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM && searchComplete[p] && searchFoundHit[p]) begin
                replActualIndex[p] = searchHitRow[p];
            end
            else begin
                replActualIndex[p] = muxInReg[p].indexIn;
            end

            for (int i = 0; i < p; i++) begin
                // Check requester type, not physical port number
                if (portInRegTagStg[i] < DCACHE_LSU_PORT_NUM && searchComplete[i] && searchFoundHit[i]) begin
                    replOtherIndex[i] = searchHitRow[i];
                end
                else begin
                    replOtherIndex[i] = muxInReg[i].indexIn;
                end
                if (replOtherIndex[i] == replActualIndex[p]) begin
                    isReplSameIndex[p] = TRUE;
                end
            end

            port.replArrayIndexIn[p] = replActualIndex[p];
            port.replArrayDataIn[p] = 0;
            if (isReplSameIndex[p]) begin
                port.replArrayWE[p] = FALSE;
            end
            else begin
                if (muxInReg[p].tagWE) begin
                    // 書き込み時は追い出し対象のウェイを渡す
                    port.replArrayWE[p] = TRUE;
                    port.replArrayDataIn[p] = muxInReg[p].evictWay;
                end
                else if (muxInReg[p].isVictimEviction) begin
                    // MSHR からの victim 読み出し時は，置き換え情報の読み出し
                    port.replArrayWE[p] = FALSE;    
                end
                else begin
                    // ヒット時はヒットしたウェイを渡す
                    port.replArrayWE[p] = repIsHit[p];
                    port.replArrayDataIn[p] = repHitWay[p];
                end
            end
        end


        // ---Data array access stage (D$DATA, MemoryAccessStage).
        // Data array outputs
        dataArrayDataOutTmp = port.dataArrayDataOut;
        dataArrayDirtyOutTmp = port.dataArrayDirtyOut;
        replArrayDataOutTmp = port.replArrayDataOut;
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            muxDataOut[r].dataDataOut = dataArrayDataOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].dataDirtyOut = dataArrayDirtyOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].replDataOut = replArrayDataOutTmp[ portOutRegDataStg[r] ];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            // Debug: trace data routing when FA search complete for LSU ports
            if (r < DCACHE_LSU_PORT_NUM && searchComplete[portOutRegTagStg[r]]) begin
                $display("MUX_DATA[r=%0d]: portOutReg={tag=%0d,data=%0d}, searchState[%0d]=%0d, data=0x%08x",
                    r, portOutRegTagStg[r], portOutRegDataStg[r],
                    portOutRegTagStg[r], searchState[portOutRegTagStg[r]],
                    dataArrayDataOutTmp[ portOutRegDataStg[r] ]);
            end
`endif
        end
    end

    // Output to each port.
    always_comb begin
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            port.lsuMuxTagOut[r] = muxTagOut[r];
            port.lsuMuxDataOut[r] = muxDataOut[r];
            // FA Search signals - route from the physical port assigned to this request
            // portOutRegTagStg[r] tells which physical port was assigned to request r
            // IMPORTANT: Use REGISTERED state to avoid combinational loop!
            port.faSearchBusy[r] = (searchState[portOutRegTagStg[r]] != FA_SEARCH_IDLE);
            port.faSearchComplete[r] = searchComplete[portOutRegTagStg[r]];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            // Debug: trace faSearchBusy assignment
            if (r == 0 && (searchState[0] != FA_SEARCH_IDLE || searchState[1] != FA_SEARCH_IDLE)) begin
                $display("MUX_BUSY[%0d]: portOutRegTagStg=%0d, searchState[0]=%0d, searchState[1]=%0d, faSearchBusy=%b",
                    r, portOutRegTagStg[r], searchState[0], searchState[1], port.faSearchBusy[r]);
            end
`endif
            // FA cache hit signals - route from the physical port assigned to this request
            // portOutRegTagStg[r] tells which physical port was assigned to request r
            port.faLsuHitDetected[r] = searchComplete[portOutRegTagStg[r]] && searchFoundHit[portOutRegTagStg[r]];
            port.faLsuHitRow[r] = searchHitRow[portOutRegTagStg[r]];
            port.faLsuHitWay[r] = searchHitWay[portOutRegTagStg[r]];
        end
        for (int r = 0; r < MSHR_NUM; r++) begin
            port.mshrCacheMuxTagOut[r] = muxTagOut[r + DCACHE_LSU_PORT_NUM];
            port.mshrCacheMuxDataOut[r] = muxDataOut[r + DCACHE_LSU_PORT_NUM];
        end

        // Physical-port-indexed FA search busy (for arbiter)
        // The arbiter iterates over physical ports, not logical ports
        // IMPORTANT: Use REGISTERED state, not combinational searchBusy!
        // Using combinational searchBusy causes a loop: set busy -> arbiter revokes grant ->
        // FSM re-evaluates -> no grant -> don't transition -> busy back to 0
        // Using registered state breaks the loop: state is stable, arbiter grants,
        // FSM transitions, NEXT cycle state becomes busy.
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            port.faSearchBusyPhysical[p] = (searchState[p] != FA_SEARCH_IDLE);
        end
    end

endmodule : FaDCacheArrayPortMultiplexer


//
// Tag/data/dirty bits array.
//
module FaDCacheArray(DCacheIF.DCacheArray port);
    // Data array signals
    logic dataArrayWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic dataArrayByteWE[DCACHE_LINE_BYTE_NUM][DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath dataArrayIndex[DCACHE_ARRAY_PORT_NUM];
    BytePath        dataArrayIn[DCACHE_LINE_BYTE_NUM][DCACHE_ARRAY_PORT_NUM];
    BytePath        dataArrayOut[DCACHE_LINE_BYTE_NUM][DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDirtyIn[DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDirtyOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayReadWayReg[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayReadWay[DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDoesReadEvictedWayReg[DCACHE_ARRAY_PORT_NUM];

    // *** Hack for Synplify...
    DCacheByteEnablePath dataArrayByteWE_Tmp[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath dataArrayInTmp[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath dataArrayOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

    // Tag array signals
    logic tagArrayWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath tagArrayIndex[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayIn[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    // Temporal signals for Vivado
    logic [$bits(DCacheTagValidPath)-1:0] tagArrayOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

    // Replacement array signals
    logic replArrayWE[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath replArrayWE_Flat[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath replArrayIndex[DCACHE_ARRAY_PORT_NUM];
    logic replArrayIn[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath replArrayInFlat[DCACHE_ARRAY_PORT_NUM];
    logic replArrayOut[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath replArrayOutFlat[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath replArrayResult[DCACHE_ARRAY_PORT_NUM];

    // Reset signals
    DCacheIndexPath rstIndex;

    always_ff @(posedge port.clk) begin
        if (port.rstStart)
            rstIndex <= '0;
        else
            rstIndex <= rstIndex + 1;

        // データアレイから読み出した後に選択する way は1サイクル前にくるので FF につんでおく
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


    generate
        for (genvar way = 0; way < DCACHE_WAY_NUM; way++) begin
            // Data array instance
            for (genvar i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
                BlockTrueDualPortRAM #(
                    .ENTRY_NUM( DCACHE_INDEX_NUM ),
                    .ENTRY_BIT_SIZE( $bits(BytePath) )
                    //.PORT_NUM( DCACHE_ARRAY_PORT_NUM )
                ) dataArray (
                    .clk( port.clk ),
                    .we( dataArrayByteWE[i][way] ),
                    .rwa( dataArrayIndex ),
                    .wv( dataArrayIn[i] ),
                    .rv( dataArrayOut[i][way] )
                );
            end

            // Dirty array instance
            // The dirty array is synchronized with the data array.
            BlockTrueDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( 1 )
                //.PORT_NUM( DCACHE_ARRAY_PORT_NUM )
            ) dirtyArray (
                .clk( port.clk ),
                .we( dataArrayWE[way] ),
                .rwa( dataArrayIndex ),
                .wv( dataArrayDirtyIn ),
                .rv( dataArrayDirtyOut[way] )
            );

            // Tag array instance
            BlockTrueDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( $bits(DCacheTagValidPath) )
                //.PORT_NUM( DCACHE_ARRAY_PORT_NUM )
            ) tagArray (
                .clk( port.clk ),
                .we( tagArrayWE[way] ),
                .rwa( tagArrayIndex ),
                .wv( tagArrayIn ),
                .rv( tagArrayOutTmp[way] )
            );
        end

        // Replacement array instance
        // This array is not used when the number of ways is oen.
        for (genvar i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
            BlockTrueDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE(1)
                //.PORT_NUM( DCACHE_ARRAY_PORT_NUM )
            ) replArray (
                .clk( port.clk ),
                .we( replArrayWE[i] ),
                .rwa( replArrayIndex ),
                .wv( replArrayIn[i] ),
                .rv( replArrayOut[i] )
            );
        end
    endgenerate


    always_comb begin

        // Replacement signals
        //
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            replArrayIndex[p] = port.replArrayIndexIn[p];
            replArrayWE_Flat[p] = FaTreeLRU_CalcWriteEnable(port.replArrayWE[p], port.replArrayDataIn[p]);
            replArrayInFlat[p] = FaTreeLRU_CalcUpdatedState(port.replArrayDataIn[p]);
            // Since the replacement information is stored in a different array 
            // for each bit, the bit order is exchanged.
            for (int i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
                replArrayWE[i][p] = replArrayWE_Flat[p][i];
                replArrayIn[i][p] = replArrayInFlat[p][i];
                replArrayOutFlat[p][i] = replArrayOut[i][p];    
            end
            // Do not use the output of replArray
            replArrayResult[p] = (DCACHE_WAY_NUM == 1) ? 0 : FaTreeLRU_CalcEvictedWay(replArrayOutFlat[p]);
            port.replArrayDataOut[p] = replArrayResult[p];
        end

        // Data array signals
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayIndex[p] = port.dataArrayIndexIn[p];
            dataArrayDirtyIn[p] = port.dataArrayDirtyIn[p];
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                dataArrayWE[way][p] = (port.dataArrayWriteWay[p] == way) ? port.dataArrayWE[p] : FALSE;
            end
        end

        // *** Hack for Synplify...
        // Signals in an interface must be connected to temporal signals for avoiding
        // errors outputted by Synplify.
        dataArrayByteWE_Tmp = port.dataArrayByteWE_In;
        dataArrayInTmp = port.dataArrayDataIn;


        // *** Hack for Vivado...
        // Assign temporal signal from tagArray
        tagArrayOut = tagArrayOutTmp;

        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            for (int i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
                for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                    dataArrayByteWE[i][way][p] = dataArrayWE[way][p] && dataArrayByteWE_Tmp[p][i];
                end
                for (int b = 0; b < 8; b++) begin
                    dataArrayIn[i][p][b] = dataArrayInTmp[p][i*8 + b];
                    for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                        dataArrayOutTmp[way][p][i*8 + b] = dataArrayOut[i][way][p][b];
                    end
                end
            end
        end

        // Way select
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayReadWay[p] = 
                dataArrayDoesReadEvictedWayReg[p] ? replArrayResult[p] : dataArrayReadWayReg[p];
            port.dataArrayDataOut[p] = dataArrayOutTmp[dataArrayReadWay[p]][p];
            port.dataArrayDirtyOut[p] = dataArrayDirtyOut[dataArrayReadWay[p]][p];
        end


        // Tag signals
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

        // Reset
        if (port.rst) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                    for (int i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
                        dataArrayByteWE[i][way][p] = FALSE;
                    end
                    tagArrayWE[way][p] = FALSE;
                end
            end

            // Port 0 is used for reset.
            for (int i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
                for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                    dataArrayByteWE[i][way][0] = TRUE;
                end
                dataArrayIn[i][0] = 8'hcd;
            end
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                dataArrayWE[way][0] = TRUE;
            end
            dataArrayIndex[0] = rstIndex;
            dataArrayDirtyIn[0] = FALSE;

            tagArrayIndex[0] = rstIndex;
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                tagArrayWE[way][0] = TRUE;
            end
            tagArrayIn[0].tag = 0;
            tagArrayIn[0].valid = FALSE;

            replArrayIndex[0] = rstIndex;
            for (int i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
                replArrayWE[i][0] = TRUE;
                replArrayInFlat[0] = 0;
                replArrayIn[i][0] = 0;
            end
        end
    end

endmodule : FaDCacheArray

//
// Data cache main module.
//
module FaDCache(
    LoadStoreUnitIF.DCache lsu,
    CacheSystemIF.DCache cacheSystem,
    ControllerIF.DCache ctrl,
    RecoveryManagerIF.DCacheMissHandler recovery    // connected to DCacheMissHandler
);

    logic hit[DCACHE_LSU_PORT_NUM];
    logic missReq[DCACHE_LSU_PORT_NUM];
    PhyAddrPath missAddr[DCACHE_LSU_PORT_NUM];
    logic missIsUncachable[DCACHE_LSU_PORT_NUM];
    ActiveListIndexPath missActiveListPtr[DCACHE_LSU_PORT_NUM];


    // Tag array
    DCacheIF port(lsu.clk, lsu.rst, lsu.rstStart);

    FaDCacheController controller(port);

    FaDCacheArray array(port);
    FaDCacheArrayPortArbiter arrayArbiter(port);
    FaDCacheArrayPortMultiplexer arrayMux(port);

    FaDCacheMemoryReqPortArbiter memArbiter(port);
    FaDCacheMemoryReqPortMultiplexer memMux(port);

    FaDCacheMissHandler missHandler(port, recovery);


    // Stored data
    DCacheLinePath storedLineData;
    logic [DCACHE_LINE_BYTE_NUM-1:0] storedLineByteWE;

    // Pipeline registers
    //
    // ----------------------------->
    // ADDR  | D$TAG | D$DATA  | WB
    //       |       | D$REP-U |
    //       |  LSQ  |         |
    // Addresses are input to the tag array in the ADDR stage (MemoryExecutionStage).
    // D$REP-W is replacement information update
    //
    PhyAddrPath dcReadAddrRegTagStg[DCACHE_LSU_READ_PORT_NUM];
    PhyAddrPath dcReadAddrRegDataStg[DCACHE_LSU_READ_PORT_NUM];
    logic dcReadReqReg[DCACHE_LSU_READ_PORT_NUM];
    logic lsuCacheGrtReg[DCACHE_LSU_PORT_NUM];
    logic faSearchAnyActive;     // TRUE when any port is doing FA search (used to serialize searches)
    logic faSearchAnyComplete;   // TRUE when any port's FA search just completed (result valid)
    logic mshrNeedsCacheGrant;   // TRUE when any MSHR needs cache access (for stalling new FA searches)
    logic anyMissDetectedThisCycle; // TRUE when FA search completed with miss (MSHR being allocated)
    logic dcReadUncachableReg[DCACHE_LSU_READ_PORT_NUM];
    ActiveListIndexPath dcReadActiveListPtrReg[DCACHE_LSU_READ_PORT_NUM];

    logic dcWriteReqReg;
    PhyAddrPath dcWriteAddrReg;
    logic dcWriteUncachableReg;


    logic lsuLoadHasAllocatedMSHR[DCACHE_LSU_READ_PORT_NUM];
    MSHR_IndexPath lsuLoadMSHRID[DCACHE_LSU_READ_PORT_NUM];
    logic lsuStoreHasAllocatedMSHR[DCACHE_LSU_WRITE_PORT_NUM];
    MSHR_IndexPath lsuStoreMSHRID[DCACHE_LSU_WRITE_PORT_NUM];

    // Registered hit result for FA cache
    // The combinational 'hit' is only valid during FA_SEARCH_COMPLETE cycle.
    // This register holds the hit result until the pipeline consumes it.
    logic hitReg[DCACHE_LSU_READ_PORT_NUM];
    DCacheLinePath hitDataReg[DCACHE_LSU_READ_PORT_NUM];

    // MSHRからのLoad
    logic lsuMSHRAddrHit[DCACHE_LSU_READ_PORT_NUM];
    MSHR_IndexPath lsuMSHRAddrHitMSHRID[DCACHE_LSU_READ_PORT_NUM];
    logic lsuMSHRReadHit[DCACHE_LSU_READ_PORT_NUM];
    DCacheLinePath lsuMSHRReadData[DCACHE_LSU_READ_PORT_NUM];

    // MSHR conflict check for miss detection (uses stored address, not muxInReg)
    // This fixes the bug where muxInReg has a NEW request's address while miss
    // detection uses the OLD (stored) address, causing incorrect conflict checks.
    logic mshrConflictForMiss[DCACHE_LSU_PORT_NUM];

    //
    logic lsuMakeMSHRCanBeInvalidDirect[MSHR_NUM];

    // ============================================================
    // Global Victim Selection State (Invalid-First + Random)
    // ============================================================
    // Shadow copies of valid bits - registers for immediate access
    logic globalValidBits[DCACHE_INDEX_NUM][DCACHE_WAY_NUM];

    // LFSR for random victim selection (16-bit maximal-length)
    logic [15:0] lfsr;

    // Combinational victim selection outputs
    logic hasGlobalInvalid;
    DCacheIndexPath firstInvalidRow;
    DCacheWayPath firstInvalidWay;
    DCacheIndexPath globalVictimRow;
    DCacheWayPath globalVictimWay;

`ifndef RSD_SYNTHESIS
    `ifndef RSD_VIVADO_SIMULATION
        // Don't care these values, but avoiding undefined status in Questa.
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

    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                dcReadReqReg[i] <= FALSE;
                hitReg[i] <= FALSE;
                hitDataReg[i] <= '0;
            end
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                lsuCacheGrtReg[i] <= FALSE;
            end
            dcWriteReqReg <= '0;
            // Reset global victim selection state
            for (int row = 0; row < DCACHE_INDEX_NUM; row++) begin
                for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                    globalValidBits[row][way] <= FALSE;
                end
            end
            // Initialize LFSR with non-zero seed
            lfsr <= 16'hACE1;
        end
        else begin
            // For FA search: Hold ALL lsuCacheGrtReg during:
            // 1. Active FA search (READ_ROW, CHECK_ROW) - faSearchAnyActive
            // 2. Result delivery cycle (including cached hits) - faSearchAnyComplete
            // 3. Grant already captured (waiting for FA search to start) - lsuCacheGrtReg[i]
            //
            // BUG FIX: Also hold when lsuCacheGrtReg is already set!
            // The timing issue: grant is captured in cycle N, but FA search state
            // doesn't transition until cycle N+1. Without holding, we'd clear the
            // grant in cycle N+1 before FA search becomes visible via faSearchBusyPhysical.
            logic localFaSearchAnyActive;
            logic holdCond;
            localFaSearchAnyActive = port.faSearchBusyPhysical[0] || port.faSearchBusyPhysical[1];
            // Hold if: FA search active, OR FA search complete, OR grant already captured
            holdCond = localFaSearchAnyActive || faSearchAnyComplete || lsuCacheGrtReg[0] || lsuCacheGrtReg[1];
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            $display("GRT_CAPTURE t=%0t: faAct=%b, faComp=%b, holdCond=%b, grtReg[0]=%b->%b, grtReg[1]=%b->%b, portGrt0=%b, portGrt1=%b",
                $time, localFaSearchAnyActive, faSearchAnyComplete, holdCond,
                lsuCacheGrtReg[0], holdCond ? (port.lsuCacheGrt[0] ? 1'b1 : lsuCacheGrtReg[0]) : port.lsuCacheGrt[0],
                lsuCacheGrtReg[1], holdCond ? (port.lsuCacheGrt[1] ? 1'b1 : lsuCacheGrtReg[1]) : port.lsuCacheGrt[1],
                port.lsuCacheGrt[0], port.lsuCacheGrt[1]);
`endif
            // Grant register logic:
            // 1. Clear grant when FA search completes for this port
            // 2. During FA search: hold but allow capture of new grants
            // 3. Otherwise: follow arbiter grant
            // NOTE: We clear the grant during COMPLETE and DON'T capture new grants
            // during COMPLETE. This is because miss detection still uses the old address.
            // dcReadBusy is TRUE during COMPLETE so arbiter shouldn't give grants anyway.
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                if (i < DCACHE_LSU_READ_PORT_NUM && port.faSearchComplete[i]) begin
                    // FA search for this port just completed - CLEAR the grant
                    // Don't capture new grant - miss detection uses old address
                    lsuCacheGrtReg[i] <= FALSE;
                end
                else if (holdCond) begin
                    // Hold during FA search, but CAPTURE any new grants that arrive
                    if (port.lsuCacheGrt[i]) begin
                        lsuCacheGrtReg[i] <= TRUE;  // Capture new grant
                    end
                    // else: hold current value (implicit)
                end
                else begin
                    lsuCacheGrtReg[i] <= port.lsuCacheGrt[i];
                end
            end

            // Hold read request registers during active FA search (READ_ROW, CHECK_ROW)
            // During FA search, do NOT update address registers at all!
            // New requests are stalled (dcReadBusy=TRUE), they'll retry later.
            // BUG FIX: Previously, new requests would overwrite the address register
            // while an FA search was in progress, causing MSHR to be allocated with
            // wrong address (the new request's address instead of the searching load's).
            // BUG FIX 2: Also hold when grant is captured (same as lsuCacheGrtReg)!
            // Without this, dcReadReqReg is cleared before FA search starts, causing
            // miss detection to fail (missReq requires dcReadReqReg=TRUE).
            // NOTE: During faSearchAnyComplete, miss detection still uses the old
            // address. Don't capture new address until AFTER COMPLETE cycle.
            // BUG FIX 3: When a NEW grant arrives (port.lsuCacheGrt && !lsuCacheGrtReg),
            // ALWAYS capture the request. This is needed because faSearchAnyActive may
            // become TRUE in the same cycle (from always_comb), causing the hold to
            // trigger before dcReadReqReg is captured. The new grant indicates the
            // arbiter accepted the request, so we must capture it.
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                logic newGrantArrived;
                newGrantArrived = port.lsuCacheGrt[i] && !lsuCacheGrtReg[i];

                if (newGrantArrived) begin
                    // NEW grant just arrived - ALWAYS capture the request
                    dcReadReqReg[i] <= lsu.dcReadReq[i];
                    dcReadAddrRegTagStg[i] <= lsu.dcReadAddr[i];
                    dcReadUncachableReg[i] <= lsu.dcReadUncachable[i];
                    dcReadActiveListPtrReg[i] <= lsu.dcReadActiveListPtr[i];
                end
                else if (faSearchAnyActive || faSearchAnyComplete ||
                         lsuCacheGrtReg[0] || lsuCacheGrtReg[1]) begin
                    // HOLD all registers - don't capture new requests during FA search
                    // or when a grant is captured waiting for FA search to start.
                    // The request being searched has its address in the register,
                    // and miss detection needs that address for MSHR allocation.
                    // New requests will retry when dcReadBusy becomes FALSE.
                end
                else begin
                    dcReadReqReg[i] <= lsu.dcReadReq[i];
                    dcReadAddrRegTagStg[i] <= lsu.dcReadAddr[i];
                    dcReadUncachableReg[i] <= lsu.dcReadUncachable[i];
                    dcReadActiveListPtrReg[i] <= lsu.dcReadActiveListPtr[i];
                end
            end

            // Capture and hold FA search hit result
            // The combinational 'hit' is only valid during FA_SEARCH_COMPLETE cycle.
            // We need to register it so the pipeline can read it on subsequent cycles.
            // BUG FIX: Do NOT clear hitReg when a new grant arrives!
            // The previous load might still be in the pipeline and needs hitReg.
            // hitReg will be naturally overwritten when the new FA search completes.
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                if (port.faSearchComplete[i]) begin
                    // FA search just completed - capture the hit result
                    // This overwrites any previous result (which should be consumed by now)
                    hitReg[i] <= hit[i];
                    hitDataReg[i] <= port.lsuMuxDataOut[i].dataDataOut;
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                    $display("HITREG_CAPTURE[%0d]: faSearchComplete=1, hit=%b, capturing to hitReg", i, hit[i]);
`endif
                end
                // else: hold current value (implicit)
                // NOTE: We no longer clear hitReg on new grant - the old load
                // might still need it in its pipeline stage.
            end

            dcReadAddrRegDataStg <= dcReadAddrRegTagStg;

            // Hold write request registers during active FA search
            // Same fix as read path: don't update during FA search.
            // Also hold when grant is captured.
            if (faSearchAnyActive || faSearchAnyComplete ||
                lsuCacheGrtReg[0] || lsuCacheGrtReg[1]) begin
                // HOLD all registers - don't capture new requests during FA search
            end
            else begin
                dcWriteReqReg <= lsu.dcWriteReq;
                dcWriteAddrReg <= lsu.dcWriteAddr;
                dcWriteUncachableReg <= lsu.dcWriteUncachable;
            end

            // ============================================================
            // Global State Updates (moved from separate always_ff to fix multi-driver)
            // Update globalValidBits and LFSR
            // ============================================================
            // Update globalValidBits when tag array is written
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (port.tagArrayWE[p]) begin
                    globalValidBits[port.tagArrayIndexIn[p]][port.tagArrayWriteWay[p]]
                        <= port.tagArrayValidIn[p];
                end
            end

            // Update LFSR every cycle for random victim selection
            // 16-bit LFSR with taps at bits 16, 14, 13, 11 (maximal length)
            lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
        end
    end

    `RSD_STATIC_ASSERT(
        $bits(LSQ_BlockDataPath) <= $bits(DCacheLinePath),
        "The width of a DCache line must be same or greater than that of an LSQ block."
    );

    // ============================================================
    // Global Victim Selection (Combinational)
    // Priority: Invalid entries first (excluding MSHR-reserved), then Random
    // ============================================================

    // Helper: Check if entry (row, way) is reserved by any active MSHR
    logic entryReservedByMSHR[DCACHE_INDEX_NUM][DCACHE_WAY_NUM];

    always_comb begin
        // First, compute which entries are reserved by active MSHRs
        for (int row = 0; row < DCACHE_INDEX_NUM; row++) begin
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                entryReservedByMSHR[row][way] = FALSE;
                for (int m = 0; m < MSHR_NUM; m++) begin
                    // An entry is reserved if an MSHR is valid AND targets this entry
                    // (mshrReservedRow/Way come from FaDCacheMissHandler via interface)
                    if (port.mshrValid[m] &&
                        port.mshrReservedRow[m] == row[DCACHE_INDEX_BIT_WIDTH-1:0] &&
                        port.mshrReservedWay[m] == way[DCACHE_WAY_BIT_NUM-1:0]) begin
                        entryReservedByMSHR[row][way] = TRUE;
                    end
                end
            end
        end

        // Default: no invalid found
        hasGlobalInvalid = FALSE;
        firstInvalidRow = '0;
        firstInvalidWay = '0;

        // Scan for first invalid entry that is NOT reserved by MSHR
        for (int row = 0; row < DCACHE_INDEX_NUM; row++) begin
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                if (!globalValidBits[row][way] &&
                    !entryReservedByMSHR[row][way] &&
                    !hasGlobalInvalid) begin
                    hasGlobalInvalid = TRUE;
                    firstInvalidRow = row[DCACHE_INDEX_BIT_WIDTH-1:0];
                    firstInvalidWay = way[DCACHE_WAY_BIT_NUM-1:0];
                end
            end
        end

        // Final victim selection: Invalid-first (unreserved), then Random
        if (hasGlobalInvalid) begin
            globalVictimRow = firstInvalidRow;
            globalVictimWay = firstInvalidWay;
        end
        else begin
            // Random selection using LFSR when all entries are valid
            // lfsr[3] for row (1 bit), lfsr[2:0] for way (3 bits)
            globalVictimRow = lfsr[3 +: DCACHE_INDEX_BIT_WIDTH];
            globalVictimWay = lfsr[DCACHE_WAY_BIT_NUM-1:0];
        end
    end

    always_comb begin
        // Compute mshrNeedsCacheGrant FIRST, before it's used to gate lsuCacheReq.
        // Check if any MSHR needs cache access (to give MSHR priority)
        // MSHR needs cache access in VICTIM_REQUEST, MISS_WRITE_CACHE_REQUEST, FLUSH_VICTIM_REQEUST
        mshrNeedsCacheGrant = FALSE;
        for (int m = 0; m < MSHR_NUM; m++) begin
            if (port.mshrValid[m] &&
                (port.mshrPhase[m] == MSHR_PHASE_VICTIM_REQUEST ||
                 port.mshrPhase[m] == MSHR_PHASE_MISS_WRITE_CACHE_REQUEST ||
                 port.mshrPhase[m] == MSHR_PHASE_FLUSH_VICTIM_REQEUST)) begin
                mshrNeedsCacheGrant = TRUE;
            end
        end

        // Compute faSearchAnyComplete - TRUE when any FA search just completed.
        faSearchAnyComplete = FALSE;
        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            faSearchAnyComplete = faSearchAnyComplete || port.faSearchComplete[i];
        end

        // Detect if any FA search completed with a MISS this cycle.
        // When TRUE, an MSHR will be allocated next cycle. We must block new load requests
        // to prevent FA search from starting during the one-cycle MSHR allocation gap.
        // Use port.lsuMuxTagOut[i].tagHit to determine hit/miss - it comes from the multiplexer.
        anyMissDetectedThisCycle = FALSE;
        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            if (port.faSearchComplete[i]) begin
                $display("MISSDET_CHECK[%0d]: faComplete=%b, tagHit=%b, wouldBeMiss=%b",
                    i, port.faSearchComplete[i], port.lsuMuxTagOut[i].tagHit,
                    (port.faSearchComplete[i] && !port.lsuMuxTagOut[i].tagHit));
            end
`endif
            if (port.faSearchComplete[i] && !port.lsuMuxTagOut[i].tagHit) begin
                anyMissDetectedThisCycle = TRUE;
            end
        end
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
        // Post-loop debug: verify anyMissDetectedThisCycle is set correctly
        if (anyMissDetectedThisCycle) begin
            $display("MISSDET_RESULT: anyMissDetectedThisCycle=1 (miss detected this cycle)");
        end
`endif

        // --- In the address execution stage (MemoryExecutionStage)
        // Load request
        // Gate with mshrNeedsCacheGrant to give MSHR priority for cache access.
        // Also gate with anyMissDetectedThisCycle to prevent new requests during
        // the cycle when miss is detected (before MSHR is registered).
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            if (lsu.dcReadReq[i]) begin
                $display("LOAD_REQ[%0d]: addr=0x%h, mshrNeedsGrant=%b, anyMissDet=%b, faActive=%b, gated=%b, faComplete0=%b, faComplete1=%b",
                    i, lsu.dcReadAddr[i], mshrNeedsCacheGrant, anyMissDetectedThisCycle, faSearchAnyActive,
                    mshrNeedsCacheGrant || anyMissDetectedThisCycle,
                    port.faSearchComplete[0], port.faSearchComplete[1]);
            end
`endif
            port.lsuCacheReq[(i+DCACHE_LSU_READ_PORT_BEGIN)] = lsu.dcReadReq[i] && !mshrNeedsCacheGrant && !anyMissDetectedThisCycle;
            // Raw (un-gated) request for cached hit detection in FA search
            port.dcReadReqRaw[i] = lsu.dcReadReq[i];
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagWE = FALSE;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].indexIn = FaToIndexPartFromFullAddr(lsu.dcReadAddr[i]);
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagDataIn = FaToTagPartFromFullAddr(lsu.dcReadAddr[i]);
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagValidIn = TRUE;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDataIn = '0;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataByteWE = '0;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE = FALSE;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataWE_OnTagHit = FALSE;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].dataDirtyIn = FALSE;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].evictWay = '0;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isVictimEviction = FALSE;
            port.lsuMuxIn[(i+DCACHE_LSU_READ_PORT_BEGIN)].isFlushReq = FALSE;
        end

        // --- In the tag access stage (MemoryTagAccessStage)
        // Hit/miss detection
        // For normal hits: need both tagHit AND lsuCacheGrtReg (grant validates the search)
        // For cached hits: faSearchComplete signals instant completion, grtReg may be stale
        // So hit = tagHit AND (grtReg OR faSearchComplete)
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            hit[i] = FALSE;
            if (port.lsuMuxTagOut[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagHit &&
                (lsuCacheGrtReg[(i+DCACHE_LSU_READ_PORT_BEGIN)] || port.faSearchComplete[(i+DCACHE_LSU_READ_PORT_BEGIN)])) begin
                hit[i] = TRUE;
            end
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            // Debug: trace hit detection when FA search completes
            if (port.faSearchComplete[i]) begin
                $display("HIT_DETECT[%0d]: faSearchComplete=1, tagHit=%b, grtReg=%b, hit=%b",
                    i, port.lsuMuxTagOut[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagHit,
                    lsuCacheGrtReg[(i+DCACHE_LSU_READ_PORT_BEGIN)], hit[i]);
            end
`endif
        end

        //
        // --- In the data array access stage.
        // Load data from a cache line.
        //
        // For FA cache: Use registered hit result (hitReg) to ensure stable output.
        // The combinational 'hit' is only valid during FA_SEARCH_COMPLETE cycle.
        // hitReg holds the result until a new request clears it.
        // Output hit if EITHER:
        //   1. Combinational hit is TRUE (FA search completing this cycle) - use fresh data
        //   2. Registered hitReg is TRUE (FA search completed earlier) - use registered data
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            // Read data address is aligned to word boundary in ReadDataFromLine.
            if (hit[i]) begin
                // Fresh hit this cycle - use combinational data
                lsu.dcReadData[i] = port.lsuMuxDataOut[i].dataDataOut;
                lsu.dcReadHit[i] = TRUE;
            end
            else if (hitReg[i]) begin
                // Hit was captured earlier - use registered data
                lsu.dcReadData[i] = hitDataReg[i];
                lsu.dcReadHit[i] = TRUE;
            end
            else begin
                lsu.dcReadData[i] = port.lsuMuxDataOut[i].dataDataOut;
                lsu.dcReadHit[i] = FALSE;
            end
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            // Debug: trace data delivery when hit
            if (hit[i] || hitReg[i]) begin
                $display("DATA_OUT[%0d]: hit=%b, hitReg=%b, data=0x%08x, faComplete=%b",
                    i, hit[i], hitReg[i], lsu.dcReadData[i], port.faSearchComplete[i]);
            end
            // Always print lsu.dcReadHit for debugging signal path
            $display("LSU_DCREADHIT[%0d]: hit=%b, hitReg=%b, dcReadHit=%b", i, hit[i], hitReg[i], lsu.dcReadHit[i]);
`endif
        end
/*
        for (int i = DCACHE_LSU_READ_PORT_NUM; i < MEM_ISSUE_WIDTH; i++) begin
            lsu.dcReadData[i] = '0;
            lsu.dcReadHit[i] = FALSE;
            
        end
*/


        // --- In the first stage of the commit stages.
        // Write request


        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            assert(DCACHE_LSU_WRITE_PORT_NUM == 1);

            // Write data is not aligned?
            storedLineData = lsu.dcWriteData;
            storedLineByteWE = lsu.dcWriteByteWE;

            // Gate with mshrNeedsCacheGrant and anyMissDetectedThisCycle to give MSHR priority
            port.lsuCacheReq[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = lsu.dcWriteReq && !mshrNeedsCacheGrant && !anyMissDetectedThisCycle;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagWE = FALSE;    // First, stores read tag.
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].indexIn = FaToIndexPartFromFullAddr(lsu.dcWriteAddr);
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagDataIn = FaToTagPartFromFullAddr(lsu.dcWriteAddr);
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagValidIn = TRUE;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDataIn = storedLineData;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataByteWE = storedLineByteWE;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE = FALSE;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataWE_OnTagHit = TRUE;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].dataDirtyIn = TRUE;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].evictWay = '0;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isVictimEviction = FALSE;
            port.lsuMuxIn[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].isFlushReq = FALSE;

            lsu.dcWriteReqAck = port.lsuCacheGrt[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
        end


        // --- In the first stage of the commit stages.
        // Hit/miss detection

        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            assert(DCACHE_LSU_WRITE_PORT_NUM == 1);

            // Store data to the array after miss handling finishes.
            hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = FALSE;
            if (port.lsuMuxTagOut[(i+DCACHE_LSU_WRITE_PORT_BEGIN)].tagHit && lsuCacheGrtReg[(i+DCACHE_LSU_WRITE_PORT_BEGIN)]) begin
                hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = TRUE;
            end

            lsu.dcWriteHit = hit[(i+DCACHE_LSU_WRITE_PORT_BEGIN)];
        end

    end

    always_comb begin
        port.storedLineData = storedLineData;
        port.storedLineByteWE = storedLineByteWE;
    end

    //
    // --- Miss requests.
    // In the tag access stage/second commit stage.
    //
    always_comb begin

        // Compute MSHR conflict using STORED address (not muxInReg)
        // This fixes bug where muxInReg has a NEW request's address while miss
        // detection uses the stored address (dcReadAddrRegTagStg/dcWriteAddrReg).
        // The original mshrConflict signal uses muxInReg which can be stale or different.
        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            mshrConflictForMiss[i] = FALSE;
            // Use the stored address for this port
            if (i < DCACHE_LSU_READ_PORT_NUM) begin
                // Read port: use stored read address
                for (int m = 0; m < MSHR_NUM; m++) begin
                    if (port.mshrValid[m] &&
                        ToFaTag(dcReadAddrRegTagStg[i]) == ToFaTag(port.mshrAddr[m]) &&
                        port.mshrPhase[m] != MSHR_PHASE_MISS_HANDLING_COMPLETE) begin
                        mshrConflictForMiss[i] = TRUE;
                    end
                end
            end
            else begin
                // Write port: use stored write address
                for (int m = 0; m < MSHR_NUM; m++) begin
                    if (port.mshrValid[m] &&
                        ToFaTag(dcWriteAddrReg) == ToFaTag(port.mshrAddr[m]) &&
                        port.mshrPhase[m] != MSHR_PHASE_MISS_HANDLING_COMPLETE) begin
                        mshrConflictForMiss[i] = TRUE;
                    end
                end
            end
        end

        // Read requests from a memory execution stage.
        // For FA cache: Only generate miss request AFTER THIS port's FA search completes.
        // IMPORTANT: Use port.faSearchComplete[i] (specific port) NOT faSearchAnyComplete!
        // Using faSearchAnyComplete causes bugs when multiple loads overlap:
        // Load A completes search, Load B arrives but sees faSearchAnyComplete=TRUE from A,
        // and incorrectly evaluates miss before B's own search runs.
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
`ifdef RSD_FUNCTIONAL_SIMULATION
            // Debug: trace miss detection conditions - print more cases
            if (!hit[i] || dcReadReqReg[i] || port.faSearchComplete[i]) begin
                $display("MISS_DET[%0d]: hit=%b, dcReqReg=%b, faCmpl=%b, grtReg=%b, mshConflict=%b, missReq=%b",
                    i, hit[i], dcReadReqReg[i], port.faSearchComplete[i],
                    lsuCacheGrtReg[i], mshrConflictForMiss[i],
                    (port.faSearchComplete[i] && !hit[i] && !mshrConflictForMiss[i] && dcReadReqReg[i] && lsuCacheGrtReg[i]));
            end
`endif
            missReq[i] =
                port.faSearchComplete[i] &&  // Wait for THIS port's FA search to complete
                !hit[i] &&
                !mshrConflictForMiss[i] &&  // Use stored-address conflict check
                dcReadReqReg[i] &&
                lsuCacheGrtReg[i];
            missAddr[i] = dcReadAddrRegTagStg[i];
            missIsUncachable[i] = dcReadUncachableReg[i];
            missActiveListPtr[i] = dcReadActiveListPtrReg[i];
        end

        // Write requests from a store queue committer.
        // Same FA search gating as read requests - use port-specific completion signal.
        for (int i = DCACHE_LSU_WRITE_PORT_BEGIN; i < DCACHE_LSU_WRITE_PORT_NUM + DCACHE_LSU_READ_PORT_NUM; i++) begin
            assert(DCACHE_LSU_WRITE_PORT_NUM == 1);
            missReq[i] =
                port.faSearchComplete[i] &&  // Wait for THIS port's FA search to complete
                !hit[i] &&
                !mshrConflictForMiss[i] &&  // Use stored-address conflict check
                dcWriteReqReg &&
                lsuCacheGrtReg[i];
            missAddr[i] = dcWriteAddrReg;
            missIsUncachable[i] = dcWriteUncachableReg;
            missActiveListPtr[i] = '0;
        end

    end


    // 1. MSHR 登録
    //   * 確保できない場合，待たせる
    //   * 以降は MSHR 登録アドレスへの操作は全部ブロック
    logic mshrConflict[DCACHE_LSU_PORT_NUM];

        // Miss handler
    logic portInitMSHR[MSHR_NUM];
    PhyAddrPath portInitMSHR_Addr[MSHR_NUM];
    ActiveListIndexPath portInitMSHR_ActiveListPtr[MSHR_NUM];
    logic portIsAllocatedByStore[MSHR_NUM];
    logic portIsUncachable[MSHR_NUM];

    always_comb begin

        // MSHR allocation signals for ReplayQueue
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsuLoadHasAllocatedMSHR[i] = FALSE;
            lsuLoadMSHRID[i] = '0;
        end

        // MSHR allocation signals for storeCommitter
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsuStoreHasAllocatedMSHR[i] = FALSE;
            lsuStoreMSHRID[i] = '0;
        end

        // MSHR addr/data hit and data signals for MemoryAccessBackend
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsuMSHRAddrHit[i] = port.lsuMuxTagOut[i].mshrAddrHit;
            lsuMSHRAddrHitMSHRID[i] = port.lsuMuxTagOut[i].mshrAddrHitMSHRID;
            lsuMSHRReadHit[i] = port.lsuMuxTagOut[i].mshrReadHit;
            lsuMSHRReadData[i] = port.lsuMuxTagOut[i].mshrReadData;
        end

        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            mshrConflict[i] = port.lsuMuxTagOut[i].mshrConflict;
        end

        // Check address conflict in missed access in this cycle.
        for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
            for (int m = 0; m < i; m++) begin
                if (missReq[m] &&
                    FaToIndexPartFromFullAddr(missAddr[i]) == FaToIndexPartFromFullAddr(missAddr[m])
                ) begin
                    // An access with the same index cannot enter to the MSHR.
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
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            if (missReq[i]) begin
                $display("MSHR_ALLOC_CHECK[%0d]: missReq=%b, mshrConflict=%b, skip=%b",
                    i, missReq[i], mshrConflict[i], (!missReq[i] || mshrConflict[i]));
                for (int m = 0; m < MSHR_NUM; m++) begin
                    $display("  MSHR[%0d]: valid=%b, portInit=%b, free=%b",
                        m, port.mshrValid[m], portInitMSHR[m], (!port.mshrValid[m] && !portInitMSHR[m]));
                end
            end
`endif
            if (!missReq[i] || mshrConflict[i]) begin
                // This access hits the cache or is invalid.
                // An access with the same index cannot enter to the MSHR.
                continue;
            end

            // Search free MSHR entry and allocate.
            for (int m = 0; m < MSHR_NUM; m++) begin
                if (!port.mshrValid[m] && !portInitMSHR[m]) begin
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                    $display("MSHR_ALLOC[%0d]: Allocating MSHR[%0d] for addr=0x%h", i, m, missAddr[i]);
`endif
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
            port.initMSHR[i] = portInitMSHR[i];
            port.initMSHR_Addr[i] = portInitMSHR_Addr[i];
            port.initMSHR_ActiveListPtr[i] = portInitMSHR_ActiveListPtr[i];
            port.isAllocatedByStore[i] = portIsAllocatedByStore[i];
            port.isUncachable[i] = portIsUncachable[i];
        end

        // DCache top -> DCache controller
        port.lsuCacheGrtReg = lsuCacheGrtReg;

        // Global victim selection outputs (for FA cache)
        port.globalVictimRow = globalVictimRow;
        port.globalVictimWay = globalVictimWay;

        // Output control signals
        // For FA cache: Stall ALL loads when ANY FA search is in progress.
        // This serializes FA searches, ensuring at most one port is blocked at a time.
        // This keeps at least one port available for MSHR operations, preventing deadlock.
        // BUG FIX: Use faSearchBusyPhysical (same as arbiter) instead of faSearchBusy.
        // faSearchBusy is indexed via portOutRegTagStg which has a 1-cycle delay,
        // causing a mismatch with the arbiter's view of when FA search is active.
        faSearchAnyActive = FALSE;
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            faSearchAnyActive = faSearchAnyActive || port.faSearchBusyPhysical[p];
        end
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
        // Debug: trace faSearchBusy to understand why faSearchAnyActive might be wrong
        // Print unconditionally during FA search to see actual values
        $display("FA_BUSY_DEBUG: faSearchBusy[0]=%b, faSearchBusy[1]=%b, faSearchAnyActive=%b, faSearchComplete[0]=%b",
            port.faSearchBusy[0], port.faSearchBusy[1], faSearchAnyActive, port.faSearchComplete[0]);
`endif
        // Note: faSearchAnyComplete and mshrNeedsCacheGrant are computed earlier
        // (in the always_comb block that sets lsuCacheReq)

        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            // Also stall when MSHR needs cache access to prevent continuous FA searches
            // Include anyMissDetectedThisCycle to stall during the one-cycle gap when
            // miss is detected but MSHR isn't registered yet
            // Include faSearchAnyComplete to stall during COMPLETE cycle - miss detection
            // still uses the old address during COMPLETE, so don't accept new requests
            lsu.dcReadBusy[i] = mshrConflict[i] || faSearchAnyActive || faSearchAnyComplete || mshrNeedsCacheGrant || anyMissDetectedThisCycle;
        end
        // For writes, also stall during FA search or when MSHR needs cache
        lsu.dcWriteBusy = mshrConflict[DCACHE_LSU_WRITE_PORT_BEGIN] || faSearchAnyActive || faSearchAnyComplete || mshrNeedsCacheGrant || anyMissDetectedThisCycle;

        // MSHR addr/data hit and data signals for MemoryAccessBackend
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.mshrAddrHit[i] = lsuMSHRAddrHit[i];
            lsu.mshrAddrHitMSHRID[i] = lsuMSHRAddrHitMSHRID[i];
            lsu.mshrReadHit[i] = lsuMSHRReadHit[i];
            lsu.mshrReadData[i] = lsuMSHRReadData[i];
        end

        // MSHR allocation signals for ReplayQueue
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.loadHasAllocatedMSHR[i] = lsuLoadHasAllocatedMSHR[i];
            // For DCache, loadIsNewMSHRAlloc is the same as loadHasAllocatedMSHR
            lsu.loadIsNewMSHRAlloc[i] = lsuLoadHasAllocatedMSHR[i];
            lsu.loadMSHRID[i] = lsuLoadMSHRID[i];
        end

        // MSHR allocation signals for storeCommitter
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsu.storeHasAllocatedMSHR[i] = lsuStoreHasAllocatedMSHR[i];
            lsu.storeMSHRID[i] = lsuStoreMSHRID[i];
        end

    end

    always_comb begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            lsuMakeMSHRCanBeInvalidDirect[i] = lsu.makeMSHRCanBeInvalidDirect[i];
        end
        for (int i = 0; i < MSHR_NUM; i++) begin
            port.mshrCanBeInvalidDirect[i] = lsuMakeMSHRCanBeInvalidDirect[i];
        end
    end


    //
    // Main memory
    //
    always_comb begin
        cacheSystem.dcMemAccessReq.valid = port.memValid;
        cacheSystem.dcMemAccessReq.we = port.memWE;
        cacheSystem.dcMemAccessReq.addr = port.memAddr;
        cacheSystem.dcMemAccessReq.data = port.memData;
        // To notice mshr phases and addr subset to ReplayQueue.
        for (int i = 0; i < MSHR_NUM; i++) begin
            lsu.mshrPhase[i] = port.mshrPhase[i];
            lsu.mshrValid[i] = port.mshrValid[i];
        end
        port.memReqAck = cacheSystem.dcMemAccessReqAck.ack;
        port.memSerial = cacheSystem.dcMemAccessReqAck.serial;
        port.memAccessResult = cacheSystem.dcMemAccessResult;
        port.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
        port.memAccessResponse = cacheSystem.dcMemAccessResponse;
    end

    //
    // CacheFlushManager
    //
    always_comb begin
        // DCache -> cacheFlushManagemer
        cacheSystem.dcFlushReqAck = port.dcFlushReqAck;
        cacheSystem.dcFlushComplete = port.dcFlushComplete;

        // cacheFlushManagemer -> DCache
        port.dcFlushReq = cacheSystem.dcFlushReq;
        port.flushComplete = cacheSystem.flushComplete;
    end

endmodule : FaDCache


module FaDCacheMissHandler(
    DCacheIF.DCacheMissHandler port,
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
    // Don't care these values, but avoiding undefined status in Questa.
    initial begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            mshr[i] = '0;
        end
    end
`endif

    // MSHR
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
`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
            // Debug: trace MSHR phase transitions
            for (int i = 0; i < MSHR_NUM; i++) begin
                if (nextMSHR[i].phase != mshr[i].phase) begin
                    $display("MSHR[%0d] phase: %0d -> %0d, addr=0x%h", i, mshr[i].phase, nextMSHR[i].phase, mshr[i].newAddr);
                end
            end
`endif
            mshr <= nextMSHR;
        end
    end

    always_comb begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            // To notice mshr phases to ReplayQueue.
            port.mshrPhase[i] = mshr[i].phase;

            // To bypass mshr data to load instructions.
            port.mshrData[i] = mshr[i].line;

            port.mshrValid[i] = mshr[i].valid;
            port.mshrAddr[i] = mshr[i].newAddr;

            // Export reserved entry for FA cache victim selection
            // (row is stored in flushIndex, way in evictWay)
            port.mshrReservedRow[i] = mshr[i].flushIndex;
            port.mshrReservedWay[i] = mshr[i].evictWay;
        end

        // Flush operation uses MSHR[0];
        // therefore the complete signal comes from MSHR[0]. 
        port.mshrFlushComplete = mshrFlushComplete[0];
    end

    DCacheLinePath portStoredLineData;
    logic [DCACHE_LINE_BYTE_NUM-1:0] portStoredLineByteWE;
    always_comb begin
        portStoredLineData = port.storedLineData;
        portStoredLineByteWE = port.storedLineByteWE;
    end


    always_comb begin

        for (int i = 0; i < MSHR_NUM; i++) begin
            portIsAllocatedByStore[i] = port.isAllocatedByStore[i];
        end

        for (int i = 0; i < MSHR_NUM; i++) begin
            nextMSHR[i] = mshr[i];


            if (port.mshrCanBeInvalidDirect[i]) begin
                // its allocator load has received data in the RW stage.
                // Note that a load that has allocated MSHR releases its 
                // allocated MSHR entry even if it receives a value through 
                // store-load forwarding.
                nextMSHR[i].canBeInvalid = TRUE;
            end

            // Cancel MSHR allocation on pipeline flush
            flushMSHR_Allocation[i] = SelectiveFlushDetector(
                            recovery.toRecoveryPhase,
                            recovery.flushRangeHeadPtr,
                            recovery.flushRangeTailPtr,
                            recovery.flushAllInsns,
                            port.initMSHR_ActiveListPtr[i]
                        );
            // Release MSHR entry
            flushMSHR_Entry[i] = SelectiveFlushDetector(
                            recovery.toRecoveryPhase,
                            recovery.flushRangeHeadPtr,
                            recovery.flushRangeTailPtr,
                            recovery.flushAllInsns,
                            mshr[i].activeListPtr
                        );
            if (flushMSHR_Entry[i] && !mshr[i].isAllocatedByStore) begin
                // Its allocator load is flushed.
                // When an allocator load is flushed, the allocated entry must be
                // flushed without filling a fetched line to avoid a live lock to
                // acquire cache ports between active loads and a dead MSHR entry.
                nextMSHR[i].isAllocatorLoadFlushed = TRUE;
                nextMSHR[i].canBeInvalid = TRUE;
            end


            // For FA cache: Use the captured global victim row for cache index
            // (flushIndex stores the evict row, captured at MSHR allocation)
            // Both VICTIM_REQUEST and MISS_WRITE_CACHE_REQUEST use this row.
            port.mshrCacheMuxIn[i].indexIn = mshr[i].flushIndex;

            // Only MSHR_PHASE_MISS_WRITE_CACHE_REQUEST uses tagDataIn, dataByteWE and dataDataIn.
            port.mshrCacheMuxIn[i].tagDataIn = FaToTagPartFromFullAddr(mshr[i].newAddr);
            port.mshrCacheMuxIn[i].dataDataIn = mshr[i].line;
            port.mshrCacheMuxIn[i].dataByteWE = {DCACHE_LINE_BYTE_NUM{1'b1}};
            port.mshrCacheMuxIn[i].tagValidIn = TRUE;        // Don't care for the other phases.

            // Other cache request signals.
            port.mshrCacheReq[i] = FALSE;
            port.mshrCacheMuxIn[i].tagWE = FALSE;
            port.mshrCacheMuxIn[i].dataWE = FALSE;
            port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
            port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
            port.mshrCacheMuxIn[i].evictWay = mshr[i].evictWay;
            port.mshrCacheMuxIn[i].isVictimEviction = FALSE;
            port.mshrCacheMuxIn[i].isFlushReq = FALSE;

            // Memory request signals
            port.mshrMemReq[i] = FALSE;
            port.mshrMemMuxIn[i].data = mshr[i].line;

            // Don't care
            port.mshrMemMuxIn[i].we = FALSE;
            port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;


            // For flush
            mshrFlushComplete[i] = FALSE;
            // For data merging
            mergedLine[i] = '0;

            case(mshr[i].phase)
                default: begin

                    // Initialize or read a  MSHR.
                    if (port.initMSHR[i] && !flushMSHR_Allocation[i]) begin
                        // 1. MSHR 登録
                        // Initial phase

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

                        // Row MUST match address's index bits for FA tag comparison to work
                        // (18-bit stored tag + row reconstructs the 19-bit FA tag)
                        // Way selection: use global victim way (random/invalid-first globally)
                        nextMSHR[i].evictWay = port.globalVictimWay;
                        nextMSHR[i].flushIndex = FaToIndexPartFromFullAddr(port.initMSHR_Addr[i]);

                        // Dont'care
                        //nextMSHR[i].line = '0;

                        if (port.isUncachable[i]) begin
                            // Uncachable access does not update cache;
                            // therefore phases for evicting a victim are skipped.
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                        end
                        else begin
                            nextMSHR[i].phase = MSHR_PHASE_VICTIM_REQUEST;
                        end
                        nextMSHR[i].activeListPtr = port.initMSHR_ActiveListPtr[i];
                    end
                    else if (port.dcFlushing && (i == 0)) begin
                        // MSHR[0] is used to flush DCache.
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

                        nextMSHR[i].line = '0;

                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                        nextMSHR[i].activeListPtr = port.initMSHR_ActiveListPtr[i];
                end
                end
            
            //
            // --- States for DCache flush
            //

                // FLUSH 1.
                // Send a request to DCache to (1) get a victime line corresponding to flushIndex,
                // and (2) subsequently reset the corresponding tag and data entry.
                MSHR_PHASE_FLUSH_VICTIM_REQEUST: begin
                    // Access the cache array.
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].indexIn = mshr[i].flushIndex;
                    port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                    port.mshrCacheMuxIn[i].tagWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
                    port.mshrCacheMuxIn[i].isFlushReq = TRUE;

                    nextMSHR[i].phase =
                        port.mshrCacheGrt[i] ?
                        MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG : MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                end

                // FLUSH 2.
                // Receive a tag of the victime line.
                MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG: begin
                    // Read a victim line.
                    if (port.mshrCacheMuxTagOut[i].tagValidOut) begin
                        nextMSHR[i].victimAddr =
                            FaBuildFullAddr(
                                mshr[i].flushIndex,
                                port.mshrCacheMuxTagOut[i].tagDataOut
                            );
                        nextMSHR[i].victimValid = TRUE;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA;
                    end
                    else begin
                        nextMSHR[i].victimValid = FALSE;
                        // Skip receiving data and writing back.
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_CHECK;
                    end
                end

                // FLUSH 3.
                // Receive data and a dirty bit of the victime line.
                MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA: begin
                    // Receive cache data.
                    nextMSHR[i].victimReceived = TRUE;
                    nextMSHR[i].line = port.mshrCacheMuxDataOut[i].dataDataOut;
                    nextMSHR[i].victimDirty = port.mshrCacheMuxDataOut[i].dataDirtyOut;

                    if (nextMSHR[i].victimDirty) begin
                        // Write back dirty data
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_CHECK;
                    end
                end

                // FLUSH 4.
                // Send a write back request of the dirty victime line to the data bus.
                MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM: begin
                    port.mshrMemReq[i] = TRUE;
                    port.mshrMemMuxIn[i].we = TRUE;
                    port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;

                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                        nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE;
                    end
                    else begin
                        // Waiting until the request is accepted.
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM;
                    end
                end

                // FLUSH 5.
                // Wait until the data is written back.
                MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE: begin
                    port.mshrMemReq[i] = FALSE;
                    if (mshr[i].victimValid &&
                        mshr[i].victimDirty &&
                        !(port.memAccessResponse.valid &&
                        mshr[i].memWSerial == port.memAccessResponse.serial)
                    ) begin
                        // Wait MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE.
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_CHECK;
                    end
                end

                // FLUSH 6.
                // Ckeck if all cache lines have been written back.
                MSHR_PHASE_FLUSH_CHECK: begin
                    if (&(mshr[i].flushIndex)) begin
                        nextMSHR[i].flushIndex = '0;
                        mshrFlushComplete[i] = TRUE;
                    end
                    else begin
                        nextMSHR[i].flushIndex = mshr[i].flushIndex + 1;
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
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                    end
                end

            //
            // --- States for DCache flush (end)
            //

            //
            // --- States for DCache miss handling
            //

                // 2. リプレース対象の読み出し
                MSHR_PHASE_VICTIM_REQUEST: begin
                    // Access the cache array.
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].tagWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE = FALSE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
                    port.mshrCacheMuxIn[i].isVictimEviction = TRUE;

                    if (port.mshrCacheGrt[i]) begin
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_RECEIVE_TAG;
                    end
                    else if (mshr[i].isAllocatorLoadFlushed) begin
                            // If its allocator is flushed, miss handling finishes.
                            nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    end
                    else begin
                            nextMSHR[i].phase = MSHR_PHASE_VICTIM_REQUEST;
                    end
                end

                MSHR_PHASE_VICTIM_RECEIVE_TAG: begin
                    // Read a victim line and receive tag data.
                    nextMSHR[i].tagDataOut = port.mshrCacheMuxTagOut[i].tagDataOut;
                    nextMSHR[i].tagValidOut = port.mshrCacheMuxTagOut[i].tagValidOut;
                    nextMSHR[i].phase = MSHR_PHASE_VICTIM_RECEIVE_DATA;
                end


                MSHR_PHASE_VICTIM_RECEIVE_DATA: begin

                    // For FA cache: evictWay was captured at allocation time
                    // (don't overwrite with per-row LRU - we use global selection)
                    // nextMSHR[i].evictWay = port.mshrCacheMuxDataOut[i].replDataOut;  // DISABLED for FA

                    // Use pre-captured evictWay from mshr[i].evictWay
                    if (mshr[i].tagValidOut[mshr[i].evictWay]) begin
                        // Build victim address from:
                        // - Row: mshr[i].flushIndex (global victim row, captured at allocation)
                        // - Tag: from the tag array read at evictWay
                        nextMSHR[i].victimAddr =
                            FaBuildFullAddr(
                                mshr[i].flushIndex,  // Use stored global victim row
                                mshr[i].tagDataOut[
                                    mshr[i].evictWay  // Use stored global victim way
                                ]
                            );
                        nextMSHR[i].victimValid = TRUE;
                    end
                    else begin
                        nextMSHR[i].victimValid = FALSE;
                    end


                    // Receive cache data.
                    // The data array outputs an evicted way determined in the array.
                    nextMSHR[i].victimReceived = TRUE;
                    nextMSHR[i].line = port.mshrCacheMuxDataOut[i].dataDataOut;
                    nextMSHR[i].victimDirty = port.mshrCacheMuxDataOut[i].dataDirtyOut;

                    if (nextMSHR[i].victimValid && nextMSHR[i].victimDirty) begin
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_TO_MEM;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    end
                end

                // 3. リプレース対象の書き出し
                MSHR_PHASE_VICTIM_WRITE_TO_MEM: begin
                    port.mshrMemReq[i] = TRUE;
                    port.mshrMemMuxIn[i].we = TRUE;
                    port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;

                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                        nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_COMPLETE;
                    end
                    else begin
                        // Waiting until the request is accepted.
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_TO_MEM;
                    end

                end

                // 4. リプレース対象の書き込み完了まで待機
                MSHR_PHASE_VICTIM_WRITE_COMPLETE: begin
                    port.mshrMemReq[i] = FALSE;
                    if (mshr[i].victimValid &&
                        mshr[i].victimDirty &&
                        !(port.memAccessResponse.valid &&
                        mshr[i].memWSerial == port.memAccessResponse.serial)
                    ) begin
                        // Wait MSHR_PHASE_VICTIM_WRITE_TO_MEM.
                        nextMSHR[i].phase = MSHR_PHASE_VICTIM_WRITE_COMPLETE;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    end
                end

                // 5. ミスデータのメモリからの読みだし
                MSHR_PHASE_MISS_READ_MEM_REQUEST: begin
                    /* メモリ書込はResultを待たないように仕様変更
                    if (mshr[i].victimValid &&
                        mshr[i].victimDirty &&
                        !(port.memAccessResult.valid &&
                        mshr[i].memSerial == port.memAccessResult.serial)
                    ) begin
                        // Wait MSHR_PHASE_VICTIM_WRITE_TO_MEM.
                        port.mshrMemReq[i] = FALSE;
                    end
                    */
                    //else begin
                    if (TRUE) begin
                        // A victim line has been written to the memory and
                        // data on an MSHR entry is not valid.
                        nextMSHR[i].victimValid = FALSE;

                        // Fetch a missed line.
                        port.mshrMemReq[i] = TRUE;
                        port.mshrMemMuxIn[i].we = FALSE;
                        port.mshrMemMuxIn[i].addr = FaToLineAddrFromFullAddr(mshr[i].newAddr);

                        if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                            nextMSHR[i].memSerial = port.mshrMemMuxOut[i].serial;
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                        end
                        else begin
                            // Waiting until the request is accepted.
                            nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                        end
                    end
                end

                // Receive memory data.
                MSHR_PHASE_MISS_READ_MEM_RECEIVE: begin
                    if (!(port.memAccessResult.valid &&
                        mshr[i].memSerial == port.memAccessResult.serial)
                    ) begin
                        // Waiting until data is received.
                        nextMSHR[i].phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                    end
                    else begin
                        // Set a fetched line to a MSHR entry and go to the next phase.
                        nextMSHR[i].line = port.memAccessResult.data;
                        nextMSHR[i].newValid = TRUE;
                        if (mshr[i].isAllocatedByStore) begin
                            nextMSHR[i].phase = MSHR_PHASE_MISS_MERGE_STORE_DATA;
                        end
                        else if (mshr[i].isUncachable) begin
                            // An uncachable load does not update cache and 
                            // receives data via this MSHR entry directly.
                            nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                        end
                        else begin
                            // A cachable load updates cache using the fetched cache line.
                            nextMSHR[i].phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                        end
                    end
                end

                // 5.5. MSHRエントリの割り当て者がStore命令の場合，ミスデータとストア命令のデータを結合する
                MSHR_PHASE_MISS_MERGE_STORE_DATA: begin
                    // Merge the allocator store data and the fetched line.
                    FaMergeStoreDataToLine(mergedLine[i], mshr[i].line,
                        portStoredLineData, portStoredLineByteWE);
                    nextMSHR[i].line = mergedLine[i];

                    if (mshr[i].isUncachable) begin
                        // An uncachable store does not update cache and 
                        // writes the updated cache line back to memory.
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM;
                    end
                    else begin
                        // A cachable store updates cache using the updated cache line.
                        nextMSHR[i].phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                    end
                end

                // 6. (Uncachable store) Issue a write request to write the updated cache line.
                MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM: begin
                    port.mshrMemReq[i] = TRUE;
                    port.mshrMemMuxIn[i].we = TRUE;
                    port.mshrMemMuxIn[i].addr = FaToLineAddrFromFullAddr(mshr[i].newAddr);

                    if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                        nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE;
                    end
                    else begin
                        // Waiting until the request is accepted.
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM;
                    end

                end

                // 6.5. (Uncachable store) Wait until the updated cache line is written to memory.
                MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE: begin
                    port.mshrMemReq[i] = FALSE;
                    if (mshr[i].newValid &&
                        !(port.memAccessResponse.valid &&
                        mshr[i].memWSerial == port.memAccessResponse.serial)
                    ) begin
                        // Wait MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE.
                        nextMSHR[i].phase = MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    end
                end

                // 6. (Cachable load/store) ミスデータのキャッシュへの書き込み
                MSHR_PHASE_MISS_WRITE_CACHE_REQUEST: begin
                    // Fill the cache array.
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].tagWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = mshr[i].isAllocatedByStore;
                    // Use the saved evict way.
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].evictWay;

`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
                    // Debug: trace cache fill
                    if (port.mshrCacheGrt[i]) begin
                        $display("MSHR[%0d] CACHE FILL: addr=0x%h, row=%0d, way=%0d, tag=0x%h",
                            i, mshr[i].newAddr, mshr[i].flushIndex, mshr[i].evictWay,
                            FaToTagPartFromFullAddr(mshr[i].newAddr));
                    end
`endif

                    if (port.mshrCacheGrt[i]) begin
                        // If my request is granted, miss handling finishes.
                        nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    end
                    else if (mshr[i].isAllocatorLoadFlushed) begin
                        // If its allocator is flushed, miss handling finishes.
                        nextMSHR[i].phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                    end
                end

                // 7.
                // * (Cachable) データアレイへの書き込みと解放可能条件を待って MSHR 解放
                // 現在の解放可能条件は
                // ・割り当て者が Load でその Load へのデータの受け渡しが完了 or その Load がフラッシュされた場合
                // ・割り当て者が Store の場合 (該当 Store のデータはこの時点でキャッシュ or Memory に書き込まれている)
                MSHR_PHASE_MISS_HANDLING_COMPLETE: begin
                    if (mshr[i].canBeInvalid || mshr[i].isAllocatedByStore) begin
                        nextMSHR[i].phase = MSHR_PHASE_INVALID;
                        nextMSHR[i].valid = FALSE;
                    end
                end
            endcase // case(mshr[i].phase)

        end // for (int i = 0; i < MSHR_NUM; i++) begin
    end

`ifdef RSD_FUNCTIONAL_SIMULATION_VERILATOR
    localparam MSHR_DEADLOCK_DETECT_CYCLES = 500;
    integer cycles[MSHR_NUM];
    always_ff @(posedge port.clk) begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            if (port.rst || !mshr[i].valid ) begin
                cycles[i] <= 0;
            end
            else begin
                cycles[i] <= cycles[i] + 1;
                // Print debug info when MSHR has been valid for a while
                if (cycles[i] == 100 || cycles[i] == 200 || cycles[i] == 300 || cycles[i] == 400 || cycles[i] == 500) begin
                    $display("MSHR[%0d] stuck for %0d cycles, phase=%0d, addr=0x%h, cacheReq=%b, cacheGrt=%b, memReq=%b, memGrt=%b, canBeInv=%b, isStore=%b, canBeInvDirect=%b",
                        i, cycles[i], mshr[i].phase, mshr[i].newAddr,
                        port.mshrCacheReq[i], port.mshrCacheGrt[i],
                        port.mshrMemReq[i], port.mshrMemGrt[i],
                        mshr[i].canBeInvalid, mshr[i].isAllocatedByStore, port.mshrCanBeInvalidDirect[i]);
                end
            end
        end
    end

    generate
        for (genvar i = 0; i < MSHR_NUM; i++) begin
            `RSD_ASSERT_CLK(
                port.clk,
                !(cycles[i] > MSHR_DEADLOCK_DETECT_CYCLES),
                "MSHR deadlock detected"
            );
        end
    endgenerate
`endif


endmodule : FaDCacheMissHandler


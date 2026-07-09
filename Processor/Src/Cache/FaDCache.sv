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
import OpFormatTypes::*;
import MemoryMapTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;

// Enable the sequential search FSM for fully-associative tag lookup.
// TRUE = search FSM controls hit/miss visibility (normal operation).
// FALSE = bypass search FSM, pass through combinational tag result (disabled).
localparam FADCACHE_SEQUENTIAL_SEARCH_ENABLE = TRUE;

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
/* verilator lint_off SELRANGE */
function automatic DCacheIndexPath FaToIndexPartFromFullAddr(input PhyAddrPath addr);
`ifdef RSD_USE_FA_DCACHE
    // FA mode: "index" from address is meaningless — entries can live in
    // any row.  Returning '0 ensures all MSHR conflict checks match
    // (same as INDEX=0 behavior), which safely serializes MSHRs.
    return '0;
`else
    if (DCACHE_INDEX_BIT_WIDTH == 0)
        return '0;  // Single set: index is always 0
    else
        return addr[PHY_ADDR_WIDTH-DCACHE_TAG_BIT_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
`endif
endfunction
/* verilator lint_on SELRANGE */

// To a line tag from a full address.
function automatic DCacheTagPath FaToTagPartFromFullAddr(input PhyAddrPath addr);
    return addr[PHY_ADDR_WIDTH - 1 : PHY_ADDR_WIDTH - DCACHE_TAG_BIT_WIDTH];
endfunction

// Build a full address from index and tag parts.
// In FA mode, tag contains the full address minus line offset; index is just a storage row.
function automatic PhyAddrPath FaBuildFullAddr(input DCacheIndexPath index, input DCacheTagPath tag);
`ifdef RSD_USE_FA_DCACHE
    return {tag, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
`else
    if (DCACHE_INDEX_BIT_WIDTH == 0)
        return {tag, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
    else
        return {tag, index, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
`endif
endfunction

// To a part of a line index from a full address.
/* verilator lint_off SELRANGE */
function automatic DCacheIndexSubsetPath FaToIndexSubsetPartFromFullAddr(input PhyAddrPath addr);
`ifdef RSD_USE_FA_DCACHE
    return '0;  // FA mode: index subset is meaningless
`else
    if (DCACHE_INDEX_SUBSET_BIT_WIDTH == 0)
        return '0;  // Single set: subset index is always 0
    else
        return addr[DCACHE_LINE_BYTE_NUM_BIT_WIDTH+DCACHE_INDEX_SUBSET_BIT_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
`endif
endfunction
/* verilator lint_on SELRANGE */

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

// Make global LRU functions available for both FA and HYB modes
`ifdef RSD_USE_FA_DCACHE
`define _FADCACHE_NEED_GLOBAL_LRU
`endif
`ifdef RSD_USE_HYB_DCACHE
`define _FADCACHE_NEED_GLOBAL_LRU
`endif

`ifdef _FADCACHE_NEED_GLOBAL_LRU
// Global entry ID <-> (row, way) conversion
function automatic DCacheIndexPath FaEntryToRow(FaDCacheEntryPath entry);
    return entry >> DCACHE_WAY_BIT_NUM;
endfunction

function automatic DCacheWayPath FaEntryToWay(FaDCacheEntryPath entry);
    return entry[DCACHE_WAY_BIT_NUM-1:0];
endfunction

function automatic FaDCacheEntryPath FaRowWayToEntry(DCacheIndexPath row, DCacheWayPath way);
    return (FaDCacheEntryPath'(row) << DCACHE_WAY_BIT_NUM) | FaDCacheEntryPath'(way);
endfunction

// Global LRU: find least-recently-used entry across all N*W entries.
// The tree is sized for FADCACHE_TOTAL_ENTRIES_POW2 leaves; if the result
// falls in the phantom range [FADCACHE_TOTAL_ENTRIES, POW2-1], clamp to 0.
function automatic FaDCacheEntryPath
FaGlobalLRU_CalcEvictedEntry(FaDCacheGlobalLRU_StatePath state);
    FaDCacheEntryPath evicted = 0;
    int pos = 0;
    for (int i = 0; i < FADCACHE_ENTRY_BIT_NUM; i++) begin
        evicted = (evicted << 1) + (state[pos + evicted] ? 0 : 1);
        pos += (1 << i);
    end
    if (evicted >= FADCACHE_TOTAL_ENTRIES)
        evicted = 0;
    return evicted;
endfunction

// Global LRU: compute updated state marking an entry as recently used
function automatic FaDCacheGlobalLRU_StatePath
FaGlobalLRU_CalcUpdatedState(FaDCacheEntryPath entry);
    FaDCacheGlobalLRU_StatePath next = 0;
    int pos = 0;
    for (int i = 0; i < FADCACHE_ENTRY_BIT_NUM; i++) begin
        for (int j = 0; j < (1 << i); j++) begin
            next[pos + j] = entry[FADCACHE_ENTRY_BIT_NUM - 1 - i];
        end
        pos += (1 << i);
    end
    return next;
endfunction

// Global LRU: compute write enables for selective update
function automatic FaDCacheGlobalLRU_StatePath
FaGlobalLRU_CalcWriteEnable(logic weIn, FaDCacheEntryPath entry);
    int pos = 0;
    int c = 0;
    FaDCacheGlobalLRU_StatePath we = '0;
    for (int i = 0; i < FADCACHE_ENTRY_BIT_NUM; i++) begin
        we[pos + c] = weIn;
        c = (c << 1) + entry[FADCACHE_ENTRY_BIT_NUM - 1 - i];
        pos += (1 << i);
    end
    return we;
endfunction

// Phantom entry protection mask for non-power-of-2 entry counts.
// Returns a bitmask where 1 = this LRU node must be forced to 1
// to steer eviction away from phantom entries [TOTAL_ENTRIES, POW2-1].
// For power-of-2 entry counts, returns all zeros (no-op).
function automatic FaDCacheGlobalLRU_StatePath
FaGlobalLRU_GetPhantomClampMask();
    FaDCacheGlobalLRU_StatePath mask = '0;
    int pos = 0;
    for (int level = 0; level < FADCACHE_ENTRY_BIT_NUM; level++) begin
        int subtree_leaves = 1 << (FADCACHE_ENTRY_BIT_NUM - level);
        for (int node = 0; node < (1 << level); node++) begin
            // Right child of this node covers entries [mid, mid+subtree_leaves/2)
            int mid_entry = node * subtree_leaves + subtree_leaves / 2;
            // If mid_entry >= TOTAL_ENTRIES, the entire right subtree is phantom.
            // Force this bit to 1 so eviction goes left (toward real entries).
            if (mid_entry >= FADCACHE_TOTAL_ENTRIES)
                mask[pos + node] = 1'b1;
        end
        pos += (1 << level);
    end
    return mask;
endfunction

// Priority encoder: find the index of the first invalid (0) entry in the
// tagValidBitmap.  Returns 0 if all entries are valid (caller must check
// |(~bitmap) first).
function automatic FaDCacheEntryPath FaFindFirstInvalidEntry(
    logic [FADCACHE_TOTAL_ENTRIES-1:0] bitmap
);
    for (int i = 0; i < FADCACHE_TOTAL_ENTRIES; i++) begin
        if (!bitmap[i])
            return FaDCacheEntryPath'(i);
    end
    return '0;
endfunction
`endif // _FADCACHE_NEED_GLOBAL_LRU
`undef _FADCACHE_NEED_GLOBAL_LRU

//
// Controller to handle the state of DCache.
//
module FaDCacheController(FaDCacheIF.FaDCacheController port);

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
module FaDCacheMemoryReqPortArbiter(FaDCacheIF.FaDCacheMemoryReqPortArbiter port);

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

module FaDCacheMemoryReqPortMultiplexer(FaDCacheIF.FaDCacheMemoryReqPortMultiplexer port);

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
module FaDCacheArrayPortArbiter(FaDCacheIF.FaDCacheArrayPortArbiter port);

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
        // Clear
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

        // Merge inputs.
        // Store (write) ports are blocked at arbiter during busy counter cooldown
        // to free the cache array port for MSHRs. Without this, stalled stores
        // re-request every cycle and starve MSHRs.
        // Load (read) ports are always granted; busy counter blocks them at the mux
        // via fake mshrConflict, which triggers the replay mechanism.

        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            if (port.dcFlushing) begin
                // Only MSHRs can be processed during flush.
                req[r] = FALSE;
            end
            else if (r >= DCACHE_LSU_READ_PORT_NUM &&
                     (port.pendingSearchActive[r] ||
                      (port.mshrCacheReq[0] || port.mshrCacheReq[1]))) begin
                // Store port blocked: either its search is active, or an MSHR
                // needs a cache port. Without this, simultaneous LSU load+store
                // requests consume both ports, starving the MSHR.
                req[r] = FALSE;
            end
            else begin
                req[r] = port.lsuCacheReq[r];
            end
        end
        for (int r = 0; r < MSHR_NUM; r++) begin
            req[r + DCACHE_LSU_PORT_NUM] = port.mshrCacheReq[r];
        end

        // Arbitrate
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++ ) begin
            cacheArrayInGrant[p] = FALSE;
            cacheArrayInSel[p] = '0;
            if (port.searchPortBusy[p])
                continue;  // Port locked by search controller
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

        // Outputs
        port.cacheArrayInSel = cacheArrayInSel;
        port.cacheArrayInGrant = cacheArrayInGrant;
        port.cacheArrayOutSel = cacheArrayOutSel;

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
module FaDCacheArrayPortMultiplexer(FaDCacheIF.FaDCacheArrayPortMultiplexer port);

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

    // --- Per-Port Sequential Search Controller ---
    // Iterates through all N rows, comparing W tags in parallel per row.
    // Occupies one array port for N cycles during search.
    typedef enum logic [1:0] {
        SEARCH_IDLE,       // No search in progress
        SEARCH_ACTIVE,     // Searching rows (port locked for N cycles)
        SEARCH_DONE        // Result available, waiting for replay to serve
    } SearchState;

    SearchState searchState[DCACHE_LSU_PORT_NUM];
    DCacheIndexPath searchRow[DCACHE_LSU_PORT_NUM];       // Current row being searched
    DCacheTagPath searchReqTag[DCACHE_LSU_PORT_NUM];      // Tag being searched for
    logic searchResultHit[DCACHE_LSU_PORT_NUM];           // Accumulated: hit found?
    DCacheWayPath searchHitWay[DCACHE_LSU_PORT_NUM];      // Which way hit
    DCacheIndexPath searchHitRow[DCACHE_LSU_PORT_NUM];    // Which row hit
    logic searchResultValid[DCACHE_LSU_PORT_NUM];         // FALSE if cache modified since search completed
    logic searchMissWriteDetected[DCACHE_LSU_PORT_NUM];  // TRUE if tag write of our tag detected during search
    logic lastRowChecked[DCACHE_LSU_PORT_NUM];            // TRUE after last row results checked in DONE
    logic [6:0] staleCounter[DCACHE_LSU_PORT_NUM];
    localparam STALE_TIMEOUT = 32;
    logic searchPortBusy[DCACHE_ARRAY_PORT_NUM];          // Lock signal to arbiter
    DCacheArrayPortIndex searchArrayPort[DCACHE_LSU_PORT_NUM]; // Which array port the search uses

    logic currentReqValid[DCACHE_LSU_PORT_NUM];      // Granted request on this port
    logic currentReqOrPending[DCACHE_LSU_PORT_NUM];  // Granted OR pending store request
    logic searchMissWriteDetectedComb[DCACHE_LSU_PORT_NUM]; // Comb: registered flag OR same-cycle write match
    logic searchPortConflict[DCACHE_LSU_PORT_NUM];   // Another search already using our target port
    logic muxMshrNeedsCachePort;                     // Any MSHR requesting cache access

    // Captured request tag and array port for search trigger
    DCacheTagPath capturedReqTag[DCACHE_LSU_PORT_NUM];
    DCacheArrayPortIndex capturedArrayPort[DCACHE_LSU_PORT_NUM];

    // ============================================
    // Real Hit/Miss Monitoring (independent of delay mechanism)
    // ============================================
    // These counters capture the ACTUAL tag comparison result (repIsHit[p])
    // at the moment a request enters TAG stage, before any delay processing.
    // This gives accurate cache hit/miss rates for performance analysis.

    // Accumulated counters (all accesses including replays)
    DataPath realLoadHitCount;
    DataPath realLoadMissCount;
    DataPath realStoreHitCount;
    DataPath realStoreMissCount;

    // Unique access counters (first access only, filtered by no MSHR conflict)
    // These count each unique address access only once
    DataPath uniqueLoadHitCount;
    DataPath uniqueLoadMissCount;
    DataPath uniqueStoreHitCount;
    DataPath uniqueStoreMissCount;

    // Edge detection for new requests entering TAG stage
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

        // Per-port sequential search controller for FA search delay
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            if (port.rst) begin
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
            else if (!FADCACHE_SEQUENTIAL_SEARCH_ENABLE) begin
                searchState[r] <= SEARCH_IDLE;
            end
            else begin
                case (searchState[r])
                    SEARCH_IDLE: begin
                        // Don't start new searches when MSHR needs a cache port
                        // (for multi-row FA). Active searches complete first, then
                        // MSHR gets the freed port. Prevents both ports being locked
                        // simultaneously by new searches while MSHR is waiting.
                        if (currentReqOrPending[r] && !searchPortConflict[r]
                            && !(DCACHE_INDEX_NUM > 1 && muxMshrNeedsCachePort)) begin
                            searchState[r] <= SEARCH_ACTIVE;
                            searchRow[r] <= '0;  // Start from row 0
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
                        // Check tag comparison results from the PREVIOUS row
                        // (tag array has 1-cycle read latency)
                        if (searchRow[r] > 0) begin
                            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                if (tagArrayDataOutTmp[w][searchArrayPort[r]] == searchReqTag[r] &&
                                    tagArrayValidOutTmp[w][searchArrayPort[r]] &&
                                    !searchResultHit[r]  // First hit wins
                                ) begin
                                    searchResultHit[r] <= TRUE;
                                    searchHitWay[r] <= w[DCACHE_WAY_BIT_NUM-1:0];
                                    searchHitRow[r] <= searchRow[r] - 1;
                                end
                            end
`ifdef FADCACHE_DEBUG_SEARCH
                            if (DCACHE_INDEX_NUM > 1) begin
                                $write("[FaDC @%0t] p%0d tag=%08h Row%0d:",
                                    $time, r, searchReqTag[r], searchRow[r]-1);
                                for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                    if (!tagArrayValidOutTmp[w][searchArrayPort[r]])
                                        $write(" --------");
                                    else if (tagArrayDataOutTmp[w][searchArrayPort[r]] == searchReqTag[r])
                                        $write(" %08h*", tagArrayDataOutTmp[w][searchArrayPort[r]]);
                                    else
                                        $write(" %08h.", tagArrayDataOutTmp[w][searchArrayPort[r]]);
                                end
                                $display("");
                            end
`endif
                        end

                        // Detect MSHR writes of our tag to already-scanned rows.
                        // If an MSHR writes our tag to a row we already passed,
                        // the search misses it and would report a false MISS.
                        // This causes duplicate tag entries when the MSHR
                        // completes before serve (mshrAddrHit becomes invisible).
                        if (DCACHE_INDEX_NUM > 1) begin
                            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                    muxInReg[p].tagDataIn == searchReqTag[r])
                                    searchMissWriteDetected[r] <= TRUE;
                            end
                        end

                        if (searchRow[r] == DCACHE_INDEX_NUM - 1) begin
                            // Last row's address was presented; results arrive next cycle
                            searchState[r] <= SEARCH_DONE;
                            searchResultValid[r] <= TRUE;
                            // Precise invalidation: only invalidate if a tag write
                            // targets the exact row+way of our hit.
                            if (searchResultHit[r]) begin
                                // Hit found in a previously-checked row — check row AND way
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == searchHitRow[r] &&
                                        muxInReg[p].evictWay == searchHitWay[r])
                                        searchResultValid[r] <= FALSE;
                                end
                            end
                            else if (searchRow[r] > 0) begin
                                // No prior hit, but a hit may be found THIS cycle
                                // in row searchRow-1 (NBA not visible yet).
                                // Conservative: can't check way, just check row.
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == (searchRow[r] - 1))
                                        searchResultValid[r] <= FALSE;
                                end
                            end
                            // If a write of our tag was detected during the search
                            // and the result is MISS, the data was placed in an
                            // already-scanned row. Force invalid to prevent
                            // duplicate MSHR allocation.
                            if (searchMissWriteDetected[r] && !searchResultHit[r])
                                searchResultValid[r] <= FALSE;
                        end
                        else begin
                            searchRow[r] <= searchRow[r] + 1;
                        end
                    end
                    SEARCH_DONE: begin
                        // Check the LAST row's tag comparison results
                        // (only runs once on first DONE cycle, guarded by lastRowChecked)
                        if (!lastRowChecked[r]) begin
                            lastRowChecked[r] <= TRUE;
                            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                if (tagArrayDataOutTmp[w][searchArrayPort[r]] == searchReqTag[r] &&
                                    tagArrayValidOutTmp[w][searchArrayPort[r]] &&
                                    !searchResultHit[r]
                                ) begin
                                    searchResultHit[r] <= TRUE;
                                    searchHitWay[r] <= w[DCACHE_WAY_BIT_NUM-1:0];
                                    searchHitRow[r] <= DCacheIndexPath'(DCACHE_INDEX_NUM - 1);
                                end
                            end
                            if (!searchResultHit[r]) begin
                                // No prior hit — a hit may be found on the last row
                                // (NBA not yet visible). Conservative: can't check way.
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == DCacheIndexPath'(DCACHE_INDEX_NUM - 1))
                                        searchResultValid[r] <= FALSE;
                                end
                            end
                            else begin
                                // Hit was found on a previous row — check row AND way
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == searchHitRow[r] &&
                                        muxInReg[p].evictWay == searchHitWay[r])
                                        searchResultValid[r] <= FALSE;
                                end
                            end
`ifdef FADCACHE_DEBUG_SEARCH
                            if (DCACHE_INDEX_NUM > 1) begin
                                // Print last row's tag contents
                                $write("[FaDC @%0t] p%0d tag=%08h Row%0d:",
                                    $time, r, searchReqTag[r], DCACHE_INDEX_NUM-1);
                                for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                    if (!tagArrayValidOutTmp[w][searchArrayPort[r]])
                                        $write(" --------");
                                    else if (tagArrayDataOutTmp[w][searchArrayPort[r]] == searchReqTag[r])
                                        $write(" %08h*", tagArrayDataOutTmp[w][searchArrayPort[r]]);
                                    else
                                        $write(" %08h.", tagArrayDataOutTmp[w][searchArrayPort[r]]);
                                end
                                $display("");
                                // Print search result summary
                                // searchResultHit[r] has rows 0..N-2; check last row inline
                                begin
                                    automatic logic dbgHit;
                                    automatic int dbgRow, dbgWay;
                                    dbgHit = searchResultHit[r];
                                    dbgRow = searchHitRow[r];
                                    dbgWay = searchHitWay[r];
                                    if (!dbgHit) begin
                                        for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                                            if (tagArrayDataOutTmp[w][searchArrayPort[r]] == searchReqTag[r] &&
                                                tagArrayValidOutTmp[w][searchArrayPort[r]]) begin
                                                dbgHit = 1'b1;
                                                dbgRow = DCACHE_INDEX_NUM - 1;
                                                dbgWay = w;
                                            end
                                        end
                                    end
                                    if (dbgHit)
                                        $display("[FaDC @%0t] p%0d SEARCH RESULT: HIT row=%0d way=%0d",
                                            $time, r, dbgRow, dbgWay);
                                    else
                                        $display("[FaDC @%0t] p%0d SEARCH RESULT: MISS",
                                            $time, r);
                                end
                            end
`endif
                        end
                        else begin
                            // Subsequent DONE cycles: precise invalidation
                            // only if tag write targets the exact hit row+way.
                            if (searchResultHit[r]) begin
                                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                        muxInReg[p].indexIn == searchHitRow[r] &&
                                        muxInReg[p].evictWay == searchHitWay[r])
                                        searchResultValid[r] <= FALSE;
                                end
                            end
                        end

                        // Continue detecting writes of our tag during DONE
                        // (MSHR could write our tag after search finished but
                        // before the result is served). If detected and result
                        // is MISS, invalidate to prevent duplicate allocation.
                        if (DCACHE_INDEX_NUM > 1) begin
                            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                                if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                                    muxInReg[p].tagDataIn == searchReqTag[r])
                                    searchMissWriteDetected[r] <= TRUE;
                            end
                            if (searchMissWriteDetected[r] && !searchResultHit[r])
                                searchResultValid[r] <= FALSE;
                        end

                        if (currentReqValid[r]) begin
                            if (searchPortConflict[r]) begin
                                // Port conflict — drop to IDLE, will retry next cycle
                                searchState[r] <= SEARCH_IDLE;
                            end
                            else if (DCACHE_INDEX_NUM > 1 && muxMshrNeedsCachePort) begin
                                // MSHR needs a port — stay in DONE (don't start new
                                // search that would lock a port). Current request already
                                // served via mux output. Next request starts when MSHR done.
                                // Reset stale counter since we had a valid request.
                                staleCounter[r] <= '0;
                            end
                            else if (DCACHE_INDEX_NUM > 1 &&
                                     searchReqTag[r] != capturedReqTag[r]) begin
                                // Tag mismatch in multi-row mode: stay in DONE to give
                                // the matching load a chance to arrive. The mismatched
                                // request gets mshrConflict=TRUE (replay) from the mux
                                // output. Increment stale counter; after STALE_TIMEOUT,
                                // go to IDLE so a fresh search can start.
                                // This prevents livelock from alternating searches.
                                staleCounter[r] <= staleCounter[r] + 1;
                                if (staleCounter[r] >= STALE_TIMEOUT)
                                    searchState[r] <= SEARCH_IDLE;
                            end
                            else begin
                                // Tag match (or INDEX=0) — serve and start new search.
                                // For multi-row: wait until lastRowChecked is TRUE before
                                // restarting. Otherwise the ACTIVE restart's NBA
                                // (lastRowChecked <= FALSE) overwrites the lastRowChecked
                                // <= TRUE NBA from the first DONE cycle, so the mux output
                                // never sees lastRowChecked=TRUE and GENUINE MISS never fires.
                                if (DCACHE_INDEX_NUM <= 1 || lastRowChecked[r]) begin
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
                                // else: DCACHE_INDEX_NUM > 1 && !lastRowChecked
                                // Stay in DONE one more cycle so lastRowChecked
                                // becomes TRUE and the mux can evaluate GENUINE MISS.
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

        // ============================================
        // Real Hit/Miss Counter Logic
        // ============================================
        // Count actual cache hits/misses based on immediate tag comparison (repIsHit),
        // independent of the delay mechanism. This captures TRUE cache behavior.

        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            if (port.rst) begin
                prevGrantTagStg[p] <= FALSE;
            end
            else begin
                prevGrantTagStg[p] <= portInRegGrantTagStg[p];
            end
        end

        if (port.rst) begin
            realLoadHitCount <= '0;
            realLoadMissCount <= '0;
            realStoreHitCount <= '0;
            realStoreMissCount <= '0;
            uniqueLoadHitCount <= '0;
            uniqueLoadMissCount <= '0;
            uniqueStoreHitCount <= '0;
            uniqueStoreMissCount <= '0;
        end
        else begin
            // Temporary increment flags for this cycle
            logic incLoadHit, incLoadMiss, incStoreHit, incStoreMiss;
            logic incUniqueLoadHit, incUniqueLoadMiss, incUniqueStoreHit, incUniqueStoreMiss;
            incLoadHit = FALSE;
            incLoadMiss = FALSE;
            incStoreHit = FALSE;
            incStoreMiss = FALSE;
            incUniqueLoadHit = FALSE;
            incUniqueLoadMiss = FALSE;
            incUniqueStoreHit = FALSE;
            incUniqueStoreMiss = FALSE;

            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                // Detect rising edge: new request just entered TAG stage
                if (portInRegGrantTagStg[p] && !prevGrantTagStg[p]) begin
                    // Identify request type from portInRegTagStg[p]
                    // This holds cacheArrayInSel - the request index assigned to this port
                    // Indices 0 to DCACHE_LSU_READ_PORT_NUM-1 are loads
                    // Index DCACHE_LSU_WRITE_PORT_BEGIN is store
                    // Indices >= DCACHE_LSU_PORT_NUM are MSHRs (don't count)

                    // Check if this is a replay:
                    // 1. portBusy[r] - replay during busy counter cooldown
                    // 2. mshrConflict[p] - replay due to MSHR conflict (address being fetched)
                    // Only count FIRST access, not replays
                    logic isReplayLoad, isReplayStore;
                    isReplayLoad = FALSE;
                    isReplayStore = FALSE;

                    if (portInRegTagStg[p] < DCACHE_LSU_PORT_NUM) begin
                        // Check both search delay replays and MSHR conflict replays
                        if ((searchState[portInRegTagStg[p]] != SEARCH_DONE && FADCACHE_SEQUENTIAL_SEARCH_ENABLE) || mshrConflict[p]) begin
                            if (portInRegTagStg[p] < DCACHE_LSU_READ_PORT_NUM) begin
                                isReplayLoad = TRUE;
                            end
                            else if (portInRegTagStg[p] == DCACHE_LSU_WRITE_PORT_BEGIN) begin
                                isReplayStore = TRUE;
                            end
                        end
                    end

                    if (portInRegTagStg[p] < DCACHE_LSU_READ_PORT_NUM && !isReplayLoad) begin
                        // This is a first-access load request - count it
                        // In multi-row FA mode, repIsHit only checks the address-derived
                        // row, but data may be in any row (placed by global LRU).
                        // Use the search result instead, which scanned all rows.
                        logic loadHitDetected;
                        if (DCACHE_INDEX_NUM > 1)
                            loadHitDetected = searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]];
                        else
                            loadHitDetected = repIsHit[p];
                        if (loadHitDetected) begin
                            incLoadHit = TRUE;
                            incUniqueLoadHit = TRUE;
                        end
                        else begin
                            incLoadMiss = TRUE;
                            incUniqueLoadMiss = TRUE;
                        end
                    end
                    else if (portInRegTagStg[p] == DCACHE_LSU_WRITE_PORT_BEGIN && !isReplayStore) begin
                        // This is a first-access store request - count it
                        logic storeHitDetected;
                        if (DCACHE_INDEX_NUM > 1)
                            storeHitDetected = searchResultHit[portInRegTagStg[p]] && searchResultValid[portInRegTagStg[p]];
                        else
                            storeHitDetected = repIsHit[p];
                        if (storeHitDetected) begin
                            incStoreHit = TRUE;
                            incUniqueStoreHit = TRUE;
                        end
                        else begin
                            incStoreMiss = TRUE;
                            incUniqueStoreMiss = TRUE;
                        end
                    end
                    // MSHRs (indices >= DCACHE_LSU_PORT_NUM) - don't count as load/store
                end
            end

            // Update all access counters
            realLoadHitCount <= realLoadHitCount + (incLoadHit ? 1 : 0);
            realLoadMissCount <= realLoadMissCount + (incLoadMiss ? 1 : 0);
            realStoreHitCount <= realStoreHitCount + (incStoreHit ? 1 : 0);
            realStoreMissCount <= realStoreMissCount + (incStoreMiss ? 1 : 0);

            // Update unique access counters
            uniqueLoadHitCount <= uniqueLoadHitCount + (incUniqueLoadHit ? 1 : 0);
            uniqueLoadMissCount <= uniqueLoadMissCount + (incUniqueLoadMiss ? 1 : 0);
            uniqueStoreHitCount <= uniqueStoreHitCount + (incUniqueStoreHit ? 1 : 0);
            uniqueStoreMissCount <= uniqueStoreMissCount + (incUniqueStoreMiss ? 1 : 0);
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

        // Detect MSHR needing a cache port (for search gating)
        muxMshrNeedsCachePort = FALSE;
        for (int m = 0; m < MSHR_NUM; m++) begin
            if (port.mshrCacheReq[m])
                muxMshrNeedsCachePort = TRUE;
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
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            portIn = port.cacheArrayInSel[p];
            port.tagArrayWE[p]       = muxIn[ portIn ].tagWE;
            port.tagArrayWriteWay[p] = muxIn[ portIn ].evictWay;
            port.tagArrayIndexIn[p]  = muxIn[ portIn ].indexIn;
            port.tagArrayDataIn[p]   = muxIn[ portIn ].tagDataIn;
            port.tagArrayValidIn[p]  = muxIn[ portIn ].tagValidIn;
        end

        // --- Search controller: capture request tag and array port ---
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            capturedReqTag[r] = '0;
            capturedArrayPort[r] = '0;
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                    capturedReqTag[r] = muxInReg[p].tagDataIn;
                    capturedArrayPort[r] = p[DCACHE_ARRAY_PORT_NUM_BIT_WIDTH-1:0];
                end
            end
            // For stores blocked at arbiter (IDLE state trigger)
            if (r >= DCACHE_LSU_READ_PORT_NUM && port.lsuCacheReq[r] && searchState[r] == SEARCH_IDLE) begin
                capturedReqTag[r] = muxIn[r].tagDataIn;
                // Assign store to port 1 so it doesn't conflict with load on port 0.
                // Without this, both searches drive tagArrayIndexIn[0] and corrupt each other.
                capturedArrayPort[r] = r[DCACHE_ARRAY_PORT_NUM_BIT_WIDTH-1:0];
            end

            // --- Search controller: port conflict detection ---
            // Prevent two searches from using the same array port.
            // This can happen when MSHR takes port 0, load gets port 1,
            // and store also wants port 1.
            searchPortConflict[r] = FALSE;
            if (DCACHE_INDEX_NUM > 1) begin
                for (int other = 0; other < DCACHE_LSU_PORT_NUM; other++) begin
                    if (other != r &&
                        searchState[other] != SEARCH_IDLE &&
                        searchArrayPort[other] == capturedArrayPort[r])
                        searchPortConflict[r] = TRUE;
                end
            end
        end

        // --- Search controller: port locking and tag array override ---
        // For INDEX=0 (single row), no port locking or tag override needed.
        // For INDEX>0, lock the array port used by an active search so the
        // search controller can drive tagArrayIndexIn with searchRow.
        // Active searches lock ports. MSHR waits at most 2 cycles for searches
        // to complete. New searches are prevented from starting when MSHR needs
        // a port (gated in FSM IDLE→ACTIVE and DONE→ACTIVE transitions).
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            searchPortBusy[p] = FALSE;
        end
        if (DCACHE_INDEX_NUM > 1) begin
            for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                if (searchState[r] == SEARCH_ACTIVE)
                    searchPortBusy[searchArrayPort[r]] = TRUE;
            end
        end
        port.searchPortBusy = searchPortBusy;

        // During SEARCH_ACTIVE with INDEX>0, override tagArrayIndexIn on the
        // locked port to drive searchRow, and suppress tag writes so the search
        // controller's read is not corrupted.
        if (DCACHE_INDEX_NUM > 1) begin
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

        // --- Tag access stage (D$TAG, MemoryTagAccessStage).
        tagArrayDataOutTmp = port.tagArrayDataOut;
        tagArrayValidOutTmp = port.tagArrayValidOut;

        // Hit/miss detection
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            mshrConflict[p] = FALSE;
            mshrReadHit[p] = FALSE;
            mshrAddrHit[p] = FALSE;
            mshrAddrHitMSHRID[p] = '0;
            mshrReadData[p] = '0;
            for (int m = 0; m < MSHR_NUM; m++) begin
                if (port.mshrValid[m] &&
                    muxInReg[p].indexIn == FaToIndexPartFromFullAddr(port.mshrAddr[m])
                ) begin
                    mshrConflict[p] = TRUE;

                    // When request addr hits mshr,
                    // 1. the mshr allocator load must bypass data from MSHR,
                    // 2. other loads can bypass data from MSHR if possible.
                    if (muxInReg[p].tagDataIn == FaToTagPartFromFullAddr(port.mshrAddr[m])) begin
                        // To bypass data from MSHR.
                        if (port.mshrPhase[m] >= MSHR_PHASE_MISS_WRITE_CACHE_REQUEST) begin
                            mshrReadHit[p] = TRUE;
                        end
                        mshrAddrHit[p] = TRUE;
                        mshrAddrHitMSHRID[p] = m;
                        mshrReadData[p] = portMSHRData[m];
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

        // --- Per-port search state detection (per LSU port) ---
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            currentReqValid[r] = FALSE;
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                if (portInRegTagStg[p] == r && portInRegGrantTagStg[p])
                    currentReqValid[r] = TRUE;
            end

            // For store ports blocked at arbiter: detect pending request to trigger search.
            // Stores are blocked at the arbiter during IDLE/SEARCHING, so they never get
            // a grant. We detect the raw lsuCacheReq to trigger IDLE→SEARCHING.
            if (r >= DCACHE_LSU_READ_PORT_NUM && port.lsuCacheReq[r] && searchState[r] == SEARCH_IDLE)
                currentReqOrPending[r] = TRUE;
            else
                currentReqOrPending[r] = currentReqValid[r];

            // Export to arbiter: block stores during IDLE and ACTIVE
            port.pendingSearchActive[r] = (searchState[r] != SEARCH_DONE) && (FADCACHE_SEQUENTIAL_SEARCH_ENABLE);
        end

        // Export real hit/miss counters
        port.realLoadHitCount = realLoadHitCount;
        port.realLoadMissCount = realLoadMissCount;
        port.realStoreHitCount = realStoreHitCount;
        port.realStoreMissCount = realStoreMissCount;

        // Export unique access counters
        port.uniqueLoadHitCount = uniqueLoadHitCount;
        port.uniqueLoadMissCount = uniqueLoadMissCount;
        port.uniqueStoreHitCount = uniqueStoreHitCount;
        port.uniqueStoreMissCount = uniqueStoreMissCount;

        // Combinational version of searchMissWriteDetected: includes
        // the registered flag PLUS a same-cycle check for writes of
        // our tag happening right now. This closes the 1-cycle NBA
        // gap that would otherwise allow a GENUINE MISS to be served
        // before the always_ff invalidation takes effect.
        for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
            searchMissWriteDetectedComb[r] = searchMissWriteDetected[r];
            if (DCACHE_INDEX_NUM > 1) begin
                for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                    if (portInRegGrantTagStg[p] && muxInReg[p].tagWE &&
                        muxInReg[p].tagDataIn == searchReqTag[r])
                        searchMissWriteDetectedComb[r] = TRUE;
                end
            end
        end

        // Tag array outputs with sequential search controller support
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            // Default: read from tag array
            for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                muxTagOut[r].tagDataOut[w] = tagArrayDataOutTmp[w][ portOutRegTagStg[r] ];
                muxTagOut[r].tagValidOut[w] = tagArrayValidOutTmp[w][ portOutRegTagStg[r] ];
            end

            if (r < DCACHE_LSU_PORT_NUM) begin
                // LSU port (load or store) - subject to sequential search delay
                if (!FADCACHE_SEQUENTIAL_SEARCH_ENABLE) begin
                    // No delay - pass through real result
                    muxTagOut[r].tagHit = repIsHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrConflict = mshrConflict[portOutRegTagStg[r]];
                    muxTagOut[r].mshrReadHit = mshrReadHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrAddrHit = mshrAddrHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[portOutRegTagStg[r]];
                    muxTagOut[r].mshrReadData = mshrReadData[portOutRegTagStg[r]];
                end
                else if (searchState[r] == SEARCH_DONE) begin
                    if (DCACHE_INDEX_NUM > 1) begin
                        // Multi-row: serve stored search results.
                        // CRITICAL: validate that the search was done for the SAME tag
                        // as the current request.  A different request can arrive on
                        // the same port while the original requester is in the replay
                        // queue.  Serving a stale result would give wrong data.
                        if (searchReqTag[r] == capturedReqTag[r]) begin
                            // Tag matches: serve stored search results.
                            // In FA mode with few index bits, mshrConflict (index-based)
                            // is almost always TRUE (all entries map to index 0).
                            // We bypass it using the address-precise mshrAddrHit instead.
                            if (searchResultHit[r] && searchResultValid[r] &&
                                (r >= DCACHE_LSU_READ_PORT_NUM ||   // Store: always bypass
                                 !mshrAddrHit[portOutRegTagStg[r]] ||  // Load: no MSHR for this addr
                                 mshrReadHit[portOutRegTagStg[r]]))    // Load: MSHR ready
                            begin
                                // HIT, safe to bypass mshrConflict.
                                muxTagOut[r].tagHit = TRUE;
                                muxTagOut[r].mshrConflict = FALSE;
                            end
                            else if (searchResultHit[r] && searchResultValid[r]) begin
                                // HIT, but load has active MSHR for same addr not ready.
                                // Must replay to let MSHR reach MISS_HANDLING_COMPLETE.
                                muxTagOut[r].tagHit = FALSE;
                                muxTagOut[r].mshrConflict = TRUE;
                            end
                            else if (!searchResultHit[r] && searchResultValid[r] &&
                                     !mshrAddrHit[portOutRegTagStg[r]] &&
                                     !mshrConflict[portOutRegTagStg[r]] &&
                                     !searchMissWriteDetectedComb[r] &&
                                     lastRowChecked[r]) begin
                                // GENUINE MISS: search confirmed data not in cache,
                                // no MSHR already allocated for this address,
                                // no other active MSHR (prevents eviction target
                                // collision), no MSHR write of our tag was
                                // detected during the search, AND the last row's
                                // tag results have been checked (without this,
                                // searchResultHit is incomplete — rows 0..N-2 only
                                // — and a GENUINE MISS can fire even though the
                                // entry exists in the last row).
                                muxTagOut[r].tagHit = FALSE;
                                muxTagOut[r].mshrConflict = FALSE;
                            end
                            else begin
                                // Invalid search (searchResultValid=FALSE) or miss
                                // with active MSHR already allocated for this addr.
                                // Must replay: invalid results can't determine hit/miss,
                                // and allowing mshrConflict=FALSE here would cause
                                // spurious MSHR allocation that fetches DummyData from
                                // memory and overwrites real cached data.
                                muxTagOut[r].tagHit = FALSE;
                                muxTagOut[r].mshrConflict = TRUE;
                            end
                        end
                        else begin
                            // Tag mismatch: different request arrived.
                            // Force replay via fake mshrConflict. The DONE→ACTIVE
                            // transition (in always_ff) already starts a new search
                            // for the correct tag.
                            muxTagOut[r].tagHit = FALSE;
                            muxTagOut[r].mshrConflict = TRUE;
                        end
                    end
                    else begin
                        // Single-row (INDEX=0): pass through live result
                        muxTagOut[r].tagHit = repIsHit[portOutRegTagStg[r]];
                        muxTagOut[r].mshrConflict = mshrConflict[portOutRegTagStg[r]];
                    end
                    // MSHR bypass always from live signals
                    muxTagOut[r].mshrReadHit = mshrReadHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrAddrHit = mshrAddrHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[portOutRegTagStg[r]];
                    muxTagOut[r].mshrReadData = mshrReadData[portOutRegTagStg[r]];
                end
                else begin
                    // BLOCK: IDLE or ACTIVE — force replay via mshrConflict=TRUE
                    // MSHR bypass signals pass through for loads with allocated MSHRs
                    muxTagOut[r].tagHit = FALSE;
                    muxTagOut[r].mshrConflict = TRUE;
                    muxTagOut[r].mshrReadHit = mshrReadHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrAddrHit = mshrAddrHit[portOutRegTagStg[r]];
                    muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[portOutRegTagStg[r]];
                    muxTagOut[r].mshrReadData = mshrReadData[portOutRegTagStg[r]];
                end
            end
            else begin
                // MSHR port - no delay, always use fresh result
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

        // Data array inputs
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            port.dataArrayDataIn[p]    = muxInReg[p].dataDataIn;
            port.dataArrayDirtyIn[p]   = muxInReg[p].dataDirtyIn;
            port.dataArrayWriteWay[p]  = muxInReg[p].tagWE ? muxInReg[p].evictWay : repHitWay[p];

            // If dataArrayDoesReadEvictedWay is valid, instead of a way of dataArrayReadWay,
            // a way specified by a replacement algorithm is read for eviction.
`ifdef RSD_USE_FA_DCACHE
            // FA mode: use the MSHR's saved evictWay directly, NOT the live
            // globalEvictEntry (replArrayResult). Between MSHR allocation and
            // VICTIM_REQUEST, globalEvictEntry may change (due to tagValidBitmap
            // updates), causing the wrong way to be read for victim writeback.
            if (muxInReg[p].isVictimEviction) begin
                port.dataArrayDoesReadEvictedWay[p] = FALSE;
                port.dataArrayReadWay[p] = muxInReg[p].evictWay;
            end
            else begin
                port.dataArrayDoesReadEvictedWay[p] = FALSE;
                port.dataArrayReadWay[p] = repHitWay[p];
            end
`else
            port.dataArrayDoesReadEvictedWay[p] = muxInReg[p].isVictimEviction;
            port.dataArrayReadWay[p] = repHitWay[p];
`endif

            port.dataArrayByteWE_In[p] = muxInReg[p].dataByteWE;
            port.dataArrayWE[p] =
                muxInReg[p].dataWE || (muxInReg[p].dataWE_OnTagHit && repIsHit[p]);
            port.dataArrayIndexIn[p]   = muxInReg[p].indexIn;
        end

        // Multi-row FA mode: suppress ALL default WE for LSU requests.
        // The default WE uses repIsHit (live tag comparison at row 0), which
        // is meaningless in multi-row mode where the hit could be at any row.
        // Without this, stores could spuriously write to row 0 even when the
        // search says miss/invalidated.
        if (DCACHE_INDEX_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (FADCACHE_SEQUENTIAL_SEARCH_ENABLE &&
                        portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                        port.dataArrayWE[p] = muxInReg[p].dataWE;  // Keep unconditional writes (MSHR)
                    end
                end
            end
        end

        // Multi-row data array override: when serving a stored search hit,
        // redirect the data array to the hit row and hit way for both reads
        // and writes (stores need dataArrayWE and dataArrayWriteWay too).
        // Only fire when the mux output actually served tagHit=TRUE.
        // For loads, this requires !mshrAddrHit || mshrReadHit (matching mux logic).
        if (DCACHE_INDEX_NUM > 1) begin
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
                        // Re-enable WE for stores on search hit
                        if (muxInReg[p].dataWE_OnTagHit)
                            port.dataArrayWE[p] = TRUE;
                    end
                end
            end
        end

        // 置き換え情報の更新
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            isReplSameIndex[p] = FALSE;

            for (int i = 0; i < p; i++) begin
                if (muxInReg[i].indexIn == muxInReg[p].indexIn) begin
                    isReplSameIndex[p] = TRUE;
                end
            end

            port.replArrayIndexIn[p] = muxInReg[p].indexIn;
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

        // Multi-row FA mode: suppress default LRU updates for LSU requests.
        // The default uses repIsHit/repHitWay (live at row 0), which is wrong
        // for multi-row mode. Only the search-hit override should update LRU.
        if (DCACHE_INDEX_NUM > 1) begin
            for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
                for (int r = 0; r < DCACHE_LSU_PORT_NUM; r++) begin
                    if (FADCACHE_SEQUENTIAL_SEARCH_ENABLE &&
                        portInRegTagStg[p] == r && portInRegGrantTagStg[p]) begin
                        // Suppress default repIsHit-based LRU update.
                        // Keep tagWE-based updates (for MSHR paths through LSU port — N/A,
                        // MSHRs don't go through LSU ports, but safe to keep).
                        if (!muxInReg[p].tagWE && !muxInReg[p].isVictimEviction)
                            port.replArrayWE[p] = FALSE;
                    end
                end
            end
        end

        // Multi-row LRU override: when serving a stored search hit, update
        // LRU with the stored hit row/way instead of the live repIsHit/repHitWay.
        // Only fire when mux output served tagHit=TRUE (matching data array override logic).
        if (DCACHE_INDEX_NUM > 1) begin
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

        // ---Data array access stage (D$DATA, MemoryAccessStage).
        // Data array outputs
        dataArrayDataOutTmp = port.dataArrayDataOut;
        dataArrayDirtyOutTmp = port.dataArrayDirtyOut;
        replArrayDataOutTmp = port.replArrayDataOut;
        for (int r = 0; r < DCACHE_MUX_PORT_NUM; r++) begin
            muxDataOut[r].dataDataOut = dataArrayDataOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].dataDirtyOut = dataArrayDirtyOutTmp[ portOutRegDataStg[r] ];
            muxDataOut[r].replDataOut = replArrayDataOutTmp[ portOutRegDataStg[r] ];
        end
    end

    // Output to each port.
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


endmodule : FaDCacheArrayPortMultiplexer


//
// Tag/data/dirty bits array.
//
module FaDCacheArray(FaDCacheIF.FaDCacheArray port);
    // Data array signals (per-way wide arrays with byte write enable, clean 64-bit)
    logic dataArrayWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheByteEnablePath dataArrayByteWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath dataArrayIndex[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayIn[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDirtyIn[DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDirtyOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayReadWayReg[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayReadWay[DCACHE_ARRAY_PORT_NUM];
    logic           dataArrayDoesReadEvictedWayReg[DCACHE_ARRAY_PORT_NUM];

    // Tag array signals
    logic tagArrayWE[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath tagArrayIndex[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayIn[DCACHE_ARRAY_PORT_NUM];
    DCacheTagValidPath tagArrayOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    // Temporal signals for Vivado
    logic [$bits(DCacheTagValidPath)-1:0] tagArrayOutTmp[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

`ifndef RSD_USE_FA_DCACHE
    // Replacement array signals (per-set LRU, SA mode only)
    logic replArrayWE[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath replArrayWE_Flat[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath replArrayIndex[DCACHE_ARRAY_PORT_NUM];
    logic replArrayIn[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath replArrayInFlat[DCACHE_ARRAY_PORT_NUM];
    logic replArrayOut[DCACHE_TREE_LRU_STATE_BIT_NUM][DCACHE_ARRAY_PORT_NUM];
    DCacheTreeLRU_StatePath replArrayOutFlat[DCACHE_ARRAY_PORT_NUM];
`endif
    DCacheWayPath replArrayResult[DCACHE_ARRAY_PORT_NUM];

`ifdef RSD_USE_FA_DCACHE
    // Global tree-LRU state register (FA mode)
    FaDCacheGlobalLRU_StatePath globalLRU_State;
    FaDCacheEntryPath globalEvictEntry;
    // Bitmap tracking which tag entries are valid (mirrors tagArray valid bits)
    logic [FADCACHE_TOTAL_ENTRIES-1:0] tagValidBitmap;
`endif

    // Reset signals
    DCacheIndexPath rstIndex;

    always_ff @(posedge port.clk) begin
        if (port.rstStart)
            rstIndex <= '0;
        else if (DCACHE_INDEX_NUM > 1)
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

`ifdef RSD_USE_FA_DCACHE
    // Global LRU register update (FA mode)
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            // Initialize with phantom clamp mask so eviction never targets
            // phantom entries [TOTAL_ENTRIES, POW2-1] from the start.
            globalLRU_State <= FaGlobalLRU_GetPhantomClampMask();
        end
        else begin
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
            // Re-apply phantom clamp: force LRU nodes whose right subtree
            // is entirely phantom to always steer eviction left.
            // NBA "last assignment wins" ensures this overrides any update above.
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

    // Tag valid bitmap: track which entries have valid tags.
    // Uses the same tagArrayWE/tagArrayIn signals that drive the tag RAMs,
    // so the bitmap stays perfectly in sync with the tag array contents.
    // Additionally, speculatively marks entries when MSHRs allocate to prevent
    // concurrent MSHRs from picking the same invalid entry as eviction target.
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            tagValidBitmap <= '0;
        end
        else begin
            // Speculative: mark entry as claimed when MSHR allocates.
            // Placed first so authoritative tag writes below take priority
            // (last NBA wins in SystemVerilog).
            for (int i = 0; i < MSHR_NUM; i++) begin
                if (port.initMSHR[i])
                    tagValidBitmap[globalEvictEntry] <= 1'b1;
            end
            // Authoritative: track actual tag writes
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


    generate
        for (genvar way = 0; way < DCACHE_WAY_NUM; way++) begin
            // Data array instance (per-way, clean 64-bit with byte write enable)
            BlockTrueDualPortRAM_ByteWE #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( DCACHE_LINE_BIT_WIDTH ),
                .BYTE_NUM( DCACHE_LINE_BYTE_NUM )
                //.PORT_NUM( DCACHE_ARRAY_PORT_NUM )
            ) dataArray (
                .clk( port.clk ),
                .we( dataArrayWE[way] ),
                .byteWE( dataArrayByteWE[way] ),
                .rwa( dataArrayIndex ),
                .wv( dataArrayIn ),
                .rv( dataArrayOut[way] )
            );

            // Dirty array instance
            // The dirty array is synchronized with the data array.
            BlockTrueDualPortRAM #(
                .ENTRY_NUM( DCACHE_INDEX_NUM ),
                .ENTRY_BIT_SIZE( 1 ),
                //.PORT_NUM( DCACHE_ARRAY_PORT_NUM )
                .MAPS_TO_SRAM_MACRO( 0 )  // 1-bit array: flip-flops in ASIC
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

`ifndef RSD_USE_FA_DCACHE
        // Replacement array instance (per-set LRU, used in SA mode only)
        // This array is not used when the number of ways is one.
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
`endif
    endgenerate


    always_comb begin

        // Replacement signals
        //
`ifdef RSD_USE_FA_DCACHE
        // FA mode: global LRU — eviction target is the globally LRU entry,
        // but prefer an invalid (empty) entry if one exists.
        if (|(~tagValidBitmap)) begin
            // At least one invalid entry — use it instead of evicting a valid one
            globalEvictEntry = FaFindFirstInvalidEntry(tagValidBitmap);
        end
        else begin
            // All entries valid — fall back to tree-PLRU eviction
            globalEvictEntry = FaGlobalLRU_CalcEvictedEntry(globalLRU_State);
        end
        port.globalLRU_EvictEntry = globalEvictEntry;
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            replArrayResult[p] = FaEntryToWay(globalEvictEntry);
            port.replArrayDataOut[p] = replArrayResult[p];
        end
`else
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
`endif

        // Data array signals
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayIndex[p] = port.dataArrayIndexIn[p];
            dataArrayIn[p] = port.dataArrayDataIn[p];
            dataArrayDirtyIn[p] = port.dataArrayDirtyIn[p];
            for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
                dataArrayWE[way][p] = (port.dataArrayWriteWay[p] == way) ? port.dataArrayWE[p] : FALSE;
                dataArrayByteWE[way][p] = port.dataArrayByteWE_In[p];
            end
        end


        // *** Hack for Vivado...
        // Assign temporal signal from tagArray
        tagArrayOut = tagArrayOutTmp;

        // Way select and output extraction
        for (int p = 0; p < DCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayReadWay[p] =
                dataArrayDoesReadEvictedWayReg[p] ? replArrayResult[p] : dataArrayReadWayReg[p];
            port.dataArrayDataOut[p] = dataArrayOut[dataArrayReadWay[p]][p];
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
                    dataArrayWE[way][p] = FALSE;
                    dataArrayByteWE[way][p] = '0;
                    tagArrayWE[way][p] = FALSE;
                end
            end

            // Port 0 is used for reset.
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

`ifndef RSD_USE_FA_DCACHE
            replArrayIndex[0] = rstIndex;
            for (int i = 0; i < DCACHE_TREE_LRU_STATE_BIT_NUM; i++) begin
                replArrayWE[i][0] = TRUE;
                replArrayInFlat[0] = 0;
                replArrayIn[i][0] = 0;
            end
`endif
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
    FaDCacheIF port(lsu.clk, lsu.rst, lsu.rstStart);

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
    logic dcReadUncachableReg[DCACHE_LSU_READ_PORT_NUM];
    ActiveListIndexPath dcReadActiveListPtrReg[DCACHE_LSU_READ_PORT_NUM];

    logic dcWriteReqReg;
    PhyAddrPath dcWriteAddrReg;
    logic dcWriteUncachableReg;


    logic lsuLoadHasAllocatedMSHR[DCACHE_LSU_READ_PORT_NUM];
    MSHR_IndexPath lsuLoadMSHRID[DCACHE_LSU_READ_PORT_NUM];
    logic lsuStoreHasAllocatedMSHR[DCACHE_LSU_WRITE_PORT_NUM];
    MSHR_IndexPath lsuStoreMSHRID[DCACHE_LSU_WRITE_PORT_NUM];

    // MSHRからのLoad
    logic lsuMSHRAddrHit[DCACHE_LSU_READ_PORT_NUM];
    MSHR_IndexPath lsuMSHRAddrHitMSHRID[DCACHE_LSU_READ_PORT_NUM];
    logic lsuMSHRReadHit[DCACHE_LSU_READ_PORT_NUM];
    DCacheLinePath lsuMSHRReadData[DCACHE_LSU_READ_PORT_NUM];

    //
    logic lsuMakeMSHRCanBeInvalidDirect[MSHR_NUM];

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
            end
            for (int i = 0; i < DCACHE_LSU_PORT_NUM; i++) begin
                lsuCacheGrtReg[i] <= FALSE;
            end
            dcWriteReqReg <= '0;
        end
        else begin
            // Registers always update — no freeze.
            // With the replay approach, the pending slot tracks addresses
            // independently; freezing registers caused deadlock when
            // a pending instruction was flushed (slot never cleared,
            // registers locked forever).
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                dcReadReqReg[i] <= lsu.dcReadReq[i];
                dcReadAddrRegTagStg[i] <= lsu.dcReadAddr[i];
                dcReadUncachableReg[i] <= lsu.dcReadUncachable[i];
                dcReadActiveListPtrReg[i] <= lsu.dcReadActiveListPtr[i];
                lsuCacheGrtReg[i] <= port.lsuCacheGrt[i];
            end
            // Store and MSHR grant ports update normally
            for (int i = DCACHE_LSU_READ_PORT_NUM; i < DCACHE_LSU_PORT_NUM; i++) begin
                lsuCacheGrtReg[i] <= port.lsuCacheGrt[i];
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

`ifndef RSD_SYNTHESIS
    // Monitor cache FA mode changes from CSR
    logic prevFA_Mode;
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            prevFA_Mode <= 1'b0;
        end
        else begin
            prevFA_Mode <= cacheSystem.dcacheFA_Mode;
            if (prevFA_Mode != cacheSystem.dcacheFA_Mode) begin
                $display("[FaDCache] Cache mode changed: FA_Mode = %0d (0=SA, 1=FA)",
                         cacheSystem.dcacheFA_Mode);
            end
        end
    end
`endif

    always_comb begin

        // --- In the address execution stage (MemoryExecutionStage)
        // Load request
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin

            port.lsuCacheReq[(i+DCACHE_LSU_READ_PORT_BEGIN)] = lsu.dcReadReq[i];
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
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            hit[i] = FALSE;
            if (port.lsuMuxTagOut[(i+DCACHE_LSU_READ_PORT_BEGIN)].tagHit && lsuCacheGrtReg[(i+DCACHE_LSU_READ_PORT_BEGIN)]) begin
                hit[i] = TRUE;
            end
        end

        //
        // --- In the data array access stage.
        // Load data from a cache line.
        //
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            // Read data address is aligned to word boundary in ReadDataFromLine.
            lsu.dcReadData[i] = port.lsuMuxDataOut[i].dataDataOut;
            lsu.dcReadHit[i] = hit[i];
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

            port.lsuCacheReq[(i+DCACHE_LSU_WRITE_PORT_BEGIN)] = lsu.dcWriteReq;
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

        // Read requests from a memory execution stage.
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            missReq[i] =
                !hit[i] &&
                !port.lsuMuxTagOut[i].mshrConflict &&
                dcReadReqReg[i] &&
                lsuCacheGrtReg[i];
            missAddr[i] = dcReadAddrRegTagStg[i];
            missIsUncachable[i] = dcReadUncachableReg[i];
            missActiveListPtr[i] = dcReadActiveListPtrReg[i];
        end

        // Write requests from a store queue committer.
        for (int i = DCACHE_LSU_WRITE_PORT_BEGIN; i < DCACHE_LSU_WRITE_PORT_NUM + DCACHE_LSU_READ_PORT_NUM; i++) begin
            assert(DCACHE_LSU_WRITE_PORT_NUM == 1);
            missReq[i] = !hit[i] && !port.lsuMuxTagOut[i].mshrConflict &&
                         dcWriteReqReg && lsuCacheGrtReg[i];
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
                    // At INDEX=0 (FA mode), all indices are 0, so this serializes all misses.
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
            if (!missReq[i] || mshrConflict[i]) begin
                // This access hits the cache or is invalid.
                // An access with the same index cannot enter to the MSHR.
                continue;
            end

            // Search free MSHR entry and allocate.
            for (int m = 0; m < MSHR_NUM; m++) begin
                if (!port.mshrValid[m] && !portInitMSHR[m]) begin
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

        // Output control signals
        // Busy when there's an MSHR conflict (real, not from pending delay).
        // FA search delay uses backend stall, not replay.
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.dcReadBusy[i] = mshrConflict[i];
        end
        lsu.dcWriteBusy = mshrConflict[DCACHE_LSU_WRITE_PORT_BEGIN];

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

    // ============================================
    // Simulation: Display Real Hit/Miss Statistics
    // ============================================
`ifndef RSD_SYNTHESIS
    final begin
        $display("");
        $display("=== FaDCache Real Hit/Miss Statistics ===");
        $display("(Based on actual tag comparison, independent of delay mechanism)");
        $display("Sequential Search: %s", FADCACHE_SEQUENTIAL_SEARCH_ENABLE ? "enabled" : "disabled");
        $display("");
        $display("--- All Accesses (including replays) ---");
        $display("Load Hits:   %0d", port.realLoadHitCount);
        $display("Load Misses: %0d", port.realLoadMissCount);
        $display("Store Hits:  %0d", port.realStoreHitCount);
        $display("Store Misses: %0d", port.realStoreMissCount);
        if ((port.realLoadHitCount + port.realLoadMissCount) > 0) begin
            $display("Load Hit Rate:  %0.2f%%",
                100.0 * real'(port.realLoadHitCount) /
                real'(port.realLoadHitCount + port.realLoadMissCount));
        end
        if ((port.realStoreHitCount + port.realStoreMissCount) > 0) begin
            $display("Store Hit Rate: %0.2f%%",
                100.0 * real'(port.realStoreHitCount) /
                real'(port.realStoreHitCount + port.realStoreMissCount));
        end
        $display("");
        $display("--- Unique Accesses (first access only, no MSHR conflict) ---");
        $display("Load Hits:   %0d", port.uniqueLoadHitCount);
        $display("Load Misses: %0d", port.uniqueLoadMissCount);
        $display("Store Hits:  %0d", port.uniqueStoreHitCount);
        $display("Store Misses: %0d", port.uniqueStoreMissCount);
        if ((port.uniqueLoadHitCount + port.uniqueLoadMissCount) > 0) begin
            $display("Load Hit Rate:  %0.2f%%",
                100.0 * real'(port.uniqueLoadHitCount) /
                real'(port.uniqueLoadHitCount + port.uniqueLoadMissCount));
        end
        if ((port.uniqueStoreHitCount + port.uniqueStoreMissCount) > 0) begin
            $display("Store Hit Rate: %0.2f%%",
                100.0 * real'(port.uniqueStoreHitCount) /
                real'(port.uniqueStoreHitCount + port.uniqueStoreMissCount));
        end
        $display("==========================================");
        $display("");
    end
`endif


endmodule : FaDCache


module FaDCacheMissHandler(
    FaDCacheIF.FaDCacheMissHandler port,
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
            mshr <= nextMSHR;
`ifdef FADCACHE_DEBUG_SEARCH
            for (int i = 0; i < MSHR_NUM; i++) begin
                // Detect allocation: was invalid, becoming valid
                if (!mshr[i].valid && nextMSHR[i].valid)
                    $display("[FaDC @%0t] MSHR[%0d] FF_ALLOC addr=%08h tag=%08h evictRow=%0d evictWay=%0d store=%0d",
                        $time, i, nextMSHR[i].newAddr, FaToTagPartFromFullAddr(nextMSHR[i].newAddr),
                        nextMSHR[i].evictRow, nextMSHR[i].evictWay, nextMSHR[i].isAllocatedByStore);
                // Detect write: MISS_WRITE_CACHE_REQUEST → MISS_HANDLING_COMPLETE
                if (mshr[i].phase == MSHR_PHASE_MISS_WRITE_CACHE_REQUEST &&
                    nextMSHR[i].phase == MSHR_PHASE_MISS_HANDLING_COMPLETE)
                    $display("[FaDC @%0t] MSHR[%0d] FF_WRITE tag=%08h row=%0d way=%0d store=%0d",
                        $time, i, FaToTagPartFromFullAddr(mshr[i].newAddr),
                        mshr[i].evictRow, mshr[i].evictWay, mshr[i].isAllocatedByStore);
                // Detect invalidation
                if (mshr[i].valid && !nextMSHR[i].valid)
                    $display("[FaDC @%0t] MSHR[%0d] FF_INVALID tag=%08h store=%0d",
                        $time, i, FaToTagPartFromFullAddr(mshr[i].newAddr), mshr[i].isAllocatedByStore);
            end
`endif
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


`ifdef RSD_USE_FA_DCACHE
            // FA mode: victim operations use evictRow; cache write uses evictRow too
            port.mshrCacheMuxIn[i].indexIn = mshr[i].evictRow;
`else
            // Both MSHR_PHASE_VICTIM_READ_FROM_CACHE & MSHR_PHASE_MISS_WRITE_CACHE_REQUEST phases
            // use newAddr for a cache index.
            // The other phases do not use an index.
            port.mshrCacheMuxIn[i].indexIn = FaToIndexPartFromFullAddr(mshr[i].newAddr);
`endif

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

`ifdef RSD_USE_FA_DCACHE
                        // FA mode: pre-compute eviction target from global LRU
                        nextMSHR[i].evictWay = FaEntryToWay(port.globalLRU_EvictEntry);
                        nextMSHR[i].evictRow = FaEntryToRow(port.globalLRU_EvictEntry);
`else
                        nextMSHR[i].evictWay = '0;
                        nextMSHR[i].evictRow = '0;
`endif

                        // Don't care
                        nextMSHR[i].flushIndex = '0;
                        nextMSHR[i].flushWay = '0;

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
                        nextMSHR[i].flushWay = '0;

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
`ifdef RSD_USE_FA_DCACHE
                    // FA mode: evict specific way during flush
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].flushWay;
`endif

                    nextMSHR[i].phase =
                        port.mshrCacheGrt[i] ?
                        MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG : MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                end

                // FLUSH 2.
                // Receive a tag of the victime line.
                MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG: begin
`ifdef RSD_USE_FA_DCACHE
                    // FA mode: check specific flushWay
                    if (port.mshrCacheMuxTagOut[i].tagValidOut[mshr[i].flushWay]) begin
                        nextMSHR[i].victimAddr =
                            FaBuildFullAddr(
                                mshr[i].flushIndex,
                                port.mshrCacheMuxTagOut[i].tagDataOut[mshr[i].flushWay]
                            );
                        nextMSHR[i].victimValid = TRUE;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA;
                    end
                    else begin
                        nextMSHR[i].victimValid = FALSE;
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
                    end
`else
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
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
                    end
`endif
                end

                // FLUSH 3.
                // Receive data and a dirty bit of the victime line.
                MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA: begin
                    // Receive cache data.
                    nextMSHR[i].victimReceived = TRUE;
                    nextMSHR[i].line = port.mshrCacheMuxDataOut[i].dataDataOut;
                    nextMSHR[i].victimDirty = port.mshrCacheMuxDataOut[i].dataDirtyOut;
                    nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
                end

                // FLUSH 3b.
                // Reset the tag/data entry in a dedicated write access, after
                // the victim tag/data were captured in the MSHR.
                MSHR_PHASE_FLUSH_VICTIM_INVALIDATE: begin
                    port.mshrCacheReq[i] = TRUE;
                    port.mshrCacheMuxIn[i].indexIn = mshr[i].flushIndex;
                    port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                    port.mshrCacheMuxIn[i].tagWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE = TRUE;
                    port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
                    port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
                    port.mshrCacheMuxIn[i].isFlushReq = TRUE;
`ifdef RSD_USE_FA_DCACHE
                    // FA mode: evict specific way during flush
                    port.mshrCacheMuxIn[i].evictWay = mshr[i].flushWay;
`endif

                    if (port.mshrCacheGrt[i]) begin
                        nextMSHR[i].phase = mshr[i].victimDirty ?
                            MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM :
                            MSHR_PHASE_FLUSH_CHECK;
                    end
                    else begin
                        nextMSHR[i].phase = MSHR_PHASE_FLUSH_VICTIM_INVALIDATE;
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
                // Check if all cache lines have been written back.
                MSHR_PHASE_FLUSH_CHECK: begin
`ifdef RSD_USE_FA_DCACHE
                    // FA mode: iterate all ways at each index
                    if (mshr[i].flushWay == DCACHE_WAY_NUM - 1) begin
                        // All ways done at this index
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
`else
                    if (&(mshr[i].flushIndex)) begin
                        nextMSHR[i].flushIndex = '0;
                        mshrFlushComplete[i] = TRUE;
                    end
                    else begin
                        nextMSHR[i].flushIndex = mshr[i].flushIndex + 1;
                    end
`endif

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

`ifdef RSD_USE_FA_DCACHE
                    // FA mode: evictWay was pre-computed at allocation from global LRU;
                    // replDataOut still gives the per-row LRU, but we ignore it
                    // and keep the pre-computed evictWay/evictRow.
                    if (mshr[i].tagValidOut[mshr[i].evictWay]) begin
                        nextMSHR[i].victimAddr =
                            FaBuildFullAddr(
                                mshr[i].evictRow,
                                mshr[i].tagDataOut[mshr[i].evictWay]
                            );
                        nextMSHR[i].victimValid = TRUE;
                    end
                    else begin
                        nextMSHR[i].victimValid = FALSE;
                    end
`else
                    // 置き換え情報
                    nextMSHR[i].evictWay = port.mshrCacheMuxDataOut[i].replDataOut;
                    if (mshr[i].tagValidOut[nextMSHR[i].evictWay]) begin
                        // 追い出し対象の読み出し済みタグと新しいアドレスの
                        // インデックスからフルアドレスを作る
                        nextMSHR[i].victimAddr =
                            FaBuildFullAddr(
                                FaToIndexPartFromFullAddr(mshr[i].newAddr),
                                mshr[i].tagDataOut[
                                    nextMSHR[i].evictWay
                                ]
                            );
                        nextMSHR[i].victimValid = TRUE;
                    end
                    else begin
                        nextMSHR[i].victimValid = FALSE;
                    end
`endif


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

`ifdef RSD_FUNCTIONAL_SIMULATION
    localparam MSHR_DEADLOCK_DETECT_CYCLES = 500;
    integer cycles[MSHR_NUM];
    always_ff @(posedge port.clk) begin
        for (int i = 0; i < MSHR_NUM; i++) begin
            if (port.rst || !mshr[i].valid ) begin
                cycles[i] <= 0;
            end
            else begin
                cycles[i] <= cycles[i] + 1;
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


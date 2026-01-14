// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Fully Associative Data Cache
//
// Features:
// - Sequential row search (Variable Latency)
// - Parallel way search within a row
// - Fully Associative mapping
// - Global Replacement (Round-Robin)
// - Internal Miss Handling (Hidden from Core as long latency Hit)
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
// Modified Array for Fully Associative tags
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
    // Helper Functions (from DCache.sv)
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
    // Parameters & Types
    // ---------------------------------------------------------
    localparam TOTAL_LINES = DCACHE_INDEX_NUM * DCACHE_WAY_NUM;
    localparam TOTAL_LINES_BITS = $clog2(TOTAL_LINES);
    // Safe way bit width calculation (handles DCACHE_WAY_NUM = 1 case)
    localparam FA_WAY_BIT_NUM = (DCACHE_WAY_NUM != 1) ? $clog2(DCACHE_WAY_NUM) : 1;
    // Safe row bit width calculation
    localparam FA_ROW_BIT_NUM = (DCACHE_INDEX_NUM != 1) ? $clog2(DCACHE_INDEX_NUM) : 1;
    
    // ---------------------------------------------------------
    // State Machines
    // ---------------------------------------------------------
    
    typedef enum logic [4:0] {
        ST_IDLE,
        ST_SEARCH_INIT,
        ST_SEARCH_ROW,
        ST_HIT_PROCESSING,     // Transient state to assert Hit logic
        ST_MISS_FETCH,         // Waiting for Memory Read
        ST_EVICT_READ,         // Read victim row to check dirty bit
        ST_EVICT_CHECK,        // Check if victim is dirty, latch data
        ST_EVICT_WRITEBACK,    // Write dirty victim to memory
        ST_EVICT_WAIT,         // Wait for writeback completion
        ST_FILL_CACHE,         // Writing new data to cache
        ST_UNCACHABLE_MERGE,   // Merge store data with fetched line (uncachable store)
        ST_UNCACHABLE_WRITE,   // Write merged line back to memory (uncachable store)
        ST_UNCACHABLE_WAIT,    // Wait for uncachable write completion
        ST_RETRY_WAIT,         // Wait for core to retry request
        ST_FLUSH_INIT,         // Initialize flush scan
        ST_FLUSH_SCAN,         // Scan rows for dirty lines
        ST_FLUSH_CHECK,        // Check if current row has dirty line
        ST_FLUSH_WRITEBACK,    // Write back dirty line
        ST_FLUSH_WAIT,         // Wait for flush writeback completion
        ST_FLUSH_COMPLETE      // Flush complete, signal done
    } CacheState;
    
    CacheState state, nextState;
    
    // Registers for Search
    FaDCacheRowPath currentRow, nextRow;
    
    // Registers for Request Buffering
    // Note: We latch the request to handle the sequential search.
    // The Core might toggle request signals, but for StoreCommitter it holds them.
    // For Load, it refetches.
    // We match the Latched Request against the Incoming Request to assert Hit.
    logic regReqValid;
    logic regReqIsWrite;
    PhyAddrPath regReqAddr;
    DCacheLinePath regReqStoreData;
    DCacheByteEnablePath regReqStoreByteWE;
    
    // Registers for Found Info
    logic foundHit;
    FaDCacheRowPath foundHitRow;
    FaDCacheWayPath foundHitWay;
    
    logic foundInvalid;
    FaDCacheRowPath firstInvalidRow;
    FaDCacheWayPath firstInvalidWay;
    
    // Victim Replacement Pointer (Round Robin)
    // Points to 0..(TOTAL_LINES-1)
    // Victim Row = ptr / WAYS
    // Victim Way = ptr % WAYS
    logic [TOTAL_LINES_BITS-1:0] victimPtr;
    
    // Miss Handling Buffers
    DCacheLinePath fetchedData;
    logic fetchedDataValid;

    // ---------------------------------------------------------
    // Internal MSHR State (Single Entry - FA cache handles one miss at a time)
    // ---------------------------------------------------------
    typedef struct packed {
        logic valid;
        MSHR_Phase phase;
        PhyAddrPath addr;
        DCacheLinePath line;
        logic isUncachable;
        logic isStore;
        MemAccessSerial memSerial;
        MemWriteSerial memWSerial;
        ActiveListIndexPath activeListPtr;
        // Victim tracking
        logic victimValid;
        logic victimDirty;
        PhyAddrPath victimAddr;
        // For proper MSHR cleanup (wait for load to consume data)
        logic canBeInvalid;
        // Track if the allocator load was flushed (e.g., branch misprediction)
        logic isAllocatorLoadFlushed;
    } FaMSHR;

    FaMSHR mshr, nextMSHR;

    // Memory write serial for tracking writebacks
    MemWriteSerial regMemWSerial;

    // Victim tracking for dirty writeback
    logic regVictimValid;
    logic regVictimDirty;
    FaDCacheRowPath regVictimRow;
    FaDCacheWayPath regVictimWay;
    PhyAddrPath regVictimAddr;
    DCacheLinePath regVictimData;

    // Uncachable request tracking
    logic regReqUncachable;
    ActiveListIndexPath regReqActiveListPtr;

    // Flush tracking
    FaDCacheRowPath flushRow;
    FaDCacheWayPath flushWay;
    logic flushInProgress;

    // Registered MSHR hit signals for pipeline timing
    // mshrReadHit is computed combinationally based on dcReadAddr (from MemoryExecutionStage).
    // MemoryTagAccessStage reads it ONE CYCLE later, when dcReadAddr has changed.
    // We register the combinational result so TagAccessStage can read the correct value.
    logic regMshrReadHit [LOAD_ISSUE_WIDTH];
    DCacheLinePath regMshrReadData [LOAD_ISSUE_WIDTH];
    logic regMshrAddrHit [LOAD_ISSUE_WIDTH];

    // Registered loadHasAllocatedMSHR signals for pipeline timing
    // Same timing issue: computed based on dcReadActiveListPtr from MemoryExecutionStage,
    // but read by MemoryTagAccessStage one cycle later.
    logic regLoadHasAllocatedMSHR [DCACHE_LSU_READ_PORT_NUM];

    // Track whether this load actually caused a NEW MSHR allocation
    // This is used for performance counting to avoid over-counting replayed loads
    logic regLoadIsNewMSHRAlloc [DCACHE_LSU_READ_PORT_NUM];

    // Flush detection for MSHR - detect when allocator load is flushed
    logic flushMSHR_Entry;

    // Array Signals
    logic arrayWE [DCACHE_WAY_NUM];
    FaDCacheRowPath arrayIndex;
    FaDCacheTagValidPath arrayTagIn [DCACHE_WAY_NUM];
    DCacheLinePath arrayDataIn [DCACHE_WAY_NUM];
    logic [DCACHE_LINE_BYTE_NUM-1:0] arrayByteWE [DCACHE_WAY_NUM];
    logic arrayDirtyIn [DCACHE_WAY_NUM];
    
    FaDCacheTagValidPath arrayTagOut [DCACHE_WAY_NUM];
    DCacheLinePath arrayDataOut [DCACHE_WAY_NUM];
    logic arrayDirtyOut [DCACHE_WAY_NUM];
    
    // ---------------------------------------------------------
    // Array Instantiation
    // ---------------------------------------------------------
    FaDCacheArray array(
        .clk(clk), .rst(rst),
        .we(arrayWE),
        .index(arrayIndex),
        .wdata(arrayTagIn),
        .wlinedata(arrayDataIn),
        .wbyte_en(arrayByteWE),
        .wdirty(arrayDirtyIn),
        .rdata(arrayTagOut),
        .rlinedata(arrayDataOut),
        .rdirty(arrayDirtyOut)
    );
    
    // ---------------------------------------------------------
    // Main Sequential Logic
    // ---------------------------------------------------------
    
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= ST_IDLE;
            currentRow <= 0;
            
            regReqValid <= FALSE;
            regReqIsWrite <= FALSE;
            regReqAddr <= '0;
            regReqStoreData <= '0;
            regReqStoreByteWE <= '0;
            
            foundHit <= FALSE;
            foundHitRow <= 0;
            foundHitWay <= 0;
            foundInvalid <= FALSE;
            firstInvalidRow <= 0;
            firstInvalidWay <= 0;
            
            victimPtr <= 0;
            fetchedData <= '0;
            fetchedDataValid <= FALSE;

            // MSHR reset
            mshr <= '0;
            mshr.phase <= MSHR_PHASE_INVALID;
            mshr.isAllocatorLoadFlushed <= FALSE;
            regMemWSerial <= '0;
            regReqUncachable <= FALSE;
            regReqActiveListPtr <= '0;

            // Victim tracking reset
            regVictimValid <= FALSE;
            regVictimDirty <= FALSE;
            regVictimRow <= '0;
            regVictimWay <= '0;
            regVictimAddr <= '0;
            regVictimData <= '0;

            // Flush tracking reset
            flushRow <= '0;
            flushWay <= '0;
            flushInProgress <= FALSE;

            // Registered MSHR hit signals reset
            for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
                regMshrReadHit[i] <= FALSE;
                regMshrReadData[i] <= '0;
                regMshrAddrHit[i] <= FALSE;
            end
            for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                regLoadHasAllocatedMSHR[i] <= FALSE;
                regLoadIsNewMSHRAlloc[i] <= FALSE;
            end
        end
        else begin
            // Flush detection: Check if the load that allocated MSHR was flushed
            // This prevents deadlock when a load allocates MSHR then gets flushed
            // Only check flush when MSHR is valid to avoid checking garbage activeListPtr
            if (mshr.valid && !mshr.isStore) begin
                flushMSHR_Entry <= SelectiveFlushDetector(
                    recovery.toRecoveryPhase,
                    recovery.flushRangeHeadPtr,
                    recovery.flushRangeTailPtr,
                    recovery.flushAllInsns,
                    mshr.activeListPtr
                );
            end else begin
                flushMSHR_Entry <= FALSE;
            end

            // NOTE: Flush handling (setting isAllocatorLoadFlushed and canBeInvalid)
            // is done in the combinational block via nextMSHR, NOT here.
            // Direct assignment to mshr fields here would be overwritten by mshr <= nextMSHR.

            // Register MSHR hit signals for next cycle (pipeline timing)
            // These are computed combinationally based on dcReadAddr (MemoryExecutionStage)
            // and need to persist for MemoryTagAccessStage in the next cycle.
            // FIX: Also account for MSHR being allocated in the same cycle (nextMSHR)
            begin
                // Use effective values that account for same-cycle allocation
                logic effectiveMshrValid;
                PhyAddrPath effectiveMshrAddr;
                DCacheLinePath effectiveMshrLine;
                MSHR_Phase effectiveMshrPhase;
                logic mshrBeingInvalidated;
                logic mshrAlreadyAllocForLoad_seq;

                // Determine if MSHR is effectively valid for new load allocation
                // MSHR is "being invalidated" when canBeInvalid=TRUE and phase=COMPLETE
                // In this case, it should be treated as NOT valid for new loads
                mshrBeingInvalidated = mshr.valid && mshr.canBeInvalid &&
                    (mshr.phase == MSHR_PHASE_MISS_HANDLING_COMPLETE);

                // Check if this is a replaying load for an already-allocated MSHR
                // (same address, MSHR still valid for this address)
                mshrAlreadyAllocForLoad_seq = mshr.valid && !mshr.isStore &&
                    lsu.dcReadReq[0] &&
                    (ToLinePartFromFullAddr(lsu.dcReadAddr[0]) == ToLinePartFromFullAddr(mshr.addr));

                // If allocating in this cycle, use nextMSHR values
                // FIX: Also allocate if MSHR is being invalidated (treat as !valid)
                // BUT: Do NOT treat replaying loads for same address as new allocation!
                // Replaying loads should get data via mshrReadHit from the still-valid MSHR.
                if (state == ST_IDLE && (!mshr.valid || mshrBeingInvalidated) &&
                    lsu.dcReadReq[0] && !mshrAlreadyAllocForLoad_seq) begin
                    effectiveMshrValid = TRUE;
                    effectiveMshrAddr = lsu.dcReadAddr[0];
                    effectiveMshrLine = '0;  // No data yet
                    effectiveMshrPhase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                end else begin
                    effectiveMshrValid = mshr.valid;
                    effectiveMshrAddr = mshr.addr;
                    effectiveMshrLine = mshr.line;
                    effectiveMshrPhase = mshr.phase;
                end

                for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
                    logic willHit;
                    willHit = effectiveMshrValid &&
                        (effectiveMshrPhase == MSHR_PHASE_MISS_WRITE_CACHE_REQUEST ||
                         effectiveMshrPhase == MSHR_PHASE_MISS_HANDLING_COMPLETE) &&
                        lsu.dcReadReq[i] &&
                        (ToLinePartFromFullAddr(lsu.dcReadAddr[i]) == ToLinePartFromFullAddr(effectiveMshrAddr));
                    regMshrReadHit[i] <= willHit;
                    regMshrReadData[i] <= effectiveMshrLine;
                    regMshrAddrHit[i] <= effectiveMshrValid &&
                        lsu.dcReadReq[i] &&
                        (ToLinePartFromFullAddr(lsu.dcReadAddr[i]) == ToLinePartFromFullAddr(effectiveMshrAddr));

                end

                // Register loadHasAllocatedMSHR for pipeline timing
                // This is read by MemoryTagAccessStage one cycle after dcReadReq is sent.
                // We compute it based on the CURRENT cycle's dcReadActiveListPtr (from MemoryExecutionStage).
                //
                // loadHasAllocatedMSHR is used for TWO purposes:
                // 1. Performance counting (counts new cache misses)
                // 2. MSHR cleanup (via makeMSHRCanBeInvalidDirect)
                //
                // The first condition handles re-issued loads after flush - they need
                // loadHasAllocatedMSHR=TRUE for MSHR cleanup even though they didn't
                // originally allocate the MSHR.
                for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
                    regLoadHasAllocatedMSHR[i] <=
                        // MSHR has data ready for THIS load's address (handles flushed & re-issued loads)
                        // Any load to the same address can "take ownership" of the completed MSHR
                        // This allows re-issued loads (after flush) to signal makeMSHRCanBeInvalidDirect
                        (effectiveMshrValid && !mshr.isStore && (i == 0) &&
                         (effectiveMshrPhase == MSHR_PHASE_MISS_WRITE_CACHE_REQUEST ||
                          effectiveMshrPhase == MSHR_PHASE_MISS_HANDLING_COMPLETE) &&
                         lsu.dcReadReq[i] &&
                         (ToLinePartFromFullAddr(lsu.dcReadAddr[i]) == ToLinePartFromFullAddr(effectiveMshrAddr))) ||
                        // MSHR is allocated for THIS specific load (compare activeListPtr)
                        (effectiveMshrValid && !mshr.isStore && (i == 0) &&
                         (mshr.activeListPtr == lsu.dcReadActiveListPtr[i])) ||
                        // OR we're allocating MSHR right now for a new load miss
                        // Conditions must match state machine:
                        // - MSHR is free (or being invalidated)
                        // - Not a replaying load for an existing MSHR allocation
                        (state == ST_IDLE && (!mshr.valid || mshrBeingInvalidated) &&
                         lsu.dcReadReq[0] && !mshrAlreadyAllocForLoad_seq && (i == 0));

                    // Track ONLY actual new MSHR allocations for performance counting
                    // This is the third condition above - when we actually allocate a new MSHR
                    regLoadIsNewMSHRAlloc[i] <=
                        (state == ST_IDLE && (!mshr.valid || mshrBeingInvalidated) &&
                         lsu.dcReadReq[0] && !mshrAlreadyAllocForLoad_seq && (i == 0));
                end
            end
            state <= nextState;
            currentRow <= nextRow;
            
            // Request Latching (Only in IDLE when accepting new req)
            if (state == ST_IDLE) begin
                if (lsu.dcWriteReq) begin
                    regReqValid <= TRUE;
                    regReqIsWrite <= TRUE;
                    regReqAddr <= lsu.dcWriteAddr;
                    regReqStoreData <= lsu.dcWriteData;
                    regReqStoreByteWE <= lsu.dcWriteByteWE;
                    regReqUncachable <= lsu.dcWriteUncachable;
                end
                else if (lsu.dcReadReq[0]) begin
                    regReqValid <= TRUE;
                    regReqIsWrite <= FALSE;
                    regReqAddr <= lsu.dcReadAddr[0];
                    regReqUncachable <= lsu.dcReadUncachable[0];
                    regReqActiveListPtr <= lsu.dcReadActiveListPtr[0];
                end
            end

            // MSHR state update
            mshr <= nextMSHR;
            
            // Clear Request when finished
            if (state == ST_RETRY_WAIT && nextState == ST_IDLE) begin
                regReqValid <= FALSE;
            end
            
            // Search Logic Latching
            if (state == ST_SEARCH_ROW) begin
                // Check Array Outputs (which correspond to currentRow from previous cycle/same cycle depending on RAM)
                // Assuming BlockRAM has 1 cycle read latency?
                // `BlockTrueDualPortRAM` usually has read latency. 
                // The `FaDCacheArray` wraps `BlockTrueDualPortRAM`.
                // In `TestDCache`, we wait 1 cycle.
                // If I set address in Cycle N, Data comes in Cycle N+1.
                // So, if I am in ST_SEARCH_ROW, I set address `currentRow`.
                // In ST_SEARCH_ROW (Next Cycle), I read `currentRow - 1`.
                // To handle this cleanly:
                // ST_SEARCH_INIT: Set Address = 0. Next State = ST_SEARCH_ROW.
                // ST_SEARCH_ROW: 
                //    Read Data for (currentRow).
                //    Set Address = (currentRow + 1).
                //    If Hit in Data, Go to Hit Processing.
                //    Check Invalid.
                
                // Note: logic is complex if pipelined.
                // Let's assume:
                // Cycle 0: ST_SEARCH_INIT. arrayIndex = 0.
                // Cycle 1: ST_SEARCH_ROW. currentRow = 0. Data for Row 0 is valid. arrayIndex = 1.
                // Cycle 2: ST_SEARCH_ROW. currentRow = 1. Data for Row 1 is valid. arrayIndex = 2.
                // ...
                
                // Hit Logic
                for (int w=0; w < DCACHE_WAY_NUM; w++) begin
                    if (arrayTagOut[w].valid && (arrayTagOut[w].tag == ToFaTag(regReqAddr))) begin
                        foundHit <= TRUE;
                        foundHitRow <= currentRow;
                        foundHitWay <= w;
                    end
                    
                    if (!arrayTagOut[w].valid && !foundInvalid) begin
                        foundInvalid <= TRUE;
                        firstInvalidRow <= currentRow;
                        firstInvalidWay <= w;
                    end
                end
            end
            else if (state == ST_IDLE) begin
                foundHit <= FALSE;
                foundInvalid <= FALSE;
            end
            
            // Miss Data
            if (cacheSystem.dcMemAccessResult.valid) begin
                fetchedData <= cacheSystem.dcMemAccessResult.data;
                fetchedDataValid <= TRUE;
            end
            if (state == ST_FILL_CACHE) begin
                fetchedDataValid <= FALSE;
            end

            // Victim tracking - latch victim row/way during ST_EVICT_READ
            // Use safe bit widths that handle single-way/single-row cases
            if (state == ST_EVICT_READ) begin
                regVictimRow <= victimPtr[TOTAL_LINES_BITS-1 -: FA_ROW_BIT_NUM];
                regVictimWay <= victimPtr[FA_WAY_BIT_NUM-1 : 0];
            end

            // Victim tracking - latch victim info during ST_EVICT_CHECK
            // (data is available one cycle after setting arrayIndex in ST_EVICT_READ)
            if (state == ST_EVICT_CHECK) begin
                regVictimDirty <= arrayDirtyOut[regVictimWay];
                regVictimData <= arrayDataOut[regVictimWay];
                // Reconstruct victim address from tag
                // For FA cache, tag = addr[PHY_ADDR_WIDTH-1 : LINE_OFFSET], no index bits
                regVictimAddr <= {arrayTagOut[regVictimWay].tag, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
            end

            // Store memory write serial when writeback is acknowledged
            if ((state == ST_EVICT_WRITEBACK || state == ST_UNCACHABLE_WRITE ||
                 state == ST_FLUSH_WRITEBACK) && cacheSystem.dcMemAccessReqAck.ack) begin
                regMemWSerial <= cacheSystem.dcMemAccessReqAck.wserial;
            end

            // Victim Ptr Update
            if (state == ST_FILL_CACHE && !foundHit && !foundInvalid) begin
                victimPtr <= victimPtr + 1;
            end

            // Flush state tracking
            if (state == ST_FLUSH_INIT) begin
                flushRow <= '0;
                flushWay <= '0;
                flushInProgress <= TRUE;
            end

            // Flush check - latch dirty line info
            if (state == ST_FLUSH_CHECK) begin
                regVictimData <= arrayDataOut[flushWay];
                // For FA cache, tag = addr[PHY_ADDR_WIDTH-1 : LINE_OFFSET], no index bits
                regVictimAddr <= {arrayTagOut[flushWay].tag, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
            end

            // Advance flush way after writeback or if clean
            if (state == ST_FLUSH_CHECK || state == ST_FLUSH_WAIT) begin
                if (nextState == ST_FLUSH_SCAN) begin
                    // Move to next way
                    if (flushWay == DCACHE_WAY_NUM - 1) begin
                        flushWay <= '0;
                        flushRow <= flushRow + 1;
                    end else begin
                        flushWay <= flushWay + 1;
                    end
                end
            end

            // Clear flush flag when done
            if (state == ST_FLUSH_COMPLETE) begin
                flushInProgress <= FALSE;
            end
        end
    end
    
    // ---------------------------------------------------------
    // Combinational Logic (FSM & Outputs)
    // ---------------------------------------------------------
    
    // Combinational temporary variables (declared outside always_comb for Verilator)
    logic combHit;
    FaDCacheWayPath combHitWay;
    logic vDirty;
    FaDCacheRowPath vRow;
    FaDCacheWayPath vWay;
    FaDCacheRowPath tRow;
    FaDCacheWayPath tWay;
    logic mshrConflictLoad;
    logic mshrConflictWrite;
    logic mshrSameAddrButNotReady;  // TRUE if MSHR has same address but data not ready yet
    logic currentLoadMshrReadHit;
    logic mshrAlreadyAllocatedForThisLoad;  // TRUE if MSHR is processing a load for this address
    logic mshrBeingInvalidated_comb;  // TRUE if MSHR is about to be cleared
    logic mshrEffectiveValid;  // MSHR validity for conflict detection (accounts for invalidation)

    always_comb begin
        nextState = state;
        nextRow = currentRow;

        // Reset temporary variables
        combHit = FALSE;
        combHitWay = '0;
        vDirty = FALSE;
        vRow = '0;
        vWay = '0;
        tRow = '0;
        tWay = '0;

        // Defaults
        lsu.dcWriteReqAck = FALSE;
        for(int i=0; i<LOAD_ISSUE_WIDTH; i++) begin
            lsu.dcReadHit[i] = FALSE;
            lsu.dcReadBusy[i] = FALSE; // Only Busy if processing *that* port
            lsu.dcReadData[i] = '0;
        end
        lsu.dcWriteHit = FALSE;
        lsu.dcWriteBusy = FALSE;
        
        cacheSystem.dcMemAccessReq.valid = FALSE;
        cacheSystem.dcMemAccessReq.addr = '0;
        cacheSystem.dcMemAccessReq.we = FALSE;
        cacheSystem.dcMemAccessReq.data = '0;

        // Flush signals (basic support - always ready when idle)
        cacheSystem.dcFlushReqAck = (state == ST_IDLE);
        cacheSystem.dcFlushComplete = FALSE;

        // MSHR default for next cycle
        nextMSHR = mshr;

        // ---------------------------------------------------------
        // MSHR Invalidation Logic
        // ---------------------------------------------------------
        // IMPORTANT: Do NOT clear MSHR immediately when dcReadReq arrives!
        // MemoryTagAccessStage reads mshrReadHit ONE CYCLE after dcReadReq.
        // If we clear MSHR when we see dcReadReq, the MSHR will be invalid
        // by the time TagAccessStage reads mshrReadHit.
        //
        // Instead, wait for makeMSHRCanBeInvalidDirect which is asserted
        // by MemoryRegisterWriteStage AFTER the load successfully completes.
        if (lsu.makeMSHRCanBeInvalidDirect[0]) begin
            nextMSHR.canBeInvalid = TRUE;
        end

        // Handle flushed MSHR: mark as flushed and allow invalidation
        // FIX: This must be in the combinational block to modify nextMSHR.
        // The sequential block's direct assignment to mshr would be overwritten by mshr <= nextMSHR.
        // flushMSHR_Entry is registered in the sequential block (detected one cycle earlier)
        if (flushMSHR_Entry && mshr.valid && !mshr.isStore) begin
            nextMSHR.isAllocatorLoadFlushed = TRUE;
            nextMSHR.canBeInvalid = TRUE;
        end

        // MSHR Cleanup: Clear MSHR when it reaches MISS_HANDLING_COMPLETE and is ready
        // This is the ONLY place where MSHR should be invalidated (unified cleanup path)
        // - For loads: canBeInvalid is set when load completes (via makeMSHRCanBeInvalidDirect)
        // - For stores: isStore flag allows immediate cleanup (stores don't need canBeInvalid)
        // - For flushed loads: canBeInvalid is set when allocator load is flushed
        if (mshr.valid && (mshr.canBeInvalid || mshr.isStore) &&
            mshr.phase == MSHR_PHASE_MISS_HANDLING_COMPLETE) begin
            // Reset ALL MSHR fields to avoid stale state
            nextMSHR = '0;
            nextMSHR.phase = MSHR_PHASE_INVALID;
        end

        // If allocator load was flushed, skip to completion phase to allow MSHR cleanup
        // This prevents deadlock when a load allocates MSHR then gets flushed
        if (mshr.valid && mshr.isAllocatorLoadFlushed && !mshr.isStore &&
            mshr.phase != MSHR_PHASE_MISS_HANDLING_COMPLETE &&
            mshr.phase != MSHR_PHASE_INVALID) begin
            // If we're waiting for memory and haven't received data yet, we can skip ahead
            // If we're in the middle of writeback, we should let it complete
            if (mshr.phase == MSHR_PHASE_MISS_READ_MEM_REQUEST ||
                mshr.phase == MSHR_PHASE_MISS_READ_MEM_RECEIVE ||
                mshr.phase == MSHR_PHASE_VICTIM_REQUEST ||
                mshr.phase == MSHR_PHASE_VICTIM_RECEIVE_TAG ||
                mshr.phase == MSHR_PHASE_VICTIM_RECEIVE_DATA) begin
                // Can skip to completion - no cache state has been modified yet
                nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
            end
            // For other phases (writeback in progress), let the state machine complete naturally
        end

        // ---------------------------------------------------------
        // MSHR Interface Signals (expose internal state to LSU)
        // ---------------------------------------------------------

        // MSHR valid/phase - expose single internal MSHR to interface
        lsu.mshrValid[0] = mshr.valid;
        lsu.mshrPhase[0] = mshr.phase;
        for (int i = 1; i < MSHR_NUM; i++) begin
            lsu.mshrValid[i] = FALSE;
            lsu.mshrPhase[i] = MSHR_PHASE_INVALID;
        end

        // MSHR hit detection (for loads hitting pending miss)
        // IMPORTANT: These signals are read by MemoryTagAccessStage, which runs
        // ONE CYCLE after MemoryExecutionStage sends dcReadReq/dcReadAddr.
        // We use REGISTERED values (computed in previous cycle) so that
        // TagAccessStage sees the correct hit status for its load.
        for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
            lsu.mshrAddrHit[i] = regMshrAddrHit[i];
            lsu.mshrAddrHitMSHRID[i] = '0;  // Single MSHR, always ID 0

            // MSHR read hit - data available from pending miss (REGISTERED)
            lsu.mshrReadHit[i] = regMshrReadHit[i];
            lsu.mshrReadData[i] = regMshrReadData[i];
        end

        // Track which requests allocated MSHR
        // IMPORTANT: This signal is read by MemoryTagAccessStage ONE CYCLE after
        // MemoryExecutionStage sends dcReadReq. Since dcReadActiveListPtr is only
        // valid during the cycle dcReadReq is asserted, we use REGISTERED values.
        // The registration happens in the sequential block based on the request's
        // dcReadActiveListPtr, and we output that registered value here.
        for (int i = 0; i < DCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.loadHasAllocatedMSHR[i] = regLoadHasAllocatedMSHR[i];
            lsu.loadIsNewMSHRAlloc[i] = regLoadIsNewMSHRAlloc[i];
            lsu.loadMSHRID[i] = '0;
        end
        // storeHasAllocatedMSHR is computed later after mshrConflictWrite is defined
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsu.storeMSHRID[i] = '0;
        end

        // Array Control Defaults
        for(int w=0; w<DCACHE_WAY_NUM; w++) begin
            arrayWE[w] = FALSE;
            arrayTagIn[w] = '0;
            arrayDataIn[w] = '0;
            arrayByteWE[w] = '0;
            arrayDirtyIn[w] = FALSE;
        end
        arrayIndex = currentRow; // Default index

        // ---------------------------------------------------------
        // MSHR Conflict Detection (centralized)
        // ---------------------------------------------------------
        // In FaDCache, since we only have one MSHR, any access to a different
        // address while MSHR is busy creates a conflict.
        //
        // DESIGN DECISION: dcReadBusy Blocking Strategy
        // ----------------------------------------------
        // Unlike DCache (set-associative), which blocks on INDEX conflicts and
        // allows bypass only when full address matches AND data is ready,
        // FaDCache must handle the fully-associative case differently.
        //
        // Problem: If we only block different-address loads, same-address loads
        // would pass through with dcReadBusy=FALSE but:
        //   - dcReadHit=FALSE (FaDCache uses sequential search, no single-cycle hit)
        //   - mshrReadHit=FALSE if phase < MISS_WRITE_CACHE_REQUEST
        // This leaves the load with no way to get data, causing incorrect behavior.
        //
        // Solution: Block same-address loads UNTIL data is ready in MSHR.
        // Once mshr.phase >= MISS_WRITE_CACHE_REQUEST, mshrReadHit will be TRUE
        // and the load can successfully get data via MSHR bypass path.
        //
        // This matches DCache semantics: loads are blocked until data is available,
        // either via cache hit or MSHR bypass.
        // ---------------------------------------------------------

        // MSHR "being invalidated" state: valid=TRUE, canBeInvalid=TRUE, phase=COMPLETE
        // When in this state, MSHR will be cleared on the next clock edge.
        // For conflict detection, we treat this as effectively !valid, allowing
        // new loads/stores to proceed without blocking.
        mshrBeingInvalidated_comb = mshr.valid && mshr.canBeInvalid &&
            (mshr.phase == MSHR_PHASE_MISS_HANDLING_COMPLETE);

        // Effective MSHR validity for conflict detection
        // When MSHR is being invalidated, treat as not valid for new operations
        mshrEffectiveValid = mshr.valid && !mshrBeingInvalidated_comb;

        // Different address conflict: must wait for MSHR to clear
        mshrConflictLoad = mshrEffectiveValid && lsu.dcReadReq[0] &&
            (ToLinePartFromFullAddr(lsu.dcReadAddr[0]) != ToLinePartFromFullAddr(mshr.addr));

        // Same address but data not ready: must wait for MSHR to reach data-ready phase
        // Once phase >= MISS_WRITE_CACHE_REQUEST, mshrReadHit will provide the data
        mshrSameAddrButNotReady = mshrEffectiveValid && lsu.dcReadReq[0] &&
            (ToLinePartFromFullAddr(lsu.dcReadAddr[0]) == ToLinePartFromFullAddr(mshr.addr)) &&
            (mshr.phase < MSHR_PHASE_MISS_WRITE_CACHE_REQUEST);

        // Writes always conflict if MSHR busy (single MSHR cannot handle concurrent ops)
        mshrConflictWrite = mshrEffectiveValid && lsu.dcWriteReq;

        // storeHasAllocatedMSHR must be TRUE as soon as we accept the store
        // (same cycle as dcWriteReqAck = TRUE). If we only check mshr.valid,
        // the StoreCommitter sees storeHasAllocatedMSHR = FALSE when advancing
        // to TagStage, and uses the dcWriteHit path instead of MSHR path.
        // In FaDCache, ALL stores go through MSHR (no single-cycle hit).
        for (int i = 0; i < DCACHE_LSU_WRITE_PORT_NUM; i++) begin
            logic storeAllocatingThisCycle;
            storeAllocatingThisCycle = (state == ST_IDLE) && lsu.dcWriteReq && !mshrConflictWrite;
            lsu.storeHasAllocatedMSHR[i] = (mshr.valid && mshr.isStore) || storeAllocatingThisCycle;
        end

        // Set dcReadBusy/dcWriteBusy based on MSHR conflict
        // Block loads if: different address OR same address but data not ready
        lsu.dcReadBusy[0] = mshrConflictLoad || mshrSameAddrButNotReady;
        lsu.dcWriteBusy = mshrConflictWrite;

        // Check if mshrReadHit is TRUE for current load (used in ST_IDLE logic)
        currentLoadMshrReadHit = mshr.valid &&
            (mshr.phase == MSHR_PHASE_MISS_WRITE_CACHE_REQUEST ||
             mshr.phase == MSHR_PHASE_MISS_HANDLING_COMPLETE) &&
            lsu.dcReadReq[0] &&
            (ToLinePartFromFullAddr(lsu.dcReadAddr[0]) == ToLinePartFromFullAddr(mshr.addr));

        // Check if MSHR is already allocated for a load to this same address (any phase)
        // This prevents starting a new search when a replaying load arrives while we're
        // still processing the original miss (e.g., waiting for memory response)
        mshrAlreadyAllocatedForThisLoad = mshr.valid && !mshr.isStore &&
            lsu.dcReadReq[0] &&
            (ToLinePartFromFullAddr(lsu.dcReadAddr[0]) == ToLinePartFromFullAddr(mshr.addr));

        case (state)
            ST_IDLE: begin
                // Accept Requests only if no MSHR conflict
                // Priority: Flush > Write > Read 0
                //
                // IMPORTANT: If mshrReadHit is TRUE for the current load, it means
                // this is a replaying load that already has data in MSHR. DO NOT start
                // a new search - the load will succeed via mshrReadHit path.
                if (cacheSystem.dcFlushReq && !mshr.valid) begin
                    // Flush request - acknowledge and start flush
                    cacheSystem.dcFlushReqAck = TRUE;
                    nextState = ST_FLUSH_INIT;
                end
                else if (lsu.dcWriteReq && !mshrConflictWrite) begin
                    lsu.dcWriteReqAck = TRUE;
                    // Allocate MSHR for the store
                    nextMSHR.valid = TRUE;
                    nextMSHR.addr = lsu.dcWriteAddr;
                    nextMSHR.isStore = TRUE;
                    nextMSHR.isUncachable = lsu.dcWriteUncachable;
                    nextMSHR.canBeInvalid = FALSE;
                    nextMSHR.isAllocatorLoadFlushed = FALSE;
                    nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;

                    // Uncachable write: skip cache search, go directly to memory fetch
                    if (lsu.dcWriteUncachable) begin
                        nextState = ST_MISS_FETCH;
                    end else begin
                        nextState = ST_SEARCH_INIT;
                    end
                end
                else if (lsu.dcReadReq[0] && !mshrConflictLoad && !mshrAlreadyAllocatedForThisLoad) begin
                    // NEW load request (MSHR is not already processing this address)
                    // Allocate MSHR for the load
                    nextMSHR.valid = TRUE;
                    nextMSHR.addr = lsu.dcReadAddr[0];
                    nextMSHR.isStore = FALSE;
                    nextMSHR.isUncachable = lsu.dcReadUncachable[0];
                    nextMSHR.activeListPtr = lsu.dcReadActiveListPtr[0];

                    // FIX: Check if the allocating load is being flushed in the SAME cycle
                    // This prevents the race condition where:
                    // - Cycle N: Load allocates MSHR, mshr.valid still FALSE (old value)
                    // - Cycle N: Recovery starts, SelectiveFlushDetector skipped (mshr.valid=FALSE)
                    // - Cycle N+1: mshr.valid becomes TRUE, but recovery already ended
                    // - MSHR stuck forever with isAllocatorLoadFlushed=FALSE
                    nextMSHR.isAllocatorLoadFlushed = SelectiveFlushDetector(
                        recovery.toRecoveryPhase,
                        recovery.flushRangeHeadPtr,
                        recovery.flushRangeTailPtr,
                        recovery.flushAllInsns,
                        lsu.dcReadActiveListPtr[0]
                    );
                    // If load is being flushed at allocation, allow immediate cleanup
                    nextMSHR.canBeInvalid = nextMSHR.isAllocatorLoadFlushed;
                    nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;

                    // Uncachable read: skip cache search, go directly to memory fetch
                    if (lsu.dcReadUncachable[0]) begin
                        nextState = ST_MISS_FETCH;
                    end else begin
                        nextState = ST_SEARCH_INIT;
                    end
                end
                // If mshrAlreadyAllocatedForThisLoad is TRUE, this is a replaying load
                // for an address we're already processing. It will:
                // - Get data via mshrReadHit when phase reaches MISS_HANDLING_COMPLETE
                // - Or simply retry again if we're still processing (e.g., waiting for memory)
                // MSHR cleanup happens in the MSHR Invalidation Logic section.
            end

            ST_SEARCH_INIT: begin
                // If allocator load was flushed, skip to idle
                if (mshr.isAllocatorLoadFlushed && !regReqIsWrite) begin
                    nextState = ST_IDLE;
                end
                else begin
                    // Cycle to set up first read addr (arrayIndex = 0)
                    // Handled in arrayIndex logic below
                    nextRow = 0;
                    arrayIndex = 0;
                    nextState = ST_SEARCH_ROW;
                end
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict
            end
            
            ST_SEARCH_ROW: begin
                // If allocator load was flushed, skip to idle
                if (mshr.isAllocatorLoadFlushed && !regReqIsWrite) begin
                    nextState = ST_IDLE;
                end
                else begin
                    // Reading Row `currentRow`.
                    // Setting up Read for `currentRow + 1`.
                    arrayIndex = currentRow + 1;
                    // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                    // Check for Hit (logic uses current cycle array outputs)
                    // Note: `foundHit` register is updated at *end* of cycle.
                    // We check Combinational Hit here to transition immediately?
                    // Or wait one cycle?
                    // To minimize latency for Row 0, we should check combinational.

                    combHit = FALSE;
                    combHitWay = 0;
                    for (int w=0; w < DCACHE_WAY_NUM; w++) begin
                        if (arrayTagOut[w].valid && (arrayTagOut[w].tag == ToFaTag(regReqAddr))) begin
                            combHit = TRUE;
                            combHitWay = w;
                        end
                    end

                    if (combHit) begin
                        nextState = ST_HIT_PROCESSING;
                    end
                    else if (currentRow == DCACHE_INDEX_NUM - 1) begin
                        // End of Cache -> Miss
                        nextState = ST_MISS_FETCH;
                    end
                    else begin
                        nextRow = currentRow + 1;
                    end
                end
            end
            
            ST_HIT_PROCESSING: begin
                // We found a hit (in previous cycle ST_SEARCH_ROW).
                // `foundHit` register is now TRUE.
                // `foundHitRow/Way` are valid.

                // If allocator load was flushed, skip to idle
                if (mshr.isAllocatorLoadFlushed && !regReqIsWrite) begin
                    nextState = ST_IDLE;
                end
                // If Write: Perform Write
                else if (regReqIsWrite) begin
                    // Write to Array
                    arrayIndex = foundHitRow;
                    arrayWE[foundHitWay] = TRUE;
                    arrayTagIn[foundHitWay].valid = TRUE;
                    arrayTagIn[foundHitWay].tag = ToFaTag(regReqAddr);
                    arrayDataIn[foundHitWay] = regReqStoreData;
                    arrayByteWE[foundHitWay] = regReqStoreByteWE;
                    arrayDirtyIn[foundHitWay] = TRUE;

                    // Respond to LSU
                    lsu.dcWriteHit = TRUE;
                    lsu.dcWriteBusy = FALSE;

                    // Store hit complete - transition to MISS_HANDLING_COMPLETE
                    // StoreCommitter waits for mshrPhase > MISS_WRITE_CACHE_REQUEST (17)
                    // so we must reach phase 18 (MISS_HANDLING_COMPLETE) before cleanup.
                    // DO NOT set valid=FALSE here - let the unified cleanup logic handle it.
                    // The cleanup at lines 697-702 will clear ALL MSHR fields properly.
                    nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    // Keep valid=TRUE so cleanup logic fires on next cycle

                    nextState = ST_IDLE;
                end
                else begin
                    // Read: Read data is available?
                    // We need to re-read the data from the array?
                    // We read it during search, but didn't latch it.
                    // So we must read it again.
                    arrayIndex = foundHitRow;
                    // Wait one cycle for data
                    nextState = ST_RETRY_WAIT; 
                end
            end
            
            ST_MISS_FETCH: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // If allocator load was flushed, skip to idle (no need to complete the fetch)
                if (mshr.isAllocatorLoadFlushed && !regReqIsWrite) begin
                    nextState = ST_IDLE;
                end
                else begin
                // Update MSHR state
                nextMSHR.valid = TRUE;
                nextMSHR.addr = regReqAddr;
                nextMSHR.isStore = regReqIsWrite;
                nextMSHR.isUncachable = regReqUncachable;

                // Only send memory request if not yet acknowledged
                if (mshr.phase != MSHR_PHASE_MISS_READ_MEM_RECEIVE) begin
                    nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    cacheSystem.dcMemAccessReq.valid = TRUE;
                    cacheSystem.dcMemAccessReq.addr = {ToLineAddrFromFullAddr(regReqAddr)};
                    cacheSystem.dcMemAccessReq.we = FALSE;

                    if (cacheSystem.dcMemAccessReqAck.ack) begin
                        // Request Sent - update MSHR with serial
                        nextMSHR.memSerial = cacheSystem.dcMemAccessReqAck.serial;
                        nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                    end
                end

                // Wait for data
                if (fetchedDataValid) begin
                    // Data received
                    nextMSHR.line = fetchedData;

                    if (regReqUncachable) begin
                        // Uncachable access - bypass cache
                        if (regReqIsWrite) begin
                            // Uncachable store: merge data and write back to memory
                            nextState = ST_UNCACHABLE_MERGE;
                        end else begin
                            // Uncachable load: return data via MSHR, don't update cache
                            // Set phase to MISS_HANDLING_COMPLETE so mshrReadHit works immediately
                            nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                            nextState = ST_RETRY_WAIT;
                        end
                    end else begin
                        // Cachable access - determine victim and handle eviction
                        if (foundInvalid) begin
                            // Use invalid slot - no eviction needed
                            nextState = ST_FILL_CACHE;
                        end else begin
                            // Need to evict - go read victim to check dirty
                            nextState = ST_EVICT_READ;
                        end
                    end
                end
                end  // else (not flushed)
            end

            ST_EVICT_READ: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Update MSHR phase
                nextMSHR.phase = MSHR_PHASE_VICTIM_REQUEST;

                // Determine victim row/way from round-robin pointer
                // Use safe bit widths that handle single-way/single-row cases
                vRow = victimPtr[TOTAL_LINES_BITS-1 -: FA_ROW_BIT_NUM];
                vWay = victimPtr[FA_WAY_BIT_NUM-1 : 0];

                // Set array index to read victim data
                arrayIndex = vRow;

                // Latch victim row/way for next state
                // (done in sequential logic via regVictimRow/Way assignment)
                // We need to track which row/way we're reading
                nextState = ST_EVICT_CHECK;
            end

            ST_EVICT_CHECK: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Update MSHR phase
                nextMSHR.phase = MSHR_PHASE_VICTIM_RECEIVE_DATA;

                // Array data is now valid for the victim row
                // regVictimDirty/Data/Addr are latched in sequential logic
                // Use safe bit widths that handle single-way/single-row cases
                vRow = victimPtr[TOTAL_LINES_BITS-1 -: FA_ROW_BIT_NUM];
                vWay = victimPtr[FA_WAY_BIT_NUM-1 : 0];

                // Check if victim is dirty (combinationally for faster transition)
                if (arrayTagOut[vWay].valid && arrayDirtyOut[vWay]) begin
                    // Victim is dirty - need to write back
                    nextMSHR.victimValid = TRUE;
                    nextMSHR.victimDirty = TRUE;
                    // For FA cache, tag = addr[PHY_ADDR_WIDTH-1 : LINE_OFFSET], no index bits
                    // Row is internal storage only, not part of address
                    nextMSHR.victimAddr = {arrayTagOut[vWay].tag, {DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
                    nextState = ST_EVICT_WRITEBACK;
                end else begin
                    // Victim is clean or invalid - skip writeback
                    nextMSHR.victimValid = FALSE;
                    nextMSHR.victimDirty = FALSE;
                    nextState = ST_FILL_CACHE;
                end
            end

            ST_EVICT_WRITEBACK: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Update MSHR phase
                nextMSHR.phase = MSHR_PHASE_VICTIM_WRITE_TO_MEM;

                // Send dirty victim data to memory
                cacheSystem.dcMemAccessReq.valid = TRUE;
                cacheSystem.dcMemAccessReq.we = TRUE;
                cacheSystem.dcMemAccessReq.addr = regVictimAddr;
                cacheSystem.dcMemAccessReq.data = regVictimData;

                if (cacheSystem.dcMemAccessReqAck.ack) begin
                    // Write request accepted - wait for completion
                    nextMSHR.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
                    nextState = ST_EVICT_WAIT;
                end
            end

            ST_EVICT_WAIT: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Update MSHR phase
                nextMSHR.phase = MSHR_PHASE_VICTIM_WRITE_COMPLETE;

                // Wait for memory write completion
                if (cacheSystem.dcMemAccessResponse.valid &&
                    cacheSystem.dcMemAccessResponse.serial == regMemWSerial) begin
                    // Writeback complete - proceed to fill cache
                    nextState = ST_FILL_CACHE;
                end
            end
            
            ST_FILL_CACHE: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Update MSHR phase and store fetched line
                nextMSHR.phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                nextMSHR.line = fetchedData;

                // Determine Target
                if (foundInvalid) begin
                    tRow = firstInvalidRow;
                    tWay = firstInvalidWay;
                end else begin
                    // Use safe bit widths that handle single-way/single-row cases
                    tRow = victimPtr[TOTAL_LINES_BITS-1 -: FA_ROW_BIT_NUM];
                    tWay = victimPtr[FA_WAY_BIT_NUM-1 : 0];
                end

                // Fill cache with new data
                arrayIndex = tRow;
                arrayWE[tWay] = TRUE;
                arrayTagIn[tWay].valid = TRUE;
                arrayTagIn[tWay].tag = ToFaTag(regReqAddr);

                // Merge if Write Alloc
                if (regReqIsWrite) begin
                    // Byte-level merge of store data with fetched line
                    for (int i=0; i<DCACHE_LINE_BYTE_NUM; i++) begin
                        arrayDataIn[tWay][i*8+:8] = regReqStoreByteWE[i] ? regReqStoreData[i*8+:8] : fetchedData[i*8+:8];
                    end
                    arrayDirtyIn[tWay] = TRUE;
                    // Update MSHR line with merged data
                    for (int i=0; i<DCACHE_LINE_BYTE_NUM; i++) begin
                        nextMSHR.line[i*8+:8] = regReqStoreByteWE[i] ? regReqStoreData[i*8+:8] : fetchedData[i*8+:8];
                    end
                end else begin
                    arrayDataIn[tWay] = fetchedData;
                    arrayDirtyIn[tWay] = FALSE;
                end
                arrayByteWE[tWay] = '1;

                // Done.
                nextState = ST_RETRY_WAIT;
            end

            ST_UNCACHABLE_MERGE: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Merge store data with fetched line (in MSHR)
                // The merged data will be written back to memory
                for (int i=0; i<DCACHE_LINE_BYTE_NUM; i++) begin
                    nextMSHR.line[i*8+:8] = regReqStoreByteWE[i] ? regReqStoreData[i*8+:8] : fetchedData[i*8+:8];
                end

                nextState = ST_UNCACHABLE_WRITE;
            end

            ST_UNCACHABLE_WRITE: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Write merged line back to memory
                // Only send request if not yet acknowledged (phase != UNCACHABLE_WRITE_COMPLETE)
                if (mshr.phase != MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE) begin
                    cacheSystem.dcMemAccessReq.valid = TRUE;
                    cacheSystem.dcMemAccessReq.we = TRUE;
                    cacheSystem.dcMemAccessReq.addr = ToLineAddrFromFullAddr(regReqAddr);
                    cacheSystem.dcMemAccessReq.data = mshr.line;
                end

                if (cacheSystem.dcMemAccessReqAck.ack) begin
                    // Write request accepted - wait for completion
                    nextMSHR.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
                    nextMSHR.phase = MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE;
                    nextState = ST_UNCACHABLE_WAIT;
                end
            end

            ST_UNCACHABLE_WAIT: begin
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict

                // Wait for memory write completion
                if (cacheSystem.dcMemAccessResponse.valid &&
                    cacheSystem.dcMemAccessResponse.serial == mshr.memWSerial) begin
                    // Writeback complete - done
                    nextState = ST_RETRY_WAIT;
                end
            end

            ST_RETRY_WAIT: begin
                // We are ready. The line is in cache or MSHR.
                // Set phase to MISS_HANDLING_COMPLETE so mshrReadHit works
                nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                // dcReadBusy/dcWriteBusy are set centrally based on MSHR conflict
                // For loads to same address, mshrReadHit will be TRUE

                if (regReqIsWrite) begin
                    // Store complete after miss handling - signal completion
                    // Phase is already MISS_HANDLING_COMPLETE (set above)
                    // DO NOT set valid=FALSE here - let the unified cleanup logic handle it
                    lsu.dcWriteHit = TRUE;
                    // Keep valid=TRUE so cleanup logic fires on next cycle
                    nextState = ST_IDLE;
                end else begin
                    // Load: Keep MSHR valid for replaying loads to use via mshrReadHit
                    // DO NOT set dcReadHit here - the replaying load will get data
                    // via mshrReadHit path when it retries
                    nextMSHR.valid = TRUE;  // Keep MSHR valid

                    // Store the data in MSHR.line for mshrReadHit
                    if (foundHit) begin
                        // Hit: read data from array
                        nextMSHR.line = arrayDataOut[foundHitWay];
                        arrayIndex = foundHitRow;  // Keep address stable for read
                    end
                    // For misses, data is already in mshr.line from fetch

                    // Don't invalidate yet - wait for makeMSHRCanBeInvalidDirect
                    // Stay in IDLE and check for canBeInvalid there
                    nextState = ST_IDLE;
                end
            end

            // =========================================================
            // Flush States - Write back all dirty lines
            // =========================================================

            ST_FLUSH_INIT: begin
                // Initialize flush - set up to scan first row
                arrayIndex = '0;  // Start reading row 0
                nextState = ST_FLUSH_SCAN;
            end

            ST_FLUSH_SCAN: begin
                // Set up read for current flush row
                arrayIndex = flushRow;
                nextState = ST_FLUSH_CHECK;
            end

            ST_FLUSH_CHECK: begin
                // Check if current way has dirty line
                // Array data is now valid for flushRow
                arrayIndex = flushRow;  // Keep reading same row

                if (arrayTagOut[flushWay].valid && arrayDirtyOut[flushWay]) begin
                    // Dirty line found - write back
                    nextState = ST_FLUSH_WRITEBACK;
                end else begin
                    // Clean or invalid - move to next
                    if (flushRow == DCACHE_INDEX_NUM - 1 && flushWay == DCACHE_WAY_NUM - 1) begin
                        // All done
                        nextState = ST_FLUSH_COMPLETE;
                    end else begin
                        // Continue scanning
                        nextState = ST_FLUSH_SCAN;
                    end
                end
            end

            ST_FLUSH_WRITEBACK: begin
                // Write dirty line to memory
                cacheSystem.dcMemAccessReq.valid = TRUE;
                cacheSystem.dcMemAccessReq.we = TRUE;
                cacheSystem.dcMemAccessReq.addr = regVictimAddr;
                cacheSystem.dcMemAccessReq.data = regVictimData;

                if (cacheSystem.dcMemAccessReqAck.ack) begin
                    // Write request accepted - wait for completion
                    nextState = ST_FLUSH_WAIT;
                end
            end

            ST_FLUSH_WAIT: begin
                // Wait for memory write completion
                if (cacheSystem.dcMemAccessResponse.valid &&
                    cacheSystem.dcMemAccessResponse.serial == regMemWSerial) begin
                    // Writeback complete - continue scanning
                    if (flushRow == DCACHE_INDEX_NUM - 1 && flushWay == DCACHE_WAY_NUM - 1) begin
                        // All done
                        nextState = ST_FLUSH_COMPLETE;
                    end else begin
                        // Continue scanning
                        nextState = ST_FLUSH_SCAN;
                    end
                end
            end

            ST_FLUSH_COMPLETE: begin
                // Signal flush complete
                cacheSystem.dcFlushComplete = TRUE;
                nextState = ST_IDLE;
            end

            default: begin
                // Should never reach here - go back to IDLE
                nextState = ST_IDLE;
            end
        endcase
    end
    
    // Default outputs for unused ports
    // ...

`ifdef RSD_FUNCTIONAL_SIMULATION
    // Debug output to track state machine progress
    integer debug_cycles;
    CacheState prev_state;

    always_ff @(posedge clk) begin
        if (rst) begin
            debug_cycles <= 0;
            prev_state <= ST_IDLE;
        end
        else begin
            prev_state <= state;

            // Count cycles since last state change
            if (state != prev_state) begin
                debug_cycles <= 0;
            end
            else begin
                debug_cycles <= debug_cycles + 1;
            end

            // Print debug info if stuck in same state for too long
            if (debug_cycles == 400) begin
                $display("[FaDCache DEBUG] Stuck in state=%0d for %0d cycles", state, debug_cycles);
                $display("  mshr: valid=%0d phase=%0d canBeInvalid=%0d isStore=%0d isAllocatorLoadFlushed=%0d",
                    mshr.valid, mshr.phase, mshr.canBeInvalid, mshr.isStore, mshr.isAllocatorLoadFlushed);
                $display("  mshr.addr=%h mshr.activeListPtr=%0d regReqAddr=%h", mshr.addr, mshr.activeListPtr, regReqAddr);
                $display("  dcReadReq=%0d dcReadBusy=%0d dcWriteReq=%0d dcWriteBusy=%0d",
                    lsu.dcReadReq[0], lsu.dcReadBusy[0], lsu.dcWriteReq, lsu.dcWriteBusy);
                $display("  makeMSHRCanBeInvalidDirect=%0d flushMSHR_Entry=%0d",
                    lsu.makeMSHRCanBeInvalidDirect[0], flushMSHR_Entry);
                $display("  regMshrReadHit=%0d loadHasAllocatedMSHR=%0d",
                    regMshrReadHit[0], lsu.loadHasAllocatedMSHR[0]);
            end
        end
    end
`endif

endmodule

// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// FaDCache Miss Handler
//
// Manages single MSHR lifecycle for the fully-associative cache.
// Features:
// - Single MSHR (handles one miss at a time)
// - Uses standard MSHR_Phase progression from CacheSystemTypes.sv
// - Handles victim eviction with global round-robin pointer
// - Proper cleanup in MSHR_PHASE_MISS_HANDLING_COMPLETE
//

`include "BasicMacros.sv"

import BasicTypes::*;
import CacheSystemTypes::*;
import FaCacheTypes::*;
import MemoryMapTypes::*;
import ActiveListIndexTypes::*;

module FaDCacheMissHandler(
    FaDCacheIF.MissHandler port,
    CacheSystemIF.DCache cacheSystem,
    RecoveryManagerIF.DCacheMissHandler recovery
);

    // ═══════════════════════════════════════════════════════════════════════
    // Constants
    // ═══════════════════════════════════════════════════════════════════════
    localparam TOTAL_LINES = DCACHE_INDEX_NUM * DCACHE_WAY_NUM;
    localparam TOTAL_LINES_BITS = (TOTAL_LINES > 1) ? $clog2(TOTAL_LINES) : 1;

    // ═══════════════════════════════════════════════════════════════════════
    // MSHR Register
    // ═══════════════════════════════════════════════════════════════════════
    MissStatusHandlingRegister mshr, nextMSHR;

    // Additional FaDCache-specific fields
    FaDCacheRowPath regEvictRow, nextEvictRow;
    DCacheWayPath regEvictWay, nextEvictWay;
    FaDCacheRowPath regTargetRow, nextTargetRow;  // For cache fill
    DCacheWayPath regTargetWay, nextTargetWay;    // For cache fill
    DCacheWayPath regFlushWay, nextFlushWay;      // For flush tracking

    // Flush detection
    logic flushMSHR_Entry;
    logic flushMSHR_Allocation;

    // Store data for merge
    DCacheLinePath storedLineData;
    logic [DCACHE_LINE_BYTE_NUM-1:0] storedLineByteWE;

    // ═══════════════════════════════════════════════════════════════════════
    // Helper Functions
    // ═══════════════════════════════════════════════════════════════════════

    // Convert global eviction pointer to row/way
    function automatic FaDCacheRowPath EvictPtrToRow(
        input logic [TOTAL_LINES_BITS-1:0] ptr
    );
        return ptr / DCACHE_WAY_NUM;
    endfunction

    function automatic DCacheWayPath EvictPtrToWay(
        input logic [TOTAL_LINES_BITS-1:0] ptr
    );
        return ptr % DCACHE_WAY_NUM;
    endfunction

    // To a line address from a full address (zero out offset bits)
    function automatic PhyAddrPath ToLineAddrFromFullAddr(input PhyAddrPath addr);
        return {
            addr[PHY_ADDR_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH],
            { DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0} }
        };
    endfunction

    // Merge stored data and fetched line
    function automatic DCacheLinePath MergeStoreData(
        input DCacheLinePath fetchedLine,
        input DCacheLinePath storedLine,
        input logic [DCACHE_LINE_BYTE_NUM-1:0] storedDirty
    );
        DCacheLinePath result;
        for (int i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
            for (int b = 0; b < 8; b++) begin
                result[i*8 + b] = storedDirty[i] ? storedLine[i*8 + b] : fetchedLine[i*8 + b];
            end
        end
        return result;
    endfunction

    // ═══════════════════════════════════════════════════════════════════════
    // Sequential Logic
    // ═══════════════════════════════════════════════════════════════════════
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            mshr <= '0;
            mshr.phase <= MSHR_PHASE_INVALID;
            regEvictRow <= '0;
            regEvictWay <= '0;
            regTargetRow <= '0;
            regTargetWay <= '0;
            regFlushWay <= '0;
        end
        else begin
            mshr <= nextMSHR;
            regEvictRow <= nextEvictRow;
            regEvictWay <= nextEvictWay;
            regTargetRow <= nextTargetRow;
            regTargetWay <= nextTargetWay;
            regFlushWay <= nextFlushWay;
        end
    end

    // ═══════════════════════════════════════════════════════════════════════
    // Flush Detection
    // ═══════════════════════════════════════════════════════════════════════
    always_comb begin
        // Detect if allocation should be cancelled
        flushMSHR_Allocation = SelectiveFlushDetector(
            recovery.toRecoveryPhase,
            recovery.flushRangeHeadPtr,
            recovery.flushRangeTailPtr,
            recovery.flushAllInsns,
            port.mshrAllocActiveListPtr
        );

        // Detect if existing MSHR entry should be flushed
        flushMSHR_Entry = SelectiveFlushDetector(
            recovery.toRecoveryPhase,
            recovery.flushRangeHeadPtr,
            recovery.flushRangeTailPtr,
            recovery.flushAllInsns,
            mshr.activeListPtr
        );
    end

    // ═══════════════════════════════════════════════════════════════════════
    // MSHR Phase State Machine
    // ═══════════════════════════════════════════════════════════════════════
    always_comb begin
        // Default: hold current values
        nextMSHR = mshr;
        nextEvictRow = regEvictRow;
        nextEvictWay = regEvictWay;
        nextTargetRow = regTargetRow;
        nextTargetWay = regTargetWay;
        nextFlushWay = regFlushWay;

        // Store data (captured from LSU)
        storedLineData = '0;  // Will be connected from Top module
        storedLineByteWE = '0;

        // Default: no array access request
        port.missHandlerArrayReq = FALSE;
        port.missHandlerArrayIndex = '0;
        for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
            port.missHandlerArrayWE[w] = FALSE;
            port.missHandlerTagIn[w] = '0;
            port.missHandlerDataIn[w] = '0;
            port.missHandlerByteWE[w] = '0;
            port.missHandlerDirtyIn[w] = FALSE;
        end

        // Default: no memory request
        port.memReqValid = FALSE;
        port.memReqWE = FALSE;
        port.memReqAddr = '0;
        port.memReqData = '0;

        // Flush complete signal
        port.mshrFlushComplete = FALSE;

        // Handle canBeInvalid signal from LSU (load completion)
        if (port.mshrMakeCanBeInvalid) begin
            nextMSHR.canBeInvalid = TRUE;
        end

        // Handle flush of allocator load
        if (flushMSHR_Entry && mshr.valid && !mshr.isAllocatedByStore) begin
            nextMSHR.isAllocatorLoadFlushed = TRUE;
            nextMSHR.canBeInvalid = TRUE;
        end

        // ═══════════════════════════════════════════════════════════════════
        // Main MSHR Phase State Machine
        // ═══════════════════════════════════════════════════════════════════
        case (mshr.phase)

            // ─────────────────────────────────────────────────────────────
            // INVALID: MSHR is free, waiting for allocation
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_INVALID: begin
                if (port.mshrAllocate && !flushMSHR_Allocation) begin
                    // Allocate MSHR
                    nextMSHR.valid = TRUE;
                    nextMSHR.newAddr = port.mshrAllocAddr;
                    nextMSHR.isAllocatedByStore = port.mshrAllocIsStore;
                    nextMSHR.isUncachable = port.mshrAllocIsUncachable;
                    nextMSHR.activeListPtr = port.mshrAllocActiveListPtr;
                    nextMSHR.canBeInvalid = FALSE;
                    nextMSHR.isAllocatorLoadFlushed = FALSE;
                    nextMSHR.newValid = FALSE;
                    nextMSHR.victimValid = FALSE;
                    nextMSHR.victimDirty = FALSE;
                    nextMSHR.victimReceived = FALSE;
                    nextMSHR.memSerial = '0;
                    nextMSHR.memWSerial = '0;

                    // Check if this is a cache hit (data already available)
                    if (port.mshrAllocIsHit) begin
                        // Cache HIT: store hit data and go directly to complete
                        nextMSHR.line = port.mshrAllocHitData;
                        nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    end
                    // Determine where to place data (miss case)
                    else if (port.mshrAllocIsUncachable) begin
                        // Uncachable: skip victim handling
                        nextMSHR.line = '0;
                        nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    end
                    else if (port.searchFoundInvalid) begin
                        // Found invalid slot during search - use it
                        nextMSHR.line = '0;
                        nextTargetRow = port.searchFirstInvalidRow;
                        nextTargetWay = port.searchFirstInvalidWay;
                        nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    end
                    else begin
                        // No invalid slot - need to evict
                        nextMSHR.line = '0;
                        nextEvictRow = EvictPtrToRow(port.globalEvictPtr);
                        nextEvictWay = EvictPtrToWay(port.globalEvictPtr);
                        nextTargetRow = EvictPtrToRow(port.globalEvictPtr);
                        nextTargetWay = EvictPtrToWay(port.globalEvictPtr);
                        nextMSHR.phase = MSHR_PHASE_VICTIM_REQUEST;
                    end
                end

                // Handle flush mode
                if (port.dcFlushing) begin
                    nextMSHR.valid = TRUE;
                    nextMSHR.phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                    nextMSHR.flushIndex = '0;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // VICTIM_REQUEST: Read victim line from cache
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_VICTIM_REQUEST: begin
                if (mshr.isAllocatorLoadFlushed) begin
                    // Skip if allocator was flushed
                    nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                end
                else begin
                    // Request to read victim data
                    port.missHandlerArrayReq = TRUE;
                    port.missHandlerArrayIndex = regEvictRow;
                    nextMSHR.phase = MSHR_PHASE_VICTIM_RECEIVE_TAG;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // VICTIM_RECEIVE_TAG: Receive tag (1 cycle latency)
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_VICTIM_RECEIVE_TAG: begin
                // Check if victim is valid
                if (port.arrayTagOut[regEvictWay].valid) begin
                    // Build victim address from stored tag
                    nextMSHR.victimAddr = {
                        port.arrayTagOut[regEvictWay].tag,
                        { DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0} }
                    };
                    nextMSHR.victimValid = TRUE;
                end
                else begin
                    nextMSHR.victimValid = FALSE;
                end
                nextMSHR.phase = MSHR_PHASE_VICTIM_RECEIVE_DATA;
            end

            // ─────────────────────────────────────────────────────────────
            // VICTIM_RECEIVE_DATA: Receive data and dirty bit
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_VICTIM_RECEIVE_DATA: begin
                // Capture victim data
                nextMSHR.victimReceived = TRUE;
                nextMSHR.line = port.arrayDataOut[regEvictWay];
                nextMSHR.victimDirty = port.arrayDirtyOut[regEvictWay];

                if (mshr.victimValid && port.arrayDirtyOut[regEvictWay]) begin
                    // Dirty victim - need to write back
                    nextMSHR.phase = MSHR_PHASE_VICTIM_WRITE_TO_MEM;
                end
                else begin
                    // Clean or invalid victim - skip writeback
                    nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // VICTIM_WRITE_TO_MEM: Write dirty victim to memory
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_VICTIM_WRITE_TO_MEM: begin
                port.memReqValid = TRUE;
                port.memReqWE = TRUE;
                port.memReqAddr = mshr.victimAddr;
                port.memReqData = mshr.line;

                if (cacheSystem.dcMemAccessReqAck.ack) begin
                    nextMSHR.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
                    nextMSHR.phase = MSHR_PHASE_VICTIM_WRITE_COMPLETE;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // VICTIM_WRITE_COMPLETE: Wait for writeback completion
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_VICTIM_WRITE_COMPLETE: begin
                if (cacheSystem.dcMemAccessResponse.valid &&
                    cacheSystem.dcMemAccessResponse.serial == mshr.memWSerial) begin
                    nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_REQUEST;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // MISS_READ_MEM_REQUEST: Request miss data from memory
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_MISS_READ_MEM_REQUEST: begin
                nextMSHR.victimValid = FALSE;

                port.memReqValid = TRUE;
                port.memReqWE = FALSE;
                port.memReqAddr = ToLineAddrFromFullAddr(mshr.newAddr);

                if (cacheSystem.dcMemAccessReqAck.ack) begin
                    nextMSHR.memSerial = cacheSystem.dcMemAccessReqAck.serial;
                    nextMSHR.phase = MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // MISS_READ_MEM_RECEIVE: Wait for memory data
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_MISS_READ_MEM_RECEIVE: begin
                if (cacheSystem.dcMemAccessResult.valid &&
                    cacheSystem.dcMemAccessResult.serial == mshr.memSerial) begin
                    // Received data from memory
                    nextMSHR.line = cacheSystem.dcMemAccessResult.data;
                    nextMSHR.newValid = TRUE;

                    if (mshr.isAllocatedByStore) begin
                        nextMSHR.phase = MSHR_PHASE_MISS_MERGE_STORE_DATA;
                    end
                    else if (mshr.isUncachable) begin
                        // Uncachable load - don't update cache
                        nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    end
                    else begin
                        // Cachable load - write to cache
                        nextMSHR.phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                    end
                end
            end

            // ─────────────────────────────────────────────────────────────
            // MISS_MERGE_STORE_DATA: Merge store data with fetched line
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_MISS_MERGE_STORE_DATA: begin
                // Merge store data with fetched line
                // Note: storedLineData/ByteWE come from Top module
                nextMSHR.line = MergeStoreData(mshr.line, storedLineData, storedLineByteWE);

                if (mshr.isUncachable) begin
                    // Uncachable store - write merged data to memory
                    nextMSHR.phase = MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM;
                end
                else begin
                    // Cachable store - write to cache
                    nextMSHR.phase = MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // UNCACHABLE_WRITE_TO_MEM: Write uncachable store to memory
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM: begin
                port.memReqValid = TRUE;
                port.memReqWE = TRUE;
                port.memReqAddr = ToLineAddrFromFullAddr(mshr.newAddr);
                port.memReqData = mshr.line;

                if (cacheSystem.dcMemAccessReqAck.ack) begin
                    nextMSHR.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
                    nextMSHR.phase = MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // UNCACHABLE_WRITE_COMPLETE: Wait for uncachable write
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE: begin
                if (cacheSystem.dcMemAccessResponse.valid &&
                    cacheSystem.dcMemAccessResponse.serial == mshr.memWSerial) begin
                    nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // MISS_WRITE_CACHE_REQUEST: Write data to cache array
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_MISS_WRITE_CACHE_REQUEST: begin
                if (mshr.isAllocatorLoadFlushed) begin
                    // Skip cache write if allocator was flushed
                    nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                end
                else begin
                    // Write to cache
                    port.missHandlerArrayReq = TRUE;
                    port.missHandlerArrayIndex = regTargetRow;
                    port.missHandlerArrayWE[regTargetWay] = TRUE;
                    port.missHandlerTagIn[regTargetWay].valid = TRUE;
                    port.missHandlerTagIn[regTargetWay].tag = ToFaTag(mshr.newAddr);
                    port.missHandlerDataIn[regTargetWay] = mshr.line;
                    port.missHandlerByteWE[regTargetWay] = {DCACHE_LINE_BYTE_NUM{1'b1}};
                    port.missHandlerDirtyIn[regTargetWay] = mshr.isAllocatedByStore;

                    // Write completes this cycle
                    nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // MISS_HANDLING_COMPLETE: Wait for cleanup condition
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_MISS_HANDLING_COMPLETE: begin
                if (mshr.canBeInvalid || mshr.isAllocatedByStore) begin
                    // UNIFIED CLEANUP - reset ALL fields
                    nextMSHR = '0;
                    nextMSHR.phase = MSHR_PHASE_INVALID;
                end
            end

            // ─────────────────────────────────────────────────────────────
            // FLUSH States (simplified - handled by MissHandler)
            // ─────────────────────────────────────────────────────────────
            MSHR_PHASE_FLUSH_VICTIM_REQEUST: begin
                // Request flush victim data
                port.missHandlerArrayReq = TRUE;
                port.missHandlerArrayIndex = mshr.flushIndex;
                nextFlushWay = '0;
                nextMSHR.phase = MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG;
            end

            MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG: begin
                // Check all ways for valid entries
                for (int w = 0; w < DCACHE_WAY_NUM; w++) begin
                    if (port.arrayTagOut[w].valid) begin
                        nextMSHR.victimValid = TRUE;
                        nextMSHR.victimAddr = {
                            port.arrayTagOut[w].tag,
                            { DCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0} }
                        };
                        nextFlushWay = w[DCacheWayPath'(0) +: $bits(DCacheWayPath)];
                        break;
                    end
                end
                if (nextMSHR.victimValid) begin
                    nextMSHR.phase = MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA;
                end
                else begin
                    nextMSHR.phase = MSHR_PHASE_FLUSH_CHECK;
                end
            end

            MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA: begin
                nextMSHR.victimReceived = TRUE;
                nextMSHR.line = port.arrayDataOut[regFlushWay];
                nextMSHR.victimDirty = port.arrayDirtyOut[regFlushWay];

                // Invalidate the line
                port.missHandlerArrayReq = TRUE;
                port.missHandlerArrayIndex = mshr.flushIndex;
                port.missHandlerArrayWE[regFlushWay] = TRUE;
                port.missHandlerTagIn[regFlushWay].valid = FALSE;
                port.missHandlerTagIn[regFlushWay].tag = '0;
                port.missHandlerDirtyIn[regFlushWay] = FALSE;

                if (port.arrayDirtyOut[regFlushWay]) begin
                    nextMSHR.phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM;
                end
                else begin
                    nextMSHR.phase = MSHR_PHASE_FLUSH_CHECK;
                end
            end

            MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM: begin
                port.memReqValid = TRUE;
                port.memReqWE = TRUE;
                port.memReqAddr = mshr.victimAddr;
                port.memReqData = mshr.line;

                if (cacheSystem.dcMemAccessReqAck.ack) begin
                    nextMSHR.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
                    nextMSHR.phase = MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE;
                end
            end

            MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE: begin
                if (cacheSystem.dcMemAccessResponse.valid &&
                    cacheSystem.dcMemAccessResponse.serial == mshr.memWSerial) begin
                    nextMSHR.phase = MSHR_PHASE_FLUSH_CHECK;
                end
            end

            MSHR_PHASE_FLUSH_CHECK: begin
                nextMSHR.victimValid = FALSE;
                nextMSHR.victimDirty = FALSE;
                nextMSHR.victimReceived = FALSE;

                if (&mshr.flushIndex) begin
                    // All rows flushed
                    port.mshrFlushComplete = TRUE;
                    nextMSHR = '0;
                    nextMSHR.phase = MSHR_PHASE_INVALID;
                end
                else begin
                    nextMSHR.flushIndex = mshr.flushIndex + 1;
                    nextMSHR.phase = MSHR_PHASE_FLUSH_VICTIM_REQEUST;
                end
            end

            default: begin
                nextMSHR.phase = MSHR_PHASE_INVALID;
            end

        endcase
    end

    // ═══════════════════════════════════════════════════════════════════════
    // Output Assignments
    // ═══════════════════════════════════════════════════════════════════════
    assign port.mshrValid = mshr.valid;
    assign port.mshrPhase = mshr.phase;
    assign port.mshrAddr = mshr.newAddr;
    assign port.mshrLine = mshr.line;
    assign port.mshrIsStore = mshr.isAllocatedByStore;
    assign port.mshrCanBeInvalid = mshr.canBeInvalid;
    assign port.mshrActiveListPtr = mshr.activeListPtr;
    assign port.victimRow = regEvictRow;
    assign port.victimWay = regEvictWay;

endmodule : FaDCacheMissHandler

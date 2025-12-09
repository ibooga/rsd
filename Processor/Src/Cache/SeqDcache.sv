// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// SeqDcache: Sequential Fully Associative Data Cache
//
// A fully associative cache that searches rows sequentially, with parallel
// way checking within each row. Uses global FIFO replacement policy.
// Designed to eliminate side-channel vulnerabilities from predictable
// address placement in set-associative caches.
//

`include "BasicMacros.sv"

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import MemoryMapTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;


//
// Helper functions for SeqDcache
//

// Extract tag from full address (all bits except byte offset)
function automatic SeqDcacheTagPath SeqDcache_ToTagFromFullAddr(input PhyAddrPath addr);
    return addr[PHY_ADDR_WIDTH-1 : SEQDCACHE_LINE_BYTE_NUM_BIT_WIDTH];
endfunction

// Build full address from tag (add zero byte offset)
function automatic PhyAddrPath SeqDcache_BuildFullAddr(input SeqDcacheTagPath tag);
    return {tag, {SEQDCACHE_LINE_BYTE_NUM_BIT_WIDTH{1'b0}}};
endfunction

// Convert row and way to entry index
function automatic SeqDcacheEntryPath SeqDcache_ToEntryIndex(
    input SeqDcacheRowPath row,
    input SeqDcacheWayPath way
);
    return (row * SEQDCACHE_WAYS_PER_ROW) + way;
endfunction

// Convert entry index to row
function automatic SeqDcacheRowPath SeqDcache_EntryToRow(input SeqDcacheEntryPath entry);
    return entry / SEQDCACHE_WAYS_PER_ROW;
endfunction

// Convert entry index to way
function automatic SeqDcacheWayPath SeqDcache_EntryToWay(input SeqDcacheEntryPath entry);
    return entry % SEQDCACHE_WAYS_PER_ROW;
endfunction

// Merge stored data and fetched line (same as DCache)
function automatic void SeqDcache_MergeStoreDataToLine(
    output SeqDcacheLinePath dstLine,
    input SeqDcacheLinePath fetchedLine,
    input SeqDcacheLinePath storedLine,
    input logic [SEQDCACHE_LINE_BYTE_NUM-1:0] storedDirty
);
    for (int i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin
        for (int b = 0; b < 8; b++) begin
            dstLine[i*8 + b] = storedDirty[i] ? storedLine[i*8 + b] : fetchedLine[i*8 + b];
        end
    end
endfunction

// Create a cleared MSHR entry
function automatic SeqDcacheMissStatusHandlingRegister SeqDcache_ClearedMSHR();
    SeqDcacheMissStatusHandlingRegister mshr;
    mshr = '0;
    return mshr;
endfunction


//
// SeqDcache Controller
// Manages the overall cache state (normal, flushing, etc.)
//
module SeqDcacheController(SeqDcacheIF.SeqDcacheController port);

    SeqDcachePhase regPhase, nextPhase;

    logic dcFlushReqAck;
    logic dcFlushComplete;
    logic mshrBusy;
    logic loadStoreBusy;

    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            regPhase <= SEQDCACHE_PHASE_NORMAL;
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
            nextPhase = SEQDCACHE_PHASE_NORMAL;
        end

        SEQDCACHE_PHASE_NORMAL: begin
            for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
                if (port.mshrPhase[i] != SEQDCACHE_MSHR_PHASE_INVALID) begin
                    mshrBusy = TRUE;
                end
            end
            for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
                if (port.lsuCacheGrtReg[i] || port.lsuCacheGrt[i]) begin
                    loadStoreBusy = TRUE;
                end
            end

            dcFlushReqAck = !mshrBusy;
            if (port.dcFlushReq && dcFlushReqAck) begin
                nextPhase = SEQDCACHE_PHASE_FLUSH_PROCESSING;
            end
        end

        SEQDCACHE_PHASE_FLUSH_PROCESSING: begin
            if (port.mshrFlushComplete) begin
                nextPhase = SEQDCACHE_PHASE_FLUSH_COMPLETE;
            end
        end

        SEQDCACHE_PHASE_FLUSH_COMPLETE: begin
            dcFlushComplete = TRUE;
            if (port.flushComplete) begin
                nextPhase = SEQDCACHE_PHASE_NORMAL;
            end
        end
        endcase

        port.dcFlushReqAck = dcFlushReqAck;
        port.dcFlushComplete = dcFlushComplete;
        port.dcFlushing = (regPhase == SEQDCACHE_PHASE_FLUSH_PROCESSING);
    end

    `RSD_ASSERT_CLK(
        port.clk,
        !(loadStoreBusy && port.dcFlushReq && dcFlushReqAck),
        "Inflight load or store found on SeqDcache flush request."
    );

endmodule : SeqDcacheController


//
// SeqDcache Search Controller
// Manages sequential row searching with parallel way comparison.
//
module SeqDcacheSearchController(SeqDcacheIF.SeqDcacheSearchController port);

    // Search state per LSU port
    SeqDcacheSearchPhase regSearchPhase[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheSearchPhase nextSearchPhase[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheRowPath regCurrentRow[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheRowPath nextCurrentRow[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheTagPath regSearchTag[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheTagPath nextSearchTag[SEQDCACHE_LSU_PORT_NUM];

    // Hit detection signals
    logic rowHit[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheWayPath rowHitWay[SEQDCACHE_LSU_PORT_NUM];
    logic mshrConflict[SEQDCACHE_LSU_PORT_NUM];

    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
                regSearchPhase[i] <= SEQDCACHE_SEARCH_IDLE;
                regCurrentRow[i] <= '0;
                regSearchTag[i] <= '0;
            end
        end
        else begin
            regSearchPhase <= nextSearchPhase;
            regCurrentRow <= nextCurrentRow;
            regSearchTag <= nextSearchTag;
        end
    end

    always_comb begin
        // Default outputs
        for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
            nextSearchPhase[i] = regSearchPhase[i];
            nextCurrentRow[i] = regCurrentRow[i];
            nextSearchTag[i] = regSearchTag[i];
            port.searchPhase[i] = regSearchPhase[i];
            port.currentSearchRow[i] = regCurrentRow[i];
            port.searchComplete[i] = FALSE;
            port.searchHit[i] = FALSE;
            port.hitEntry[i] = '0;
            rowHit[i] = FALSE;
            rowHitWay[i] = '0;
            mshrConflict[i] = FALSE;
        end

        // Process each LSU port
        for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
            // Check MSHR conflict (address matches any valid MSHR)
            for (int m = 0; m < SEQDCACHE_MSHR_NUM; m++) begin
                if (port.mshrValid[m] &&
                    SeqDcache_ToTagFromFullAddr(port.mshrAddr[m]) == regSearchTag[i]
                ) begin
                    mshrConflict[i] = TRUE;
                end
            end

            // Check for hit in current row (parallel way comparison)
            if (regSearchPhase[i] == SEQDCACHE_SEARCH_ACTIVE) begin
                for (int w = 0; w < SEQDCACHE_WAYS_PER_ROW; w++) begin
                    // Read from tag array for current row
                    // Port 0 is used for reads
                    if (port.tagArrayValidOut[regCurrentRow[i]][w][0] &&
                        port.tagArrayDataOut[regCurrentRow[i]][w][0] == regSearchTag[i] &&
                        !mshrConflict[i]
                    ) begin
                        rowHit[i] = TRUE;
                        rowHitWay[i] = w;
                    end
                end
            end

            // State machine
            case (regSearchPhase[i])
            SEQDCACHE_SEARCH_IDLE: begin
                // Start new search when request comes in
                if (port.lsuCacheReq[i] && port.lsuCacheGrt[i] && !port.dcFlushing) begin
                    nextSearchPhase[i] = SEQDCACHE_SEARCH_ACTIVE;
                    nextCurrentRow[i] = '0;  // Start from row 0
                    nextSearchTag[i] = port.lsuMuxIn[i].tagDataIn;
                end
            end

            SEQDCACHE_SEARCH_ACTIVE: begin
                if (mshrConflict[i]) begin
                    // MSHR conflict - signal and return to idle
                    nextSearchPhase[i] = SEQDCACHE_SEARCH_CONFLICT;
                    port.searchComplete[i] = TRUE;
                    port.searchHit[i] = FALSE;
                end
                else if (rowHit[i]) begin
                    // Hit found in current row
                    nextSearchPhase[i] = SEQDCACHE_SEARCH_HIT;
                    port.searchComplete[i] = TRUE;
                    port.searchHit[i] = TRUE;
                    port.hitEntry[i] = SeqDcache_ToEntryIndex(regCurrentRow[i], rowHitWay[i]);
                end
                else if (regCurrentRow[i] == SEQDCACHE_ROW_NUM - 1) begin
                    // All rows searched, no hit - miss
                    nextSearchPhase[i] = SEQDCACHE_SEARCH_MISS;
                    port.searchComplete[i] = TRUE;
                    port.searchHit[i] = FALSE;
                end
                else begin
                    // Move to next row
                    nextCurrentRow[i] = regCurrentRow[i] + 1;
                end
            end

            SEQDCACHE_SEARCH_HIT,
            SEQDCACHE_SEARCH_MISS,
            SEQDCACHE_SEARCH_CONFLICT: begin
                // Return to idle, ready for next request
                nextSearchPhase[i] = SEQDCACHE_SEARCH_IDLE;
            end

            default: begin
                nextSearchPhase[i] = SEQDCACHE_SEARCH_IDLE;
            end
            endcase
        end
    end

endmodule : SeqDcacheSearchController


//
// SeqDcache Memory Request Port Arbiter
//
module SeqDcacheMemoryReqPortArbiter(SeqDcacheIF.SeqDcacheMemoryReqPortArbiter port);

    logic req[SEQDCACHE_MSHR_NUM];
    logic grant[SEQDCACHE_MSHR_NUM];
    SeqDcache_MSHR_IndexPath memInSel;
    logic memValid;

    always_comb begin
        for (int r = 0; r < SEQDCACHE_MSHR_NUM; r++) begin
            grant[r] = FALSE;
            req[r] = port.mshrMemReq[r];
        end

        memInSel = '0;
        memValid = FALSE;
        for (int r = 0; r < SEQDCACHE_MSHR_NUM; r++) begin
            if (req[r]) begin
                grant[r] = TRUE;
                memInSel = r;
                memValid = TRUE;
                break;
            end
        end

        port.memInSel = memInSel;
        port.memValid = memValid;
        for (int r = 0; r < SEQDCACHE_MSHR_NUM; r++) begin
            port.mshrMemGrt[r] = grant[r];
        end
    end

endmodule : SeqDcacheMemoryReqPortArbiter


//
// SeqDcache Memory Request Port Multiplexer
//
module SeqDcacheMemoryReqPortMultiplexer(SeqDcacheIF.SeqDcacheMemoryReqPortMultiplexer port);

    SeqDcache_MSHR_IndexPath portIn;

    always_comb begin
        portIn = port.memInSel;

        port.memAddr = port.mshrMemMuxIn[portIn].addr;
        port.memData = port.mshrMemMuxIn[portIn].data;
        port.memWE = port.mshrMemMuxIn[portIn].we;

        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            port.mshrMemMuxOut[i].ack = port.memReqAck;
            port.mshrMemMuxOut[i].serial = port.memSerial;
            port.mshrMemMuxOut[i].wserial = port.memWSerial;
        end
    end

endmodule : SeqDcacheMemoryReqPortMultiplexer


//
// SeqDcache Array Port Arbiter
//
module SeqDcacheArrayPortArbiter(SeqDcacheIF.SeqDcacheArrayPortArbiter port);

    logic req[SEQDCACHE_MUX_PORT_NUM];
    logic grant[SEQDCACHE_MUX_PORT_NUM];

    SeqDcacheMuxPortIndexPath cacheArrayInSel[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheArrayPortIndex cacheArrayOutSel[SEQDCACHE_MUX_PORT_NUM];
    logic cacheArrayInGrant[SEQDCACHE_ARRAY_PORT_NUM];

    always_comb begin
        for (int r = 0; r < SEQDCACHE_MUX_PORT_NUM; r++) begin
            cacheArrayOutSel[r] = '0;
            grant[r] = FALSE;
        end

        // Merge inputs
        for (int r = 0; r < SEQDCACHE_LSU_PORT_NUM; r++) begin
            if (port.dcFlushing) begin
                req[r] = FALSE;
            end
            else begin
                req[r] = port.lsuCacheReq[r];
            end
        end
        for (int r = 0; r < SEQDCACHE_MSHR_NUM; r++) begin
            req[r + SEQDCACHE_LSU_PORT_NUM] = port.mshrCacheReq[r];
        end

        // Arbitrate
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            cacheArrayInGrant[p] = FALSE;
            cacheArrayInSel[p] = '0;
            for (int r = 0; r < SEQDCACHE_MUX_PORT_NUM; r++) begin
                if (req[r]) begin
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

        for (int r = 0; r < SEQDCACHE_LSU_PORT_NUM; r++) begin
            port.lsuCacheGrt[r] = grant[r];
        end
        for (int r = 0; r < SEQDCACHE_MSHR_NUM; r++) begin
            port.mshrCacheGrt[r] = grant[r + SEQDCACHE_LSU_PORT_NUM];
        end
    end

endmodule : SeqDcacheArrayPortArbiter


//
// SeqDcache Array Port Multiplexer
//
module SeqDcacheArrayPortMultiplexer(SeqDcacheIF.SeqDcacheArrayPortMultiplexer port);

    SeqDcacheMuxPortIndexPath portIn;
    SeqDcacheMuxPortIndexPath portInRegTagStg[SEQDCACHE_ARRAY_PORT_NUM];
    logic portInRegGrantTagStg[SEQDCACHE_ARRAY_PORT_NUM];

    SeqDcacheArrayPortIndex portOutRegTagStg[SEQDCACHE_MUX_PORT_NUM];
    SeqDcacheArrayPortIndex portOutRegDataStg[SEQDCACHE_MUX_PORT_NUM];

    SeqDcachePortMultiplexerIn muxIn[SEQDCACHE_MUX_PORT_NUM];
    SeqDcachePortMultiplexerIn muxInReg[SEQDCACHE_ARRAY_PORT_NUM];

    SeqDcachePortMultiplexerTagOut muxTagOut[SEQDCACHE_MUX_PORT_NUM];
    SeqDcachePortMultiplexerDataOut muxDataOut[SEQDCACHE_MUX_PORT_NUM];

    logic tagHit[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheWayPath hitWay[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheRowPath hitRow[SEQDCACHE_ARRAY_PORT_NUM];
    logic mshrConflict[SEQDCACHE_ARRAY_PORT_NUM];

    logic mshrAddrHit[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcache_MSHR_IndexPath mshrAddrHitMSHRID[SEQDCACHE_ARRAY_PORT_NUM];
    logic mshrReadHit[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheLinePath mshrReadData[SEQDCACHE_ARRAY_PORT_NUM];

    // Temporary signals for synthesis compatibility
    SeqDcacheTagPath tagArrayDataOutTmp[SEQDCACHE_ROW_NUM][SEQDCACHE_WAYS_PER_ROW][SEQDCACHE_ARRAY_PORT_NUM];
    logic tagArrayValidOutTmp[SEQDCACHE_ROW_NUM][SEQDCACHE_WAYS_PER_ROW][SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheLinePath dataArrayDataOutTmp[SEQDCACHE_ARRAY_PORT_NUM];
    logic dataArrayDirtyOutTmp[SEQDCACHE_ARRAY_PORT_NUM];

    always_ff @(posedge port.clk) begin
        for (int i = 0; i < SEQDCACHE_ARRAY_PORT_NUM; i++) begin
            if (port.rst) begin
                portInRegTagStg[i] <= '0;
                muxInReg[i] <= '0;
                portInRegGrantTagStg[i] <= FALSE;
            end
            else begin
                portInRegTagStg[i] <= port.cacheArrayInSel[i];
                muxInReg[i] <= muxIn[port.cacheArrayInSel[i]];
                portInRegGrantTagStg[i] <= port.cacheArrayInGrant[i];
            end
        end

        for (int i = 0; i < SEQDCACHE_MUX_PORT_NUM; i++) begin
            if (port.rst) begin
                portOutRegTagStg[i] <= '0;
                portOutRegDataStg[i] <= '0;
            end
            else begin
                portOutRegTagStg[i] <= port.cacheArrayOutSel[i];
                portOutRegDataStg[i] <= portOutRegTagStg[i];
            end
        end
    end

    always_comb begin
        // Merge inputs
        for (int r = 0; r < SEQDCACHE_LSU_PORT_NUM; r++) begin
            muxIn[r] = port.lsuMuxIn[r];
        end
        for (int r = 0; r < SEQDCACHE_MSHR_NUM; r++) begin
            muxIn[r + SEQDCACHE_LSU_PORT_NUM] = port.mshrCacheMuxIn[r];
        end

        // Copy tag array outputs for synthesis compatibility
        tagArrayDataOutTmp = port.tagArrayDataOut;
        tagArrayValidOutTmp = port.tagArrayValidOut;

        // Tag array inputs (address stage)
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            portIn = port.cacheArrayInSel[p];
            port.tagArrayWE[p] = muxIn[portIn].tagWE;
            port.tagArrayEntryIn[p] = muxIn[portIn].entryIn;
            port.tagArrayDataIn[p] = muxIn[portIn].tagDataIn;
            port.tagArrayValidIn[p] = muxIn[portIn].tagValidIn;
        end

        // Hit/miss detection (tag stage)
        // For fully associative cache, we search all entries
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            mshrConflict[p] = FALSE;
            mshrReadHit[p] = FALSE;
            mshrAddrHit[p] = FALSE;
            mshrAddrHitMSHRID[p] = '0;
            mshrReadData[p] = '0;

            // Check MSHR conflict
            for (int m = 0; m < SEQDCACHE_MSHR_NUM; m++) begin
                if (port.mshrValid[m] &&
                    SeqDcache_ToTagFromFullAddr(port.mshrAddr[m]) == muxInReg[p].tagDataIn
                ) begin
                    mshrConflict[p] = TRUE;

                    if (port.mshrPhase[m] >= SEQDCACHE_MSHR_PHASE_MISS_WRITE_CACHE_REQUEST) begin
                        mshrReadHit[p] = TRUE;
                    end
                    mshrAddrHit[p] = TRUE;
                    mshrAddrHitMSHRID[p] = m;
                    mshrReadData[p] = port.mshrData[m];
                end
            end

            // Search for hit across all rows and ways
            tagHit[p] = FALSE;
            hitWay[p] = '0;
            hitRow[p] = '0;

            // Use search results from SeqDcacheSearchController for LSU ports
            if (p < SEQDCACHE_LSU_PORT_NUM) begin
                if (port.searchPhase[p] == SEQDCACHE_SEARCH_HIT) begin
                    tagHit[p] = TRUE;
                    hitRow[p] = SeqDcache_EntryToRow(port.hitEntry[p]);
                    hitWay[p] = SeqDcache_EntryToWay(port.hitEntry[p]);
                end
            end
            else begin
                // MSHR ports do direct lookup (they know the entry)
                for (int row = 0; row < SEQDCACHE_ROW_NUM; row++) begin
                    for (int way = 0; way < SEQDCACHE_WAYS_PER_ROW; way++) begin
                        if (tagArrayValidOutTmp[row][way][p] &&
                            tagArrayDataOutTmp[row][way][p] == muxInReg[p].tagDataIn &&
                            !mshrConflict[p]
                        ) begin
                            tagHit[p] = TRUE;
                            hitRow[p] = row;
                            hitWay[p] = way;
                        end
                    end
                end
            end
        end

        // Tag array outputs
        for (int r = 0; r < SEQDCACHE_MUX_PORT_NUM; r++) begin
            // For SeqDcache, we output tags from a specific row based on search state
            for (int w = 0; w < SEQDCACHE_WAYS_PER_ROW; w++) begin
                // Default to row 0
                muxTagOut[r].tagDataOut[w] = tagArrayDataOutTmp[0][w][portOutRegTagStg[r]];
                muxTagOut[r].tagValidOut[w] = tagArrayValidOutTmp[0][w][portOutRegTagStg[r]];
            end
            muxTagOut[r].tagHit = tagHit[portOutRegTagStg[r]];
            muxTagOut[r].hitWay = hitWay[portOutRegTagStg[r]];
            muxTagOut[r].hitRow = hitRow[portOutRegTagStg[r]];
            muxTagOut[r].mshrConflict = mshrConflict[portOutRegTagStg[r]];
            muxTagOut[r].mshrReadHit = mshrReadHit[portOutRegTagStg[r]];
            muxTagOut[r].mshrAddrHit = mshrAddrHit[portOutRegTagStg[r]];
            muxTagOut[r].mshrAddrHitMSHRID = mshrAddrHitMSHRID[portOutRegTagStg[r]];
            muxTagOut[r].mshrReadData = mshrReadData[portOutRegTagStg[r]];
        end

        // Data array inputs (tag stage)
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            port.dataArrayDataIn[p] = muxInReg[p].dataDataIn;
            port.dataArrayDirtyIn[p] = muxInReg[p].dataDirtyIn;
            port.dataArrayByteWE_In[p] = muxInReg[p].dataByteWE;

            // Write to hit entry or evict entry
            if (muxInReg[p].tagWE) begin
                port.dataArrayEntryIn[p] = muxInReg[p].evictEntry;
            end
            else begin
                port.dataArrayEntryIn[p] = SeqDcache_ToEntryIndex(hitRow[p], hitWay[p]);
            end

            port.dataArrayWE[p] =
                muxInReg[p].dataWE || (muxInReg[p].dataWE_OnTagHit && tagHit[p]);

            // For victim eviction, read from FIFO-selected entry
            if (muxInReg[p].isVictimEviction) begin
                port.dataArrayReadEntry[p] = muxInReg[p].evictEntry;
            end
            else begin
                port.dataArrayReadEntry[p] = SeqDcache_ToEntryIndex(hitRow[p], hitWay[p]);
            end
        end

        // FIFO pointer update
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            port.fifoWE[p] = FALSE;
            port.nextFifoPtr = port.fifoPtr;

            if (muxInReg[p].tagWE && !muxInReg[p].isFlushReq) begin
                // Allocating new entry - advance FIFO pointer
                port.fifoWE[p] = TRUE;
                if (port.fifoPtr == SEQDCACHE_ENTRY_NUM - 1) begin
                    port.nextFifoPtr = '0;
                end
                else begin
                    port.nextFifoPtr = port.fifoPtr + 1;
                end
            end
        end

        // Data array outputs (data stage)
        dataArrayDataOutTmp = port.dataArrayDataOut;
        dataArrayDirtyOutTmp = port.dataArrayDirtyOut;
        for (int r = 0; r < SEQDCACHE_MUX_PORT_NUM; r++) begin
            muxDataOut[r].dataDataOut = dataArrayDataOutTmp[portOutRegDataStg[r]];
            muxDataOut[r].dataDirtyOut = dataArrayDirtyOutTmp[portOutRegDataStg[r]];
            muxDataOut[r].fifoPtr = port.fifoPtr;
        end
    end

    // Output to each port
    always_comb begin
        for (int r = 0; r < SEQDCACHE_LSU_PORT_NUM; r++) begin
            port.lsuMuxTagOut[r] = muxTagOut[r];
            port.lsuMuxDataOut[r] = muxDataOut[r];
        end
        for (int r = 0; r < SEQDCACHE_MSHR_NUM; r++) begin
            port.mshrCacheMuxTagOut[r] = muxTagOut[r + SEQDCACHE_LSU_PORT_NUM];
            port.mshrCacheMuxDataOut[r] = muxDataOut[r + SEQDCACHE_LSU_PORT_NUM];
        end
    end

endmodule : SeqDcacheArrayPortMultiplexer


//
// SeqDcache Array
// Storage arrays for tag, data, and dirty bits.
// Uses FIFO replacement instead of LRU.
//
module SeqDcacheArray(SeqDcacheIF.SeqDcacheArray port);

    // Data array signals (organized by entry)
    logic dataArrayWE[SEQDCACHE_ENTRY_NUM][SEQDCACHE_ARRAY_PORT_NUM];
    logic dataArrayByteWE[SEQDCACHE_LINE_BYTE_NUM][SEQDCACHE_ENTRY_NUM][SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheEntryPath dataArrayIndex[SEQDCACHE_ARRAY_PORT_NUM];
    BytePath dataArrayIn[SEQDCACHE_LINE_BYTE_NUM][SEQDCACHE_ARRAY_PORT_NUM];
    BytePath dataArrayOut[SEQDCACHE_LINE_BYTE_NUM][SEQDCACHE_ENTRY_NUM][SEQDCACHE_ARRAY_PORT_NUM];
    logic dataArrayDirtyIn[SEQDCACHE_ARRAY_PORT_NUM];
    logic dataArrayDirtyOut[SEQDCACHE_ENTRY_NUM][SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheEntryPath dataArrayReadEntryReg[SEQDCACHE_ARRAY_PORT_NUM];

    // Tag array signals
    logic tagArrayWE[SEQDCACHE_ENTRY_NUM][SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheEntryPath tagArrayIndex[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheTagValidPath tagArrayIn[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheTagValidPath tagArrayOut[SEQDCACHE_ENTRY_NUM][SEQDCACHE_ARRAY_PORT_NUM];

    // FIFO pointer register
    SeqDcacheEntryPath fifoPtrReg;

    // Reset index
    SeqDcacheEntryPath rstIndex;

    // Temporary signals for synthesis compatibility
    SeqDcacheByteEnablePath dataArrayByteWE_Tmp[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheLinePath dataArrayInTmp[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheLinePath dataArrayOutTmp[SEQDCACHE_ENTRY_NUM][SEQDCACHE_ARRAY_PORT_NUM];

    always_ff @(posedge port.clk) begin
        if (port.rstStart) begin
            rstIndex <= '0;
        end
        else begin
            rstIndex <= rstIndex + 1;
        end

        // FIFO pointer
        if (port.rst) begin
            fifoPtrReg <= '0;
        end
        else begin
            for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
                if (port.fifoWE[p]) begin
                    fifoPtrReg <= port.nextFifoPtr;
                end
            end
        end

        // Read entry register for data array output selection
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            if (port.rst) begin
                dataArrayReadEntryReg[p] <= '0;
            end
            else begin
                dataArrayReadEntryReg[p] <= port.dataArrayReadEntry[p];
            end
        end
    end

    // Generate storage arrays for each entry
    generate
        for (genvar entry = 0; entry < SEQDCACHE_ENTRY_NUM; entry++) begin : gen_entry
            // Data array - one RAM per byte per entry
            for (genvar i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin : gen_data_byte
                BlockTrueDualPortRAM #(
                    .ENTRY_NUM(1),  // Single entry per instance
                    .ENTRY_BIT_SIZE($bits(BytePath))
                ) dataArray (
                    .clk(port.clk),
                    .we(dataArrayByteWE[i][entry]),
                    .rwa({1'b0, 1'b0}),  // Single entry, index is always 0
                    .wv(dataArrayIn[i]),
                    .rv(dataArrayOut[i][entry])
                );
            end

            // Dirty array
            BlockTrueDualPortRAM #(
                .ENTRY_NUM(1),
                .ENTRY_BIT_SIZE(1)
            ) dirtyArray (
                .clk(port.clk),
                .we(dataArrayWE[entry]),
                .rwa({1'b0, 1'b0}),
                .wv(dataArrayDirtyIn),
                .rv(dataArrayDirtyOut[entry])
            );

            // Tag array
            BlockTrueDualPortRAM #(
                .ENTRY_NUM(1),
                .ENTRY_BIT_SIZE($bits(SeqDcacheTagValidPath))
            ) tagArray (
                .clk(port.clk),
                .we(tagArrayWE[entry]),
                .rwa({1'b0, 1'b0}),
                .wv(tagArrayIn),
                .rv(tagArrayOut[entry])
            );
        end
    endgenerate

    always_comb begin
        // FIFO pointer output
        port.fifoPtr = fifoPtrReg;

        // Initialize signals
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            for (int entry = 0; entry < SEQDCACHE_ENTRY_NUM; entry++) begin
                dataArrayWE[entry][p] = FALSE;
                tagArrayWE[entry][p] = FALSE;
                for (int i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin
                    dataArrayByteWE[i][entry][p] = FALSE;
                end
            end
        end

        // Temporary signals for synthesis compatibility
        dataArrayByteWE_Tmp = port.dataArrayByteWE_In;
        dataArrayInTmp = port.dataArrayDataIn;

        // Data array input conversion
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            dataArrayIndex[p] = port.dataArrayEntryIn[p];
            dataArrayDirtyIn[p] = port.dataArrayDirtyIn[p];

            for (int i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin
                for (int b = 0; b < 8; b++) begin
                    dataArrayIn[i][p][b] = dataArrayInTmp[p][i*8 + b];
                end
            end

            // Set write enables for target entry
            if (port.dataArrayWE[p]) begin
                dataArrayWE[dataArrayIndex[p]][p] = TRUE;
                for (int i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin
                    dataArrayByteWE[i][dataArrayIndex[p]][p] = dataArrayByteWE_Tmp[p][i];
                end
            end
        end

        // Tag array input conversion
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            tagArrayIndex[p] = port.tagArrayEntryIn[p];
            tagArrayIn[p].tag = port.tagArrayDataIn[p];
            tagArrayIn[p].valid = port.tagArrayValidIn[p];

            if (port.tagArrayWE[p]) begin
                tagArrayWE[tagArrayIndex[p]][p] = TRUE;
            end
        end

        // Data array output conversion
        for (int entry = 0; entry < SEQDCACHE_ENTRY_NUM; entry++) begin
            for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
                for (int i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin
                    for (int b = 0; b < 8; b++) begin
                        dataArrayOutTmp[entry][p][i*8 + b] = dataArrayOut[i][entry][p][b];
                    end
                end
            end
        end

        // Select output based on read entry
        for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
            port.dataArrayDataOut[p] = dataArrayOutTmp[dataArrayReadEntryReg[p]][p];
            port.dataArrayDirtyOut[p] = dataArrayDirtyOut[dataArrayReadEntryReg[p]][p];
        end

        // Tag array outputs - organized by row and way for search controller
        for (int row = 0; row < SEQDCACHE_ROW_NUM; row++) begin
            for (int way = 0; way < SEQDCACHE_WAYS_PER_ROW; way++) begin
                for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
                    SeqDcacheEntryPath entryIdx;
                    entryIdx = SeqDcache_ToEntryIndex(row, way);
                    port.tagArrayDataOut[row][way][p] = tagArrayOut[entryIdx][p].tag;
                    port.tagArrayValidOut[row][way][p] = tagArrayOut[entryIdx][p].valid;
                end
            end
        end

        // Reset logic
        if (port.rst) begin
            for (int p = 0; p < SEQDCACHE_ARRAY_PORT_NUM; p++) begin
                for (int entry = 0; entry < SEQDCACHE_ENTRY_NUM; entry++) begin
                    for (int i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin
                        dataArrayByteWE[i][entry][p] = FALSE;
                    end
                    tagArrayWE[entry][p] = FALSE;
                end
            end

            // Port 0 used for reset
            for (int i = 0; i < SEQDCACHE_LINE_BYTE_NUM; i++) begin
                dataArrayByteWE[i][rstIndex][0] = TRUE;
                dataArrayIn[i][0] = 8'hcd;
            end
            dataArrayWE[rstIndex][0] = TRUE;
            dataArrayDirtyIn[0] = FALSE;

            tagArrayWE[rstIndex][0] = TRUE;
            tagArrayIn[0].tag = '0;
            tagArrayIn[0].valid = FALSE;
        end
    end

endmodule : SeqDcacheArray


//
// SeqDcache Miss Handler
//
module SeqDcacheMissHandler(
    SeqDcacheIF.SeqDcacheMissHandler port,
    RecoveryManagerIF.DCacheMissHandler recovery
);

    SeqDcacheMissStatusHandlingRegister nextMSHR[SEQDCACHE_MSHR_NUM];
    SeqDcacheMissStatusHandlingRegister mshr[SEQDCACHE_MSHR_NUM];
    logic flushMSHR_Entry[SEQDCACHE_MSHR_NUM];
    logic flushMSHR_Allocation[SEQDCACHE_MSHR_NUM];

    logic portIsAllocatedByStore[SEQDCACHE_MSHR_NUM];
    SeqDcacheLinePath mergedLine[SEQDCACHE_MSHR_NUM];

    logic mshrFlushComplete[SEQDCACHE_MSHR_NUM];

`ifndef RSD_SYNTHESIS
    initial begin
        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            mshr[i] = '0;
        end
    end
`endif

    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
                mshr[i].valid <= FALSE;
                mshr[i].phase <= SEQDCACHE_MSHR_PHASE_INVALID;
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
        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            port.mshrPhase[i] = mshr[i].phase;
            port.mshrData[i] = mshr[i].line;
            port.mshrValid[i] = mshr[i].valid;
            port.mshrAddr[i] = mshr[i].newAddr;
        end

        port.mshrFlushComplete = mshrFlushComplete[0];
    end

    SeqDcacheLinePath portStoredLineData;
    logic [SEQDCACHE_LINE_BYTE_NUM-1:0] portStoredLineByteWE;

    always_comb begin
        portStoredLineData = port.storedLineData;
        portStoredLineByteWE = port.storedLineByteWE;
    end

    always_comb begin
        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            portIsAllocatedByStore[i] = port.isAllocatedByStore[i];
        end

        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            nextMSHR[i] = mshr[i];

            if (port.mshrCanBeInvalidDirect[i]) begin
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
                nextMSHR[i].isAllocatorLoadFlushed = TRUE;
                nextMSHR[i].canBeInvalid = TRUE;
            end

            // Cache request signals
            port.mshrCacheMuxIn[i].entryIn = mshr[i].evictEntry;
            port.mshrCacheMuxIn[i].tagDataIn = SeqDcache_ToTagFromFullAddr(mshr[i].newAddr);
            port.mshrCacheMuxIn[i].dataDataIn = mshr[i].line;
            port.mshrCacheMuxIn[i].dataByteWE = {SEQDCACHE_LINE_BYTE_NUM{1'b1}};
            port.mshrCacheMuxIn[i].tagValidIn = TRUE;

            port.mshrCacheReq[i] = FALSE;
            port.mshrCacheMuxIn[i].tagWE = FALSE;
            port.mshrCacheMuxIn[i].dataWE = FALSE;
            port.mshrCacheMuxIn[i].dataWE_OnTagHit = FALSE;
            port.mshrCacheMuxIn[i].dataDirtyIn = FALSE;
            port.mshrCacheMuxIn[i].evictEntry = mshr[i].evictEntry;
            port.mshrCacheMuxIn[i].isVictimEviction = FALSE;
            port.mshrCacheMuxIn[i].isFlushReq = FALSE;

            // Memory request signals
            port.mshrMemReq[i] = FALSE;
            port.mshrMemMuxIn[i].data = mshr[i].line;
            port.mshrMemMuxIn[i].we = FALSE;
            port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;

            mshrFlushComplete[i] = FALSE;
            mergedLine[i] = '0;

            case (mshr[i].phase)
            default: begin
                // Initialize MSHR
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
                    nextMSHR[i].evictEntry = port.fifoPtr;  // Use FIFO pointer for eviction
                    nextMSHR[i].flushEntry = '0;
                    nextMSHR[i].activeListPtr = port.initMSHR_ActiveListPtr[i];

                    if (port.isUncachable[i]) begin
                        nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_REQUEST;
                    end
                    else begin
                        nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_VICTIM_REQUEST;
                    end
                end
                else if (port.dcFlushing && (i == 0)) begin
                    // Flush uses MSHR[0]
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
                    nextMSHR[i].evictEntry = '0;
                    nextMSHR[i].flushEntry = '0;
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_REQUEST;
                end
            end

            SEQDCACHE_MSHR_PHASE_VICTIM_REQUEST: begin
                // Request to read victim entry
                port.mshrCacheReq[i] = TRUE;
                port.mshrCacheMuxIn[i].isVictimEviction = TRUE;
                port.mshrCacheMuxIn[i].evictEntry = mshr[i].evictEntry;

                if (port.mshrCacheGrt[i]) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_VICTIM_RECEIVE_TAG;
                end
            end

            SEQDCACHE_MSHR_PHASE_VICTIM_RECEIVE_TAG: begin
                // Receive tag from victim entry
                nextMSHR[i].victimValid = port.mshrCacheMuxTagOut[i].tagValidOut[0];

                // Build victim address from tag
                if (port.mshrCacheMuxTagOut[i].tagValidOut[0]) begin
                    nextMSHR[i].victimAddr = SeqDcache_BuildFullAddr(port.mshrCacheMuxTagOut[i].tagDataOut[0]);
                end

                // Store all tags from the row being evicted
                nextMSHR[i].tagDataOut = port.mshrCacheMuxTagOut[i].tagDataOut;
                nextMSHR[i].tagValidOut = port.mshrCacheMuxTagOut[i].tagValidOut;

                nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_VICTIM_RECEIVE_DATA;
            end

            SEQDCACHE_MSHR_PHASE_VICTIM_RECEIVE_DATA: begin
                // Receive data from victim entry
                nextMSHR[i].victimDirty = port.mshrCacheMuxDataOut[i].dataDirtyOut;
                nextMSHR[i].line = port.mshrCacheMuxDataOut[i].dataDataOut;
                nextMSHR[i].victimReceived = TRUE;

                if (mshr[i].victimValid && port.mshrCacheMuxDataOut[i].dataDirtyOut) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_VICTIM_WRITE_TO_MEM;
                end
                else begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_REQUEST;
                end
            end

            SEQDCACHE_MSHR_PHASE_VICTIM_WRITE_TO_MEM: begin
                // Write dirty victim to memory
                port.mshrMemReq[i] = TRUE;
                port.mshrMemMuxIn[i].we = TRUE;
                port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;
                port.mshrMemMuxIn[i].data = mshr[i].line;

                if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                    nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_VICTIM_WRITE_COMPLETE;
                end
            end

            SEQDCACHE_MSHR_PHASE_VICTIM_WRITE_COMPLETE: begin
                // Wait for write completion
                if (port.memAccessResponse.valid &&
                    port.memAccessResponse.serial == mshr[i].memWSerial
                ) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_REQUEST;
                end
            end

            SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_REQUEST: begin
                // Request data from memory
                port.mshrMemReq[i] = TRUE;
                port.mshrMemMuxIn[i].we = FALSE;
                port.mshrMemMuxIn[i].addr = mshr[i].newAddr;

                if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                    nextMSHR[i].memSerial = port.mshrMemMuxOut[i].serial;
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_RECEIVE;
                end
            end

            SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_RECEIVE: begin
                // Receive data from memory
                if (port.memAccessResult.valid &&
                    port.memAccessResult.serial == mshr[i].memSerial
                ) begin
                    nextMSHR[i].line = port.memAccessResult.data;
                    nextMSHR[i].newValid = TRUE;

                    if (mshr[i].isAllocatedByStore) begin
                        nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_MERGE_STORE_DATA;
                    end
                    else if (mshr[i].isUncachable) begin
                        nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_HANDLING_COMPLETE;
                    end
                    else begin
                        nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                    end
                end
            end

            SEQDCACHE_MSHR_PHASE_MISS_MERGE_STORE_DATA: begin
                // Merge store data with fetched line
                SeqDcache_MergeStoreDataToLine(
                    mergedLine[i],
                    mshr[i].line,
                    portStoredLineData,
                    portStoredLineByteWE
                );
                nextMSHR[i].line = mergedLine[i];

                if (mshr[i].isUncachable) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM;
                end
                else begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_WRITE_CACHE_REQUEST;
                end
            end

            SEQDCACHE_MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM: begin
                // Write uncachable data to memory
                port.mshrMemReq[i] = TRUE;
                port.mshrMemMuxIn[i].we = TRUE;
                port.mshrMemMuxIn[i].addr = mshr[i].newAddr;
                port.mshrMemMuxIn[i].data = mshr[i].line;

                if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                    nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE;
                end
            end

            SEQDCACHE_MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE: begin
                if (port.memAccessResponse.valid &&
                    port.memAccessResponse.serial == mshr[i].memWSerial
                ) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_HANDLING_COMPLETE;
                end
            end

            SEQDCACHE_MSHR_PHASE_MISS_WRITE_CACHE_REQUEST: begin
                // Write new data to cache
                port.mshrCacheReq[i] = TRUE;
                port.mshrCacheMuxIn[i].tagWE = TRUE;
                port.mshrCacheMuxIn[i].dataWE = TRUE;
                port.mshrCacheMuxIn[i].dataDirtyIn = mshr[i].isAllocatedByStore;
                port.mshrCacheMuxIn[i].evictEntry = mshr[i].evictEntry;

                if (port.mshrCacheGrt[i]) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_MISS_HANDLING_COMPLETE;
                end
            end

            SEQDCACHE_MSHR_PHASE_MISS_HANDLING_COMPLETE: begin
                // Release MSHR if allocator has received data
                if (mshr[i].canBeInvalid || mshr[i].isAllocatorLoadFlushed) begin
                    nextMSHR[i].valid = FALSE;
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_INVALID;
                end
            end

            // Flush phases
            SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_REQUEST: begin
                port.mshrCacheReq[i] = TRUE;
                port.mshrCacheMuxIn[i].isVictimEviction = TRUE;
                port.mshrCacheMuxIn[i].isFlushReq = TRUE;
                port.mshrCacheMuxIn[i].evictEntry = mshr[i].flushEntry;

                if (port.mshrCacheGrt[i]) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG;
                end
            end

            SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG: begin
                nextMSHR[i].victimValid = port.mshrCacheMuxTagOut[i].tagValidOut[0];
                if (port.mshrCacheMuxTagOut[i].tagValidOut[0]) begin
                    nextMSHR[i].victimAddr = SeqDcache_BuildFullAddr(port.mshrCacheMuxTagOut[i].tagDataOut[0]);
                end
                nextMSHR[i].tagDataOut = port.mshrCacheMuxTagOut[i].tagDataOut;
                nextMSHR[i].tagValidOut = port.mshrCacheMuxTagOut[i].tagValidOut;
                nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA;
            end

            SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA: begin
                nextMSHR[i].victimDirty = port.mshrCacheMuxDataOut[i].dataDirtyOut;
                nextMSHR[i].line = port.mshrCacheMuxDataOut[i].dataDataOut;

                if (mshr[i].victimValid && port.mshrCacheMuxDataOut[i].dataDirtyOut) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM;
                end
                else begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_CHECK;
                end
            end

            SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM: begin
                port.mshrMemReq[i] = TRUE;
                port.mshrMemMuxIn[i].we = TRUE;
                port.mshrMemMuxIn[i].addr = mshr[i].victimAddr;
                port.mshrMemMuxIn[i].data = mshr[i].line;

                if (port.mshrMemGrt[i] && port.mshrMemMuxOut[i].ack) begin
                    nextMSHR[i].memWSerial = port.mshrMemMuxOut[i].wserial;
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE;
                end
            end

            SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE: begin
                if (port.memAccessResponse.valid &&
                    port.memAccessResponse.serial == mshr[i].memWSerial
                ) begin
                    nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_CHECK;
                end
            end

            SEQDCACHE_MSHR_PHASE_FLUSH_CHECK: begin
                // Invalidate current entry
                port.mshrCacheReq[i] = TRUE;
                port.mshrCacheMuxIn[i].tagWE = TRUE;
                port.mshrCacheMuxIn[i].tagValidIn = FALSE;
                port.mshrCacheMuxIn[i].isFlushReq = TRUE;
                port.mshrCacheMuxIn[i].evictEntry = mshr[i].flushEntry;

                if (port.mshrCacheGrt[i]) begin
                    if (mshr[i].flushEntry == SEQDCACHE_ENTRY_NUM - 1) begin
                        // All entries flushed
                        mshrFlushComplete[i] = TRUE;
                        nextMSHR[i].valid = FALSE;
                        nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_INVALID;
                    end
                    else begin
                        // Move to next entry
                        nextMSHR[i].flushEntry = mshr[i].flushEntry + 1;
                        nextMSHR[i].phase = SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_REQUEST;
                    end
                end
            end
            endcase
        end
    end

endmodule : SeqDcacheMissHandler


//
// SeqDcache Main Module
//
module SeqDcache(
    LoadStoreUnitIF.DCache lsu,
    CacheSystemIF.DCache cacheSystem,
    ControllerIF.DCache ctrl,
    RecoveryManagerIF.DCacheMissHandler recovery
);

    logic hit[SEQDCACHE_LSU_PORT_NUM];
    logic missReq[SEQDCACHE_LSU_PORT_NUM];
    PhyAddrPath missAddr[SEQDCACHE_LSU_PORT_NUM];
    logic missIsUncachable[SEQDCACHE_LSU_PORT_NUM];
    ActiveListIndexPath missActiveListPtr[SEQDCACHE_LSU_PORT_NUM];

    // Interface
    SeqDcacheIF port(lsu.clk, lsu.rst, lsu.rstStart);

    // Submodules
    SeqDcacheController controller(port);
    SeqDcacheSearchController searchCtrl(port);
    SeqDcacheArray array(port);
    SeqDcacheArrayPortArbiter arrayArbiter(port);
    SeqDcacheArrayPortMultiplexer arrayMux(port);
    SeqDcacheMemoryReqPortArbiter memArbiter(port);
    SeqDcacheMemoryReqPortMultiplexer memMux(port);
    SeqDcacheMissHandler missHandler(port, recovery);

    // Stored data
    SeqDcacheLinePath storedLineData;
    logic [SEQDCACHE_LINE_BYTE_NUM-1:0] storedLineByteWE;

    // Pipeline registers
    PhyAddrPath dcReadAddrRegTagStg[SEQDCACHE_LSU_READ_PORT_NUM];
    PhyAddrPath dcReadAddrRegDataStg[SEQDCACHE_LSU_READ_PORT_NUM];
    logic dcReadReqReg[SEQDCACHE_LSU_READ_PORT_NUM];
    logic lsuCacheGrtReg[SEQDCACHE_LSU_PORT_NUM];
    logic dcReadUncachableReg[SEQDCACHE_LSU_READ_PORT_NUM];
    ActiveListIndexPath dcReadActiveListPtrReg[SEQDCACHE_LSU_READ_PORT_NUM];

    logic dcWriteReqReg;
    PhyAddrPath dcWriteAddrReg;
    logic dcWriteUncachableReg;

    logic lsuLoadHasAllocatedMSHR[SEQDCACHE_LSU_READ_PORT_NUM];
    SeqDcache_MSHR_IndexPath lsuLoadMSHRID[SEQDCACHE_LSU_READ_PORT_NUM];
    logic lsuStoreHasAllocatedMSHR[SEQDCACHE_LSU_WRITE_PORT_NUM];
    SeqDcache_MSHR_IndexPath lsuStoreMSHRID[SEQDCACHE_LSU_WRITE_PORT_NUM];

    logic lsuMSHRAddrHit[SEQDCACHE_LSU_READ_PORT_NUM];
    SeqDcache_MSHR_IndexPath lsuMSHRAddrHitMSHRID[SEQDCACHE_LSU_READ_PORT_NUM];
    logic lsuMSHRReadHit[SEQDCACHE_LSU_READ_PORT_NUM];
    SeqDcacheLinePath lsuMSHRReadData[SEQDCACHE_LSU_READ_PORT_NUM];

    logic lsuMakeMSHRCanBeInvalidDirect[SEQDCACHE_MSHR_NUM];

`ifndef RSD_SYNTHESIS
    `ifndef RSD_VIVADO_SIMULATION
        initial begin
            for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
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
            for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
                dcReadReqReg[i] <= FALSE;
            end
            for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
                lsuCacheGrtReg[i] <= FALSE;
            end
            dcWriteReqReg <= '0;
        end
        else begin
            lsuCacheGrtReg <= port.lsuCacheGrt;

            for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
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
        $bits(LSQ_BlockDataPath) <= $bits(SeqDcacheLinePath),
        "The width of a SeqDcache line must be same or greater than that of an LSQ block."
    );

    always_comb begin
        // Load request (address stage)
        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            port.lsuCacheReq[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)] = lsu.dcReadReq[i];
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].tagWE = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].entryIn = '0;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].tagDataIn = SeqDcache_ToTagFromFullAddr(lsu.dcReadAddr[i]);
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].tagValidIn = TRUE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].dataDataIn = '0;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].dataByteWE = '0;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].dataWE = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].dataWE_OnTagHit = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].dataDirtyIn = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].evictEntry = '0;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].isVictimEviction = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)].isFlushReq = FALSE;
        end

        // Hit detection (use search controller results)
        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            hit[i] = FALSE;
            if (port.searchHit[i] && port.searchComplete[i] && lsuCacheGrtReg[(i+SEQDCACHE_LSU_READ_PORT_BEGIN)]) begin
                hit[i] = TRUE;
            end
        end

        // Data output
        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.dcReadData[i] = port.lsuMuxDataOut[i].dataDataOut;
            lsu.dcReadHit[i] = hit[i];
        end

        // Store request
        for (int i = 0; i < SEQDCACHE_LSU_WRITE_PORT_NUM; i++) begin
            storedLineData = lsu.dcWriteData;
            storedLineByteWE = lsu.dcWriteByteWE;

            port.lsuCacheReq[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)] = lsu.dcWriteReq;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].tagWE = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].entryIn = '0;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].tagDataIn = SeqDcache_ToTagFromFullAddr(lsu.dcWriteAddr);
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].tagValidIn = TRUE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].dataDataIn = storedLineData;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].dataByteWE = storedLineByteWE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].dataWE = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].dataWE_OnTagHit = TRUE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].dataDirtyIn = TRUE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].evictEntry = '0;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].isVictimEviction = FALSE;
            port.lsuMuxIn[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)].isFlushReq = FALSE;

            lsu.dcWriteReqAck = port.lsuCacheGrt[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)];
        end

        // Store hit detection
        for (int i = 0; i < SEQDCACHE_LSU_WRITE_PORT_NUM; i++) begin
            hit[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)] = FALSE;
            if (port.searchHit[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)] &&
                port.searchComplete[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)] &&
                lsuCacheGrtReg[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)]
            ) begin
                hit[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)] = TRUE;
            end
            lsu.dcWriteHit = hit[(i+SEQDCACHE_LSU_WRITE_PORT_BEGIN)];
        end
    end

    always_comb begin
        port.storedLineData = storedLineData;
        port.storedLineByteWE = storedLineByteWE;
    end

    // Miss request handling
    logic mshrConflict[SEQDCACHE_LSU_PORT_NUM];
    logic portInitMSHR[SEQDCACHE_MSHR_NUM];
    PhyAddrPath portInitMSHR_Addr[SEQDCACHE_MSHR_NUM];
    ActiveListIndexPath portInitMSHR_ActiveListPtr[SEQDCACHE_MSHR_NUM];
    logic portIsAllocatedByStore[SEQDCACHE_MSHR_NUM];
    logic portIsUncachable[SEQDCACHE_MSHR_NUM];

    always_comb begin
        // Miss detection
        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            missReq[i] =
                !hit[i] &&
                port.searchComplete[i] &&
                port.searchPhase[i] != SEQDCACHE_SEARCH_CONFLICT &&
                dcReadReqReg[i] &&
                lsuCacheGrtReg[i];
            missAddr[i] = dcReadAddrRegTagStg[i];
            missIsUncachable[i] = dcReadUncachableReg[i];
            missActiveListPtr[i] = dcReadActiveListPtrReg[i];
        end

        for (int i = SEQDCACHE_LSU_WRITE_PORT_BEGIN; i < SEQDCACHE_LSU_WRITE_PORT_NUM + SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            missReq[i] = !hit[i] &&
                         port.searchComplete[i] &&
                         port.searchPhase[i] != SEQDCACHE_SEARCH_CONFLICT &&
                         dcWriteReqReg &&
                         lsuCacheGrtReg[i];
            missAddr[i] = dcWriteAddrReg;
            missIsUncachable[i] = dcWriteUncachableReg;
            missActiveListPtr[i] = '0;
        end

        // MSHR allocation
        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            lsuLoadHasAllocatedMSHR[i] = FALSE;
            lsuLoadMSHRID[i] = '0;
        end

        for (int i = 0; i < SEQDCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsuStoreHasAllocatedMSHR[i] = FALSE;
            lsuStoreMSHRID[i] = '0;
        end

        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            lsuMSHRAddrHit[i] = port.lsuMuxTagOut[i].mshrAddrHit;
            lsuMSHRAddrHitMSHRID[i] = port.lsuMuxTagOut[i].mshrAddrHitMSHRID;
            lsuMSHRReadHit[i] = port.lsuMuxTagOut[i].mshrReadHit;
            lsuMSHRReadData[i] = port.lsuMuxTagOut[i].mshrReadData;
        end

        for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
            mshrConflict[i] = port.lsuMuxTagOut[i].mshrConflict ||
                              (port.searchPhase[i] == SEQDCACHE_SEARCH_CONFLICT);
        end

        // Check address conflict in missed accesses
        for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
            for (int m = 0; m < i; m++) begin
                if (missReq[m] &&
                    SeqDcache_ToTagFromFullAddr(missAddr[i]) == SeqDcache_ToTagFromFullAddr(missAddr[m])
                ) begin
                    mshrConflict[i] = TRUE;
                end
            end
        end

        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            portInitMSHR[i] = FALSE;
            portInitMSHR_Addr[i] = '0;
            portInitMSHR_ActiveListPtr[i] = '0;
            portIsAllocatedByStore[i] = FALSE;
            portIsUncachable[i] = FALSE;
        end

        for (int i = 0; i < SEQDCACHE_LSU_PORT_NUM; i++) begin
            if (!missReq[i] || mshrConflict[i]) begin
                continue;
            end

            for (int m = 0; m < SEQDCACHE_MSHR_NUM; m++) begin
                if (!port.mshrValid[m] && !portInitMSHR[m]) begin
                    portInitMSHR[m] = TRUE;
                    portInitMSHR_Addr[m] = missAddr[i];
                    portInitMSHR_ActiveListPtr[m] = missActiveListPtr[i];
                    portIsUncachable[m] = missIsUncachable[i];
                    if (i < SEQDCACHE_LSU_READ_PORT_NUM) begin
                        lsuLoadHasAllocatedMSHR[i] = TRUE;
                        lsuLoadMSHRID[i] = m;
                    end
                    else begin
                        lsuStoreHasAllocatedMSHR[i-SEQDCACHE_LSU_READ_PORT_NUM] = TRUE;
                        lsuStoreMSHRID[i-SEQDCACHE_LSU_READ_PORT_NUM] = m;
                        portIsAllocatedByStore[m] = TRUE;
                    end
                    break;
                end
            end
        end

        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            port.initMSHR[i] = portInitMSHR[i];
            port.initMSHR_Addr[i] = portInitMSHR_Addr[i];
            port.initMSHR_ActiveListPtr[i] = portInitMSHR_ActiveListPtr[i];
            port.isAllocatedByStore[i] = portIsAllocatedByStore[i];
            port.isUncachable[i] = portIsUncachable[i];
        end

        port.lsuCacheGrtReg = lsuCacheGrtReg;

        // Output control signals
        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.dcReadBusy[i] = mshrConflict[i];
        end
        lsu.dcWriteBusy = mshrConflict[SEQDCACHE_LSU_WRITE_PORT_BEGIN];

        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.mshrAddrHit[i] = lsuMSHRAddrHit[i];
            lsu.mshrAddrHitMSHRID[i] = lsuMSHRAddrHitMSHRID[i];
            lsu.mshrReadHit[i] = lsuMSHRReadHit[i];
            lsu.mshrReadData[i] = lsuMSHRReadData[i];
        end

        for (int i = 0; i < SEQDCACHE_LSU_READ_PORT_NUM; i++) begin
            lsu.loadHasAllocatedMSHR[i] = lsuLoadHasAllocatedMSHR[i];
            lsu.loadMSHRID[i] = lsuLoadMSHRID[i];
        end

        for (int i = 0; i < SEQDCACHE_LSU_WRITE_PORT_NUM; i++) begin
            lsu.storeHasAllocatedMSHR[i] = lsuStoreHasAllocatedMSHR[i];
            lsu.storeMSHRID[i] = lsuStoreMSHRID[i];
        end
    end

    always_comb begin
        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            lsuMakeMSHRCanBeInvalidDirect[i] = lsu.makeMSHRCanBeInvalidDirect[i];
        end
        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            port.mshrCanBeInvalidDirect[i] = lsuMakeMSHRCanBeInvalidDirect[i];
        end
    end

    // Memory interface
    always_comb begin
        cacheSystem.dcMemAccessReq.valid = port.memValid;
        cacheSystem.dcMemAccessReq.we = port.memWE;
        cacheSystem.dcMemAccessReq.addr = port.memAddr;
        cacheSystem.dcMemAccessReq.data = port.memData;

        for (int i = 0; i < SEQDCACHE_MSHR_NUM; i++) begin
            lsu.mshrPhase[i] = port.mshrPhase[i];
            lsu.mshrValid[i] = port.mshrValid[i];
        end

        port.memReqAck = cacheSystem.dcMemAccessReqAck.ack;
        port.memSerial = cacheSystem.dcMemAccessReqAck.serial;
        port.memAccessResult = cacheSystem.dcMemAccessResult;
        port.memWSerial = cacheSystem.dcMemAccessReqAck.wserial;
        port.memAccessResponse = cacheSystem.dcMemAccessResponse;
    end

    // Cache flush interface
    always_comb begin
        cacheSystem.dcFlushReqAck = port.dcFlushReqAck;
        cacheSystem.dcFlushComplete = port.dcFlushComplete;
        port.dcFlushReq = cacheSystem.dcFlushReq;
        port.flushComplete = cacheSystem.flushComplete;
    end

endmodule : SeqDcache

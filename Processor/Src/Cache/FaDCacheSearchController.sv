// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// FaDCache Search Controller
//
// Handles sequential row-by-row search through the fully-associative cache.
// Features:
// - Iterates through all rows (DCACHE_INDEX_NUM) sequentially
// - Compares all ways in parallel within each row
// - Tracks first hit found and first invalid slot found
// - 2-cycle latency per row (read cycle + compare cycle)
//

`include "BasicMacros.sv"

import BasicTypes::*;
import CacheSystemTypes::*;
import FaCacheTypes::*;
import MemoryMapTypes::*;

module FaDCacheSearchController(
    FaDCacheIF.SearchController port
);

    // ═══════════════════════════════════════════════════════════════════════
    // State Machine
    // ═══════════════════════════════════════════════════════════════════════
    typedef enum logic [1:0] {
        SEARCH_IDLE,        // Waiting for search request
        SEARCH_READ_ROW,    // Issue array read for current row
        SEARCH_CHECK_ROW    // Compare tags from array read
    } SearchState;

    SearchState state, nextState;

    // ═══════════════════════════════════════════════════════════════════════
    // Internal Registers
    // ═══════════════════════════════════════════════════════════════════════
    FaDCacheRowPath currentRow, nextRow;
    FaDCacheTagPath targetTag, nextTargetTag;

    // Search results (registered)
    logic regFoundHit, nextFoundHit;
    FaDCacheRowPath regHitRow, nextHitRow;
    DCacheWayPath regHitWay, nextHitWay;

    logic regFoundInvalid, nextFoundInvalid;
    FaDCacheRowPath regFirstInvalidRow, nextFirstInvalidRow;
    DCacheWayPath regFirstInvalidWay, nextFirstInvalidWay;

    // Completion signal (1-cycle pulse)
    logic regSearchComplete;

    // ═══════════════════════════════════════════════════════════════════════
    // Combinational Hit Detection
    // ═══════════════════════════════════════════════════════════════════════
    logic rowHasHit;
    DCacheWayPath rowHitWay;
    logic rowHasInvalid;
    DCacheWayPath rowFirstInvalidWay;

    always_comb begin
        rowHasHit = FALSE;
        rowHitWay = '0;
        rowHasInvalid = FALSE;
        rowFirstInvalidWay = '0;

        // Check all ways in parallel within current row
        for (int way = 0; way < DCACHE_WAY_NUM; way++) begin
            // Check for tag hit
            if (port.arrayTagOut[way].valid &&
                port.arrayTagOut[way].tag == targetTag) begin
                rowHasHit = TRUE;
                rowHitWay = way[DCacheWayPath'(0) +: $bits(DCacheWayPath)];
            end

            // Check for first invalid slot (only if we haven't found one yet)
            if (!port.arrayTagOut[way].valid && !rowHasInvalid && !regFoundInvalid) begin
                rowHasInvalid = TRUE;
                rowFirstInvalidWay = way[DCacheWayPath'(0) +: $bits(DCacheWayPath)];
            end
        end
    end

    // ═══════════════════════════════════════════════════════════════════════
    // State Machine Sequential Logic
    // ═══════════════════════════════════════════════════════════════════════
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            state <= SEARCH_IDLE;
            currentRow <= '0;
            targetTag <= '0;
            regFoundHit <= FALSE;
            regHitRow <= '0;
            regHitWay <= '0;
            regFoundInvalid <= FALSE;
            regFirstInvalidRow <= '0;
            regFirstInvalidWay <= '0;
            regSearchComplete <= FALSE;
        end
        else begin
            state <= nextState;
            currentRow <= nextRow;
            targetTag <= nextTargetTag;
            regFoundHit <= nextFoundHit;
            regHitRow <= nextHitRow;
            regHitWay <= nextHitWay;
            regFoundInvalid <= nextFoundInvalid;
            regFirstInvalidRow <= nextFirstInvalidRow;
            regFirstInvalidWay <= nextFirstInvalidWay;
            // searchComplete is a 1-cycle pulse
            regSearchComplete <= (nextState == SEARCH_IDLE && state == SEARCH_CHECK_ROW);
        end
    end

    // ═══════════════════════════════════════════════════════════════════════
    // State Machine Combinational Logic
    // ═══════════════════════════════════════════════════════════════════════
    always_comb begin
        // Default: hold current values
        nextState = state;
        nextRow = currentRow;
        nextTargetTag = targetTag;
        nextFoundHit = regFoundHit;
        nextHitRow = regHitRow;
        nextHitWay = regHitWay;
        nextFoundInvalid = regFoundInvalid;
        nextFirstInvalidRow = regFirstInvalidRow;
        nextFirstInvalidWay = regFirstInvalidWay;

        case (state)
            SEARCH_IDLE: begin
                if (port.searchStart) begin
                    // Initialize search
                    nextState = SEARCH_READ_ROW;
                    nextRow = '0;  // Start from row 0
                    nextTargetTag = ToFaTag(port.searchAddr);
                    // Clear previous results
                    nextFoundHit = FALSE;
                    nextHitRow = '0;
                    nextHitWay = '0;
                    nextFoundInvalid = FALSE;
                    nextFirstInvalidRow = '0;
                    nextFirstInvalidWay = '0;
                end
            end

            SEARCH_READ_ROW: begin
                // Array read is being issued this cycle (using currentRow)
                // Wait one cycle for array read latency
                nextState = SEARCH_CHECK_ROW;
            end

            SEARCH_CHECK_ROW: begin
                // Array data is now valid, check for hit

                // Record hit if found
                if (rowHasHit) begin
                    nextFoundHit = TRUE;
                    nextHitRow = currentRow;
                    nextHitWay = rowHitWay;
                end

                // Record first invalid slot if found
                if (rowHasInvalid && !regFoundInvalid) begin
                    nextFoundInvalid = TRUE;
                    nextFirstInvalidRow = currentRow;
                    nextFirstInvalidWay = rowFirstInvalidWay;
                end

                // Decide next action
                if (rowHasHit) begin
                    // Hit found - search complete
                    nextState = SEARCH_IDLE;
                end
                else if (currentRow == FaDCacheRowPath'(DCACHE_INDEX_NUM - 1)) begin
                    // Last row checked - search complete (miss)
                    nextState = SEARCH_IDLE;
                end
                else begin
                    // Continue to next row
                    nextRow = currentRow + 1;
                    nextState = SEARCH_READ_ROW;
                end
            end

            default: begin
                nextState = SEARCH_IDLE;
            end
        endcase
    end

    // ═══════════════════════════════════════════════════════════════════════
    // Output Assignments
    // ═══════════════════════════════════════════════════════════════════════

    // Search results (valid after searchComplete)
    assign port.searchComplete = regSearchComplete;
    assign port.searchHit = regFoundHit;
    assign port.searchHitRow = regHitRow;
    assign port.searchHitWay = regHitWay;
    assign port.searchFoundInvalid = regFoundInvalid;
    assign port.searchFirstInvalidRow = regFirstInvalidRow;
    assign port.searchFirstInvalidWay = regFirstInvalidWay;

    // Busy signal
    assign port.searchBusy = (state != SEARCH_IDLE);

    // Array index for Top module to mux
    assign port.searchArrayIndex = currentRow;

endmodule : FaDCacheSearchController

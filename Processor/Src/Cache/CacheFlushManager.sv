// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Cache flush management unit
//

`include "BasicMacros.sv"

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
import MemoryMapTypes::*;
import LoadStoreUnitTypes::*;

module CacheFlushManager(
    CacheFlushManagerIF.CacheFlushManager port,
    CacheSystemIF.CacheFlushManager cacheSystem
);

    typedef enum logic[1:0]
    {
        PHASE_FREE          = 0,  // This unit is free
        PHASE_SEND_REQUEST  = 1,  // This unit sends flush requests to caches
        PHASE_PROCESSING    = 2,  // This unit is waiting for completion signals from caches
        PHASE_WAITING       = 3   // Wait for issuing ifence from replayqueue
    } CacheFlushPhase;

    // CacheFlushManager <-> ICache, DCache
    logic icFlushReq, dcFlushReq;

    CacheFlushPhase regPhase, nextPhase;
    logic regIcFlushComplete, nextIcFlushComplete;
    logic regDcFlushComplete, nextDcFlushComplete;
    logic regTriggeredByFenceI, nextTriggeredByFenceI;

    // CacheFlushManager <-> MemExecStage, ReplayQueue
    logic cacheFlushComplete;

    always_ff @( posedge port.clk ) begin
        if ( port.rst ) begin
            regPhase <= PHASE_FREE;
        end
        else begin
            regPhase <= nextPhase;
        end
    end

    always_comb begin
        nextPhase = regPhase;
        nextIcFlushComplete = regIcFlushComplete;
        nextDcFlushComplete = regDcFlushComplete;
        nextTriggeredByFenceI = regTriggeredByFenceI;

        // to ICache, DCache
        icFlushReq = FALSE;
        dcFlushReq = FALSE;

        // to MemExecStage, ReplayQUeue
        cacheFlushComplete = FALSE;

        case (regPhase)
        default: begin
            nextPhase = PHASE_FREE;
        end
        PHASE_FREE: begin
            if (port.cacheFlushReq) begin
                nextPhase = PHASE_SEND_REQUEST;
                nextTriggeredByFenceI = TRUE;
            end
            else if (cacheSystem.dcacheModeMismatch) begin
                // Level-based in the HYB build: stays asserted while the
                // switch FSM waits, so a mode change landing while this
                // manager is busy (e.g. a FENCE.I flush) is not lost.
                nextPhase = PHASE_SEND_REQUEST;
                nextTriggeredByFenceI = FALSE;
            end
        end
        PHASE_SEND_REQUEST: begin
            // A FENCE.I flushes BOTH caches (instruction-cache coherence).
            // A DCache SA<->FA mode switch flushes only the DCache: the
            // ICache is unaffected by the DCache's mode, so flushing it
            // (256 sets) and re-warming the I-side on every switch is pure
            // waste. regTriggeredByFenceI selects; for a mode switch the
            // ICache is neither requested nor waited on (its completion is
            // pre-marked done below).
            if ((!regTriggeredByFenceI || cacheSystem.icFlushReqAck) &&
                cacheSystem.dcFlushReqAck) begin
                icFlushReq = regTriggeredByFenceI;
                dcFlushReq = TRUE;
                nextIcFlushComplete = !regTriggeredByFenceI;
                nextDcFlushComplete = FALSE;
                nextPhase = PHASE_PROCESSING;
            end
        end
        PHASE_PROCESSING: begin
            if (cacheSystem.icFlushComplete) begin
                nextIcFlushComplete = TRUE;
            end
            if (cacheSystem.dcFlushComplete) begin
                nextDcFlushComplete = TRUE;
            end

            if ((nextIcFlushComplete || regIcFlushComplete) &&
                (nextDcFlushComplete || regDcFlushComplete)) begin
                nextPhase = PHASE_WAITING;
            end
        end
        PHASE_WAITING: begin
            cacheFlushComplete = TRUE;
            if (regTriggeredByFenceI) begin
                // FENCE.I: stay until the FENCE.I re-issues from replay queue
                if (port.cacheFlushReq) begin
                    nextPhase = PHASE_FREE;
                end
            end
            else begin
                // CSR-triggered mode change: no FENCE.I, return immediately
                nextPhase = PHASE_FREE;
            end
        end
        endcase

        // to ICache, DCache
        cacheSystem.icFlushReq = icFlushReq;
        cacheSystem.dcFlushReq = dcFlushReq;
        cacheSystem.flushComplete = cacheFlushComplete;
        // Flush kind for the DCache walker (FULL vs mode-switch).
        cacheSystem.dcFlushIsFenceI = regTriggeredByFenceI;

        // to ReplayQueue: ANY completion (also the retry kick that
        // releases a fence parked behind a foreign flush — see the IF).
        port.cacheFlushComplete = cacheFlushComplete;
        // to MemExecStage — kind-aware: a FENCE.I may only complete on a
        // FENCE.I-triggered flush; completing on a mode-switch flush
        // would consume a switch walk as if it were the FULL walk
        // (HybDCache_TwoRegion_Design.md §5.2).
        port.fenceFlushComplete = cacheFlushComplete && regTriggeredByFenceI;
    end

    // Cache flush state
    always_ff @( posedge port.clk ) begin
        if ( port.rst ) begin
            regIcFlushComplete <= FALSE;
            regDcFlushComplete <= FALSE;
            regTriggeredByFenceI <= FALSE;
        end
        else begin
            regIcFlushComplete <= nextIcFlushComplete;
            regDcFlushComplete <= nextDcFlushComplete;
            regTriggeredByFenceI <= nextTriggeredByFenceI;
        end
    end


endmodule : CacheFlushManager
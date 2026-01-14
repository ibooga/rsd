// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// FaDCache Controller
//
// Manages cache flush phases for the fully-associative data cache.
// Follows the same DCachePhase progression as the standard DCache:
//   DCACHE_PHASE_NORMAL → DCACHE_PHASE_FLUSH_PROCESSING → DCACHE_PHASE_FLUSH_COMPLETE
//
// Key difference from DCache:
// - Single MSHR (no iteration over MSHR array)
// - Must also check searchBusy before allowing flush
//

`include "BasicMacros.sv"

import BasicTypes::*;
import CacheSystemTypes::*;
import FaCacheTypes::*;

module FaDCacheController(
    FaDCacheIF.Controller port,
    input logic dcFlushReq,             // External flush request
    output logic dcFlushReqAck,         // Acknowledge flush can begin
    output logic dcFlushComplete        // Signal flush is complete
);

    // ═══════════════════════════════════════════════════════════════════════
    // State
    // ═══════════════════════════════════════════════════════════════════════
    DCachePhase regPhase, nextPhase;

    // ═══════════════════════════════════════════════════════════════════════
    // Sequential Logic
    // ═══════════════════════════════════════════════════════════════════════
    always_ff @(posedge port.clk) begin
        if (port.rst) begin
            regPhase <= DCACHE_PHASE_NORMAL;
        end
        else begin
            regPhase <= nextPhase;
        end
    end

    // ═══════════════════════════════════════════════════════════════════════
    // Combinational Logic
    // ═══════════════════════════════════════════════════════════════════════
    always_comb begin
        nextPhase = regPhase;
        dcFlushReqAck = FALSE;
        dcFlushComplete = FALSE;
        port.dcFlushing = FALSE;

        case (regPhase)
            DCACHE_PHASE_NORMAL: begin
                // Can enter flush phase when:
                // 1. MSHR is idle (no pending miss handling)
                // 2. No search in progress
                // Unlike DCache with multiple MSHRs, we just check our single MSHR
                dcFlushReqAck = (port.mshrPhase == MSHR_PHASE_INVALID) &&
                                !port.mshrValid &&
                                !port.searchBusy;

                if (dcFlushReq && dcFlushReqAck) begin
                    nextPhase = DCACHE_PHASE_FLUSH_PROCESSING;
                end
            end

            DCACHE_PHASE_FLUSH_PROCESSING: begin
                port.dcFlushing = TRUE;

                // Wait for MissHandler to complete flush processing
                // In FA cache, this means scanning all rows to write back dirty lines
                if (port.mshrFlushComplete) begin
                    nextPhase = DCACHE_PHASE_FLUSH_COMPLETE;
                end
            end

            DCACHE_PHASE_FLUSH_COMPLETE: begin
                dcFlushComplete = TRUE;

                // Wait for external acknowledgment that flush is done
                if (port.flushComplete) begin
                    nextPhase = DCACHE_PHASE_NORMAL;
                end
            end

            default: begin
                nextPhase = DCACHE_PHASE_NORMAL;
            end
        endcase
    end

endmodule : FaDCacheController

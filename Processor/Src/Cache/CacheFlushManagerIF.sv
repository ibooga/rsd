

// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// The interface of a cache flush management unit.
//


import BasicTypes::*;
import MemoryMapTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
import LoadStoreUnitTypes::*;
import MemoryMapTypes::*;

interface CacheFlushManagerIF( input logic clk, rst );

    // CacheFlushManagement
    logic cacheFlushReq;
    // Any flush completed (regardless of trigger). The ReplayQueue uses
    // this to RELEASE a parked FENCE.I — a foreign (mode-switch) flush's
    // completion acts as a retry kick: the released fence re-executes,
    // finds fenceFlushComplete still false, and re-requests its own
    // flush. Without this release path a fence arriving while a switch
    // flush is in flight parks forever.
    logic cacheFlushComplete;
    // A FENCE.I-triggered flush completed. Only THIS may complete the
    // fence (kind-aware completion, HybDCache_TwoRegion_Design.md §5.2):
    // completing on a mode-switch flush would let the fence consume a
    // partial (TO_SA) or keep-valid (TO_FA) walk as if it were FULL.
    logic fenceFlushComplete;

    modport CacheFlushManager(
    input
        clk,
        rst,
        cacheFlushReq,
    output
        cacheFlushComplete,
        fenceFlushComplete
    );

    modport MemoryExecutionStage(
    input
        fenceFlushComplete,
    output
        cacheFlushReq
    );

    modport ReplayQueue(
    input
        cacheFlushComplete
    );

endinterface : CacheFlushManagerIF

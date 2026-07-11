// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// --- MemoryIF
//

import BasicTypes::*;
import CacheSystemTypes::*;

interface CacheSystemIF( input logic clk, rst );
    
    // ICache
    MemReadAccessReq icMemAccessReq;
    MemAccessReqAck icMemAccessReqAck;
    MemAccessResult icMemAccessResult;
    
    // DCache
    MemAccessReq dcMemAccessReq;
    MemAccessReqAck dcMemAccessReqAck;
    MemAccessResult dcMemAccessResult;
    MemAccessResponse dcMemAccessResponse;

    // CacheFlushManager
    logic icFlushReqAck;
    logic icFlushComplete;
    logic icFlushReq;
    logic dcFlushReqAck;
    logic dcFlushComplete;
    logic dcFlushReq;
    logic flushComplete;
    // TRUE while the in-flight flush was triggered by FENCE.I (as opposed
    // to a mode switch); the DCache derives its flush kind from this
    // (HybDCache_TwoRegion_Design.md §5.2).
    logic dcFlushIsFenceI;

    // Cache mode control from CSR
    logic dcacheFA_Mode;
    logic dcacheFA_ModeChanged;
    // Flush trigger for mode switches, driven by the DCache. Level-based
    // in the HYB build (activeFA != dcacheFA_Mode, masked once a switch
    // is underway) so a CSR write landing mid-switch is not silently
    // lost; edge-based passthrough elsewhere
    // (notes/HybDCache_TwoRegion_Design.md §4.2.4).
    logic dcacheModeMismatch;


    modport ICache(
    input
        clk,
        rst,
        icMemAccessResult,
        icMemAccessReqAck,
        icFlushReq,
        flushComplete,
    output
        icMemAccessReq,
        icFlushReqAck,
        icFlushComplete
    );
    
    modport DCache(
    input
        clk,
        rst,
        dcMemAccessResult,
        dcMemAccessReqAck,
        dcMemAccessResponse,
        dcFlushReq,
        flushComplete,
        dcacheFA_Mode,
        dcacheFA_ModeChanged,
        dcFlushIsFenceI,
    output
        dcMemAccessReq,
        dcFlushReqAck,
        dcFlushComplete,
        dcacheModeMismatch
    );

    modport MemoryAccessController(
    input
        clk,
        rst,
        icMemAccessReq,
        dcMemAccessReq,
    output
        icMemAccessResult,
        dcMemAccessResult,
        icMemAccessReqAck,
        dcMemAccessReqAck,
        dcMemAccessResponse
    );

    modport CacheFlushManager(
    input
        icFlushReqAck,
        icFlushComplete,
        dcFlushReqAck,
        dcFlushComplete,
        dcacheModeMismatch,
    output
        icFlushReq,
        dcFlushReq,
        flushComplete,
        dcFlushIsFenceI
    );
    
endinterface : CacheSystemIF


// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// Internal Interface for Fully Associative Data Cache submodules
//
// This interface defines the signals between FaDCache submodules:
// - FaDCacheSearchController: Sequential row search FSM
// - FaDCacheMissHandler: Single MSHR lifecycle management
// - FaDCacheController: Flush phase management
// - FaDCacheArray: Tag/Data/Dirty storage
//

import BasicTypes::*;
import CacheSystemTypes::*;
import FaCacheTypes::*;
import MemoryMapTypes::*;
import ActiveListIndexTypes::*;

interface FaDCacheIF(
    input logic clk,
    input logic rst,
    input logic rstStart
);

    // ═══════════════════════════════════════════════════════════════════════
    // CONSTANTS
    // ═══════════════════════════════════════════════════════════════════════
    // Total cache lines for global eviction pointer
    localparam TOTAL_LINES = DCACHE_INDEX_NUM * DCACHE_WAY_NUM;
    localparam TOTAL_LINES_BITS = (TOTAL_LINES > 1) ? $clog2(TOTAL_LINES) : 1;

    // ═══════════════════════════════════════════════════════════════════════
    // ARRAY CONTROL SIGNALS
    // ═══════════════════════════════════════════════════════════════════════
    // Array addressing - muxed between SearchController, MissHandler, and Flush
    FaDCacheRowPath arrayIndex;

    // Array write controls (active only from MissHandler or Flush)
    logic arrayWE [DCACHE_WAY_NUM];
    FaDCacheTagValidPath arrayTagIn [DCACHE_WAY_NUM];
    DCacheLinePath arrayDataIn [DCACHE_WAY_NUM];
    logic [DCACHE_LINE_BYTE_NUM-1:0] arrayByteWE [DCACHE_WAY_NUM];
    logic arrayDirtyIn [DCACHE_WAY_NUM];

    // Array read outputs (from Array to SearchController/MissHandler)
    FaDCacheTagValidPath arrayTagOut [DCACHE_WAY_NUM];
    DCacheLinePath arrayDataOut [DCACHE_WAY_NUM];
    logic arrayDirtyOut [DCACHE_WAY_NUM];

    // ═══════════════════════════════════════════════════════════════════════
    // SEARCH CONTROLLER SIGNALS
    // ═══════════════════════════════════════════════════════════════════════
    // Commands from Top module
    logic searchStart;                          // Trigger a new search
    PhyAddrPath searchAddr;                     // Address to search for
    logic searchIsStore;                        // TRUE if search is for a store

    // Results from SearchController
    logic searchComplete;                       // Search finished (hit or miss)
    logic searchHit;                            // TRUE if tag matched
    FaDCacheRowPath searchHitRow;               // Row where hit was found
    DCacheWayPath searchHitWay;                 // Way where hit was found
    logic searchFoundInvalid;                   // TRUE if an invalid slot was found
    FaDCacheRowPath searchFirstInvalidRow;      // Row of first invalid slot
    DCacheWayPath searchFirstInvalidWay;        // Way of first invalid slot
    logic searchBusy;                           // TRUE while search in progress

    // SearchController's array index request
    FaDCacheRowPath searchArrayIndex;           // Row that SearchController wants to read

    // ═══════════════════════════════════════════════════════════════════════
    // MISS HANDLER SIGNALS
    // ═══════════════════════════════════════════════════════════════════════
    // MSHR allocation commands from Top module
    logic mshrAllocate;                         // Trigger MSHR allocation
    PhyAddrPath mshrAllocAddr;                  // Address for the miss/hit
    logic mshrAllocIsStore;                     // TRUE if allocating for store
    logic mshrAllocIsUncachable;                // TRUE if uncachable access
    ActiveListIndexPath mshrAllocActiveListPtr; // For flush detection
    logic mshrAllocIsHit;                       // TRUE if cache hit (skip miss handling)
    DCacheLinePath mshrAllocHitData;            // Data for cache hit (valid if mshrAllocIsHit)

    // MSHR status outputs
    logic mshrValid;                            // MSHR is allocated
    MSHR_Phase mshrPhase;                       // Current MSHR phase
    PhyAddrPath mshrAddr;                       // Address in MSHR
    DCacheLinePath mshrLine;                    // Data line in MSHR
    logic mshrIsStore;                          // TRUE if MSHR allocated by store
    logic mshrCanBeInvalid;                     // TRUE when MSHR can be deallocated
    ActiveListIndexPath mshrActiveListPtr;      // ActiveList ptr for flush detection

    // MSHR cleanup signal from LSU
    logic mshrMakeCanBeInvalid;                 // Signal from load completion

    // Eviction information
    FaDCacheRowPath victimRow;                  // Row selected for eviction
    DCacheWayPath victimWay;                    // Way selected for eviction

    // Global eviction pointer (from Top module)
    logic [TOTAL_LINES_BITS-1:0] globalEvictPtr;

    // MissHandler's array access request
    logic missHandlerArrayReq;                  // MissHandler wants array access
    FaDCacheRowPath missHandlerArrayIndex;      // Row that MissHandler wants
    logic missHandlerArrayWE [DCACHE_WAY_NUM];  // Write enables from MissHandler
    FaDCacheTagValidPath missHandlerTagIn [DCACHE_WAY_NUM];
    DCacheLinePath missHandlerDataIn [DCACHE_WAY_NUM];
    logic [DCACHE_LINE_BYTE_NUM-1:0] missHandlerByteWE [DCACHE_WAY_NUM];
    logic missHandlerDirtyIn [DCACHE_WAY_NUM];

    // ═══════════════════════════════════════════════════════════════════════
    // MEMORY INTERFACE SIGNALS (from MissHandler to CacheSystem)
    // ═══════════════════════════════════════════════════════════════════════
    logic memReqValid;                          // Memory request valid
    logic memReqWE;                             // Memory request is write
    PhyAddrPath memReqAddr;                     // Memory request address
    DCacheLinePath memReqData;                  // Memory write data

    // Memory response signals are passed through from CacheSystemIF

    // ═══════════════════════════════════════════════════════════════════════
    // FLUSH CONTROL SIGNALS
    // ═══════════════════════════════════════════════════════════════════════
    logic dcFlushing;                           // Cache is in flush mode
    logic flushComplete;                        // External flush complete signal
    logic mshrFlushComplete;                    // MissHandler flush complete

    // Flush scan state (for iterating through cache during flush)
    logic flushArrayReq;                        // Flush logic wants array access
    FaDCacheRowPath flushArrayIndex;            // Row for flush scan
    logic flushArrayWE [DCACHE_WAY_NUM];        // Write enables during flush
    FaDCacheTagValidPath flushTagIn [DCACHE_WAY_NUM];
    logic flushDirtyIn [DCACHE_WAY_NUM];

    // ═══════════════════════════════════════════════════════════════════════
    // HIT PROCESSING SIGNALS
    // ═══════════════════════════════════════════════════════════════════════
    // For store hits that need to update data in the cache
    logic hitProcessingReq;                     // Hit processing needs array access
    FaDCacheRowPath hitProcessingRow;           // Row for hit update
    DCacheWayPath hitProcessingWay;             // Way for hit update
    DCacheLinePath hitProcessingData;           // Data to write on hit
    logic [DCACHE_LINE_BYTE_NUM-1:0] hitProcessingByteWE;  // Byte enables

    // ═══════════════════════════════════════════════════════════════════════
    // MODPORTS
    // ═══════════════════════════════════════════════════════════════════════

    // SearchController modport - handles sequential row search
    modport SearchController(
        input  clk, rst,
               searchStart, searchAddr, searchIsStore,
               arrayTagOut,
        output searchComplete, searchHit, searchHitRow, searchHitWay,
               searchFoundInvalid, searchFirstInvalidRow, searchFirstInvalidWay,
               searchBusy, searchArrayIndex
    );

    // MissHandler modport - handles MSHR lifecycle and memory operations
    modport MissHandler(
        input  clk, rst,
               mshrAllocate, mshrAllocAddr, mshrAllocIsStore,
               mshrAllocIsUncachable, mshrAllocActiveListPtr,
               mshrAllocIsHit, mshrAllocHitData,
               mshrMakeCanBeInvalid,
               searchComplete, searchHit, searchHitRow, searchHitWay,
               searchFoundInvalid, searchFirstInvalidRow, searchFirstInvalidWay,
               globalEvictPtr,
               arrayTagOut, arrayDataOut, arrayDirtyOut,
               dcFlushing,
        output mshrValid, mshrPhase, mshrAddr, mshrLine, mshrIsStore, mshrCanBeInvalid,
               mshrActiveListPtr,
               victimRow, victimWay,
               missHandlerArrayReq, missHandlerArrayIndex, missHandlerArrayWE,
               missHandlerTagIn, missHandlerDataIn, missHandlerByteWE, missHandlerDirtyIn,
               memReqValid, memReqWE, memReqAddr, memReqData,
               mshrFlushComplete
    );

    // Controller modport - handles flush phases
    modport Controller(
        input  clk, rst,
               mshrPhase, mshrValid,
               searchBusy, mshrFlushComplete,
               flushComplete,
        output dcFlushing,
               flushArrayReq, flushArrayIndex, flushArrayWE, flushTagIn, flushDirtyIn
    );

    // Array modport - tag/data/dirty storage
    modport Array(
        input  clk, rst, rstStart,
               arrayIndex,
               arrayWE, arrayTagIn, arrayDataIn, arrayByteWE, arrayDirtyIn,
        output arrayTagOut, arrayDataOut, arrayDirtyOut
    );

    // Top module modport - coordinates all submodules
    modport Top(
        input  clk, rst, rstStart,
               // From SearchController
               searchComplete, searchHit, searchHitRow, searchHitWay,
               searchFoundInvalid, searchFirstInvalidRow, searchFirstInvalidWay,
               searchBusy, searchArrayIndex,
               // From MissHandler
               mshrValid, mshrPhase, mshrAddr, mshrLine, mshrIsStore, mshrCanBeInvalid,
               mshrActiveListPtr,
               victimRow, victimWay,
               missHandlerArrayReq, missHandlerArrayIndex, missHandlerArrayWE,
               missHandlerTagIn, missHandlerDataIn, missHandlerByteWE, missHandlerDirtyIn,
               memReqValid, memReqWE, memReqAddr, memReqData,
               mshrFlushComplete,
               // From Controller
               dcFlushing, flushArrayReq, flushArrayIndex, flushArrayWE,
               flushTagIn, flushDirtyIn,
               // From Array
               arrayTagOut, arrayDataOut, arrayDirtyOut,
        output // To SearchController
               searchStart, searchAddr, searchIsStore,
               // To MissHandler
               mshrAllocate, mshrAllocAddr, mshrAllocIsStore,
               mshrAllocIsUncachable, mshrAllocActiveListPtr,
               mshrAllocIsHit, mshrAllocHitData,
               mshrMakeCanBeInvalid,
               globalEvictPtr,
               // To Controller
               flushComplete,
               // To Array (muxed signals)
               arrayIndex, arrayWE, arrayTagIn, arrayDataIn, arrayByteWE, arrayDirtyIn,
               // Hit processing
               hitProcessingReq, hitProcessingRow, hitProcessingWay,
               hitProcessingData, hitProcessingByteWE
    );

endinterface

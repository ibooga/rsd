// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// Hybrid Data Cache Interface
// Superset of DCacheIF — supports both SA and FA controllers sharing the
// same physical arrays. Also serves the pure-FA build (RSD_USE_FA_DCACHE).
//

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
import MemoryMapTypes::*;
import ActiveListIndexTypes::*;

interface HybDCacheIF(
input
    logic clk,
    logic rst,
    logic rstStart
);
    // --- Active mode ---
    logic activeFA;  // 0 = SA mode, 1 = FA mode

    // --- Tag array (shared) ---
    logic           tagArrayWE[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   tagArrayWriteWay[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath tagArrayIndexIn[DCACHE_ARRAY_PORT_NUM];
    DCacheTagPath   tagArrayDataIn [DCACHE_ARRAY_PORT_NUM];
    logic           tagArrayValidIn[DCACHE_ARRAY_PORT_NUM];
    DCacheTagPath   tagArrayDataOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];
    logic           tagArrayValidOut[DCACHE_WAY_NUM][DCACHE_ARRAY_PORT_NUM];

    // --- Data array (shared) ---
    logic           dataArrayWE[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath dataArrayIndexIn[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayDataIn[DCACHE_ARRAY_PORT_NUM];
    DCacheLinePath  dataArrayDataOut[DCACHE_ARRAY_PORT_NUM];
    DCacheByteEnablePath dataArrayByteWE_In[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayWriteWay[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath   dataArrayReadWay[DCACHE_ARRAY_PORT_NUM];
    logic  dataArrayDoesReadEvictedWay[DCACHE_ARRAY_PORT_NUM];
    logic  dataArrayDirtyIn[DCACHE_ARRAY_PORT_NUM];
    logic  dataArrayDirtyOut[DCACHE_ARRAY_PORT_NUM];

    // --- Replacement (shared signals, but LRU logic is per-controller) ---
    logic           replArrayWE[DCACHE_ARRAY_PORT_NUM];
    DCacheIndexPath replArrayIndexIn[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath  replArrayDataIn[DCACHE_ARRAY_PORT_NUM];
    DCacheWayPath  replArrayDataOut[DCACHE_ARRAY_PORT_NUM];

    // --- Port arbiter input/output ---
    logic           lsuCacheReq[DCACHE_LSU_PORT_NUM];
    logic           lsuCacheGrt[DCACHE_LSU_PORT_NUM];
    DCachePortMultiplexerIn lsuMuxIn[DCACHE_LSU_PORT_NUM];
    DCachePortMultiplexerTagOut lsuMuxTagOut[DCACHE_LSU_PORT_NUM];
    DCachePortMultiplexerDataOut lsuMuxDataOut[DCACHE_LSU_PORT_NUM];

    // --- MSHR<>Array ---
    logic           mshrCacheReq[MSHR_NUM];
    // Set by the mux when another port wrote the same index during this
    // MSHR's victim/flush read window (tag read: ADDR->TAG edge; data
    // read: TAG->DATA edge). An SRAM macro returns undefined read data on
    // such a collision, so the miss handler must discard the capture and
    // re-issue the read.
    logic           mshrVictimReadCollided[MSHR_NUM];
    logic           mshrCacheGrt[MSHR_NUM];
    DCachePortMultiplexerIn mshrCacheMuxIn[MSHR_NUM];
    DCachePortMultiplexerTagOut mshrCacheMuxTagOut[MSHR_NUM];
    DCachePortMultiplexerDataOut mshrCacheMuxDataOut[MSHR_NUM];

    // --- Arbiter mux ---
    logic                   cacheArrayInGrant[DCACHE_ARRAY_PORT_NUM];
    DCacheMuxPortIndexPath  cacheArrayInSel[DCACHE_ARRAY_PORT_NUM];
    DCacheArrayPortIndex    cacheArrayOutSel[DCACHE_MUX_PORT_NUM];

    // --- FA search mechanism (FA controller only) ---
    logic pendingSearchActive[DCACHE_LSU_PORT_NUM];
    logic searchPortBusy[DCACHE_ARRAY_PORT_NUM];

    // --- FA global LRU eviction target ---
`ifdef RSD_HYB_DCACHE_COMPILE
    FaDCacheEntryPath globalLRU_EvictEntry;
    // FA victim reservation (B5): the miss handler reserves a victim at
    // MSHR allocation; the selector never proposes a reserved entry, so
    // concurrent misses get distinct victims (replaces the GENUINE-MISS
    // !mshrConflict serialization).
    logic             faVictimReserve[MSHR_NUM];
    FaDCacheEntryPath faVictimReserveEntry[MSHR_NUM];
    logic             faVictimRelease[MSHR_NUM];
`endif

    // --- FA performance counters ---
    DataPath realLoadHitCount;
    DataPath realLoadMissCount;
    DataPath realStoreHitCount;
    DataPath realStoreMissCount;
    DataPath uniqueLoadHitCount;
    DataPath uniqueLoadMissCount;
    DataPath uniqueStoreHitCount;
    DataPath uniqueStoreMissCount;

    // --- MSHR<>Memory ---
    logic mshrMemReq[MSHR_NUM];
    logic mshrMemGrt[MSHR_NUM];
    MemoryPortMultiplexerIn mshrMemMuxIn[MSHR_NUM];
    MemoryPortMultiplexerOut mshrMemMuxOut[MSHR_NUM];
    MSHR_IndexPath memInSel;

    // --- Memory ---
    PhyAddrPath memAddr;
    DCacheLinePath memData;
    logic memValid;
    logic memWE;
    logic memReqAck;
    MemAccessSerial memSerial;
    MemAccessResult memAccessResult;
    MemWriteSerial memWSerial;
    MemAccessResponse memAccessResponse;

    // --- Miss handler ---
    logic initMSHR[MSHR_NUM];
    PhyAddrPath initMSHR_Addr[MSHR_NUM];
    ActiveListIndexPath initMSHR_ActiveListPtr[MSHR_NUM];

    logic mshrValid[MSHR_NUM];
    PhyAddrPath mshrAddr[MSHR_NUM];

    MSHR_Phase mshrPhase[MSHR_NUM];
    DCacheLinePath mshrData[MSHR_NUM];

    logic mshrCanBeInvalidDirect[MSHR_NUM];
    logic isAllocatedByStore[MSHR_NUM];

    logic isUncachable[MSHR_NUM];

    VectorPath storedLineData;
    logic [DCACHE_LINE_BYTE_NUM-1:0] storedLineByteWE;

    // --- Controller ---
    logic lsuCacheGrtReg[DCACHE_LSU_PORT_NUM];
    logic dcFlushing;
    logic dcFlushReqAck;
    logic dcFlushComplete;
    logic dcFlushReq;
    logic flushComplete;
    logic mshrFlushComplete;
    // Flush kind for the walker (FULL / TO_FA / TO_SA), derived by the
    // top module from dcFlushIsFenceI and the switch direction.
    DCacheFlushKind flushKind;
    // In-flight victim locations (miss handler -> mux): from victim-data
    // capture until the fill overwrites the slot, the victim's array
    // location holds a still-tag-valid line whose WRITEBACK SNAPSHOT was
    // already taken. A store serving as a HIT on that location is
    // silently lost (write lands after the snapshot, slot then
    // overwritten). The FA serve path must suppress store serves there
    // (SA mode is shielded by the index-based mshrConflict).
    logic           mshrVictimLocked[MSHR_NUM];
    DCacheIndexPath mshrVictimRow[MSHR_NUM];
    DCacheWayPath   mshrVictimWay[MSHR_NUM];
    // Mode switch in its post-flush tail (dcFlushComplete seen, activeFA
    // not yet swapped): the arbiter keeps LSU requests blocked through
    // this window — under Phase-2 keep-valid semantics a store granted
    // here could tag-hit and dirty an already-walked region-N line,
    // which a later FA probe would discard without writeback
    // (HybDCache_TwoRegion_Design.md §5.2 switch-window closure).
    logic switchTailActive;

    // =========================================================================
    // Modports
    // =========================================================================

    // Shared controller (identical for SA and FA)
    modport HybDCacheController(
    input
        clk, rst,
        dcFlushReq, flushComplete,
        mshrPhase, lsuCacheReq, lsuCacheGrt, lsuCacheGrtReg, mshrFlushComplete,
    output
        dcFlushReqAck, dcFlushComplete, dcFlushing
    );

    // Shared array (tag, data, dirty — instantiated once)
    modport HybDCacheArray(
    input
        clk, rst, rstStart, activeFA,
        tagArrayWE, tagArrayWriteWay, tagArrayIndexIn, tagArrayDataIn, tagArrayValidIn,
        dataArrayDataIn, dataArrayIndexIn, dataArrayDirtyIn, dataArrayByteWE_In,
        dataArrayWE, dataArrayWriteWay, dataArrayReadWay, dataArrayDoesReadEvictedWay,
        replArrayWE, replArrayIndexIn, replArrayDataIn,
        initMSHR,
`ifdef RSD_HYB_DCACHE_COMPILE
        faVictimReserve, faVictimRelease,
`endif
    output
        tagArrayDataOut, tagArrayValidOut,
        dataArrayDataOut, dataArrayDirtyOut,
        replArrayDataOut
`ifdef RSD_HYB_DCACHE_COMPILE
        , globalLRU_EvictEntry
        , faVictimReserveEntry
`endif
    );

    // Combined arbiter (SA + FA logic, selects on activeFA)
    modport HybDCacheArbiter(
    input
        clk, rst,
        activeFA,
        lsuCacheReq, mshrCacheReq, dcFlushing, switchTailActive,
        pendingSearchActive, searchPortBusy,
        lsuMuxIn, mshrCacheMuxIn,   // for the same-index interlock
    output
        lsuCacheGrt, mshrCacheGrt,
        cacheArrayInSel, cacheArrayOutSel, cacheArrayInGrant
    );

    // Combined multiplexer (SA + FA logic with search FSM, selects on activeFA)
    modport HybDCacheMux(
    input
        clk, rst, rstStart, activeFA,
        mshrCacheMuxIn, lsuMuxIn, lsuCacheReq,
        tagArrayDataOut, tagArrayValidOut,
        dataArrayDataOut, replArrayDataOut,
        cacheArrayInSel, cacheArrayOutSel, cacheArrayInGrant,
        dataArrayDirtyOut,
        mshrAddr, mshrValid, mshrPhase, mshrData, mshrCacheReq,
        mshrVictimLocked, mshrVictimRow, mshrVictimWay,
    output
        mshrVictimReadCollided,
        mshrCacheMuxTagOut, mshrCacheMuxDataOut,
        lsuMuxTagOut, lsuMuxDataOut,
        tagArrayWE, tagArrayWriteWay, tagArrayIndexIn, tagArrayDataIn, tagArrayValidIn,
        dataArrayWE, dataArrayIndexIn, dataArrayDataIn, dataArrayDirtyIn,
        dataArrayByteWE_In, dataArrayWriteWay, dataArrayReadWay, dataArrayDoesReadEvictedWay,
        replArrayWE, replArrayIndexIn, replArrayDataIn,
        pendingSearchActive, searchPortBusy,
        realLoadHitCount, realLoadMissCount, realStoreHitCount, realStoreMissCount,
        uniqueLoadHitCount, uniqueLoadMissCount, uniqueStoreHitCount, uniqueStoreMissCount
    );

    // Shared memory arbiter + multiplexer
    modport HybDCacheMemoryReqPortArbiter(
    input
        mshrMemReq,
    output
        mshrMemGrt, memInSel, memValid
    );

    modport HybDCacheMemoryReqPortMultiplexer(
    input
        memReqAck, memSerial, memWSerial,
        mshrMemMuxIn, memInSel,
    output
        memAddr, memData, memWE, mshrMemMuxOut
    );

    // Combined miss handler (SA + FA logic, selects on activeFA)
    modport HybDCacheMissHandler(
    input
        clk, rst, activeFA,
        initMSHR, initMSHR_Addr, initMSHR_ActiveListPtr,
        mshrCacheGrt, mshrCacheMuxTagOut, mshrCacheMuxDataOut,
        mshrVictimReadCollided,
        mshrMemGrt, mshrMemMuxOut,
        memAccessResult, memAccessResponse,
        mshrCanBeInvalidDirect, isAllocatedByStore, isUncachable,
        storedLineData, storedLineByteWE,
        dcFlushing, flushKind,
`ifdef RSD_HYB_DCACHE_COMPILE
        globalLRU_EvictEntry, faVictimReserveEntry,
`endif
    output
`ifdef RSD_HYB_DCACHE_COMPILE
        faVictimReserve, faVictimRelease,
`endif
        mshrCacheReq, mshrCacheMuxIn,
        mshrMemReq, mshrMemMuxIn,
        mshrValid, mshrAddr, mshrPhase, mshrData,
        mshrVictimLocked, mshrVictimRow, mshrVictimWay,
        mshrFlushComplete
    );

    // Top-level HybDCache module (same external interface as DCache/FaDCache)
    modport HybDCache(
    input
        clk, rst,
        lsuCacheGrt, lsuMuxTagOut, lsuMuxDataOut,
        memAddr, memData, memWE, memValid,
        mshrValid, mshrAddr, mshrPhase,
        dcFlushReqAck, dcFlushComplete,
    output
        lsuCacheReq, lsuMuxIn,
        memReqAck, memSerial, memWSerial, memAccessResponse,
        initMSHR, initMSHR_Addr, initMSHR_ActiveListPtr,
        isAllocatedByStore, isUncachable,
        mshrCanBeInvalidDirect,
        storedLineData, storedLineByteWE,
        dcFlushReq, flushComplete,
        lsuCacheGrtReg
    );

endinterface

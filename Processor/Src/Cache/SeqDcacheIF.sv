// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


//
// SeqDcache Interface
// Sequential fully associative data cache interface definitions.
//

import BasicTypes::*;
import OpFormatTypes::*;
import CacheSystemTypes::*;
import MemoryMapTypes::*;
import ActiveListIndexTypes::*;

interface SeqDcacheIF(
input
    logic clk,
    logic rst,
    logic rstStart
);

    //
    // Tag array signals
    //
    logic tagArrayWE[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheEntryPath tagArrayEntryIn[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheTagPath tagArrayDataIn[SEQDCACHE_ARRAY_PORT_NUM];
    logic tagArrayValidIn[SEQDCACHE_ARRAY_PORT_NUM];
    // Output: tags for all ways in all rows (for parallel comparison within each row)
    SeqDcacheTagPath tagArrayDataOut[SEQDCACHE_ROW_NUM][SEQDCACHE_WAYS_PER_ROW][SEQDCACHE_ARRAY_PORT_NUM];
    logic tagArrayValidOut[SEQDCACHE_ROW_NUM][SEQDCACHE_WAYS_PER_ROW][SEQDCACHE_ARRAY_PORT_NUM];

    //
    // Data array signals
    //
    logic dataArrayWE[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheEntryPath dataArrayEntryIn[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheLinePath dataArrayDataIn[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheLinePath dataArrayDataOut[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheByteEnablePath dataArrayByteWE_In[SEQDCACHE_ARRAY_PORT_NUM];
    logic dataArrayDirtyIn[SEQDCACHE_ARRAY_PORT_NUM];
    logic dataArrayDirtyOut[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheEntryPath dataArrayReadEntry[SEQDCACHE_ARRAY_PORT_NUM];

    //
    // FIFO replacement pointer
    //
    logic fifoWE[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheEntryPath fifoPtr;  // Current FIFO pointer (global)
    SeqDcacheEntryPath nextFifoPtr;  // Next FIFO pointer after allocation

    //
    // Port arbiter input/output
    //
    logic lsuCacheReq[SEQDCACHE_LSU_PORT_NUM];
    logic lsuCacheGrt[SEQDCACHE_LSU_PORT_NUM];
    SeqDcachePortMultiplexerIn lsuMuxIn[SEQDCACHE_LSU_PORT_NUM];
    SeqDcachePortMultiplexerTagOut lsuMuxTagOut[SEQDCACHE_LSU_PORT_NUM];
    SeqDcachePortMultiplexerDataOut lsuMuxDataOut[SEQDCACHE_LSU_PORT_NUM];

    //
    // MSHR <-> Array signals
    //
    logic mshrCacheReq[SEQDCACHE_MSHR_NUM];
    logic mshrCacheGrt[SEQDCACHE_MSHR_NUM];
    SeqDcachePortMultiplexerIn mshrCacheMuxIn[SEQDCACHE_MSHR_NUM];
    SeqDcachePortMultiplexerTagOut mshrCacheMuxTagOut[SEQDCACHE_MSHR_NUM];
    SeqDcachePortMultiplexerDataOut mshrCacheMuxDataOut[SEQDCACHE_MSHR_NUM];

    //
    // Multiplexer selection signals
    //
    logic cacheArrayInGrant[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheMuxPortIndexPath cacheArrayInSel[SEQDCACHE_ARRAY_PORT_NUM];
    SeqDcacheArrayPortIndex cacheArrayOutSel[SEQDCACHE_MUX_PORT_NUM];

    //
    // MSHR <-> Memory signals
    //
    logic mshrMemReq[SEQDCACHE_MSHR_NUM];
    logic mshrMemGrt[SEQDCACHE_MSHR_NUM];
    SeqDcacheMemoryPortMultiplexerIn mshrMemMuxIn[SEQDCACHE_MSHR_NUM];
    SeqDcacheMemoryPortMultiplexerOut mshrMemMuxOut[SEQDCACHE_MSHR_NUM];
    SeqDcache_MSHR_IndexPath memInSel;

    //
    // Memory interface
    //
    PhyAddrPath memAddr;
    SeqDcacheLinePath memData;
    logic memValid;
    logic memWE;
    logic memReqAck;
    SeqDcacheMemAccessSerial memSerial;
    MemAccessResult memAccessResult;
    SeqDcacheMemWriteSerial memWSerial;
    MemAccessResponse memAccessResponse;

    //
    // Miss handler signals
    //
    logic initMSHR[SEQDCACHE_MSHR_NUM];
    PhyAddrPath initMSHR_Addr[SEQDCACHE_MSHR_NUM];
    ActiveListIndexPath initMSHR_ActiveListPtr[SEQDCACHE_MSHR_NUM];

    logic mshrValid[SEQDCACHE_MSHR_NUM];
    PhyAddrPath mshrAddr[SEQDCACHE_MSHR_NUM];

    SeqDcache_MSHR_Phase mshrPhase[SEQDCACHE_MSHR_NUM];
    SeqDcacheLinePath mshrData[SEQDCACHE_MSHR_NUM];

    logic mshrCanBeInvalidDirect[SEQDCACHE_MSHR_NUM];
    logic isAllocatedByStore[SEQDCACHE_MSHR_NUM];

    logic isUncachable[SEQDCACHE_MSHR_NUM];

    VectorPath storedLineData;
    logic [SEQDCACHE_LINE_BYTE_NUM-1:0] storedLineByteWE;

    //
    // Controller signals
    //
    logic lsuCacheGrtReg[SEQDCACHE_LSU_PORT_NUM];
    logic dcFlushing;
    logic dcFlushReqAck;
    logic dcFlushComplete;
    logic dcFlushReq;
    logic flushComplete;
    logic mshrFlushComplete;

    //
    // Sequential search state signals
    //
    SeqDcacheSearchPhase searchPhase[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheRowPath currentSearchRow[SEQDCACHE_LSU_PORT_NUM];
    logic searchComplete[SEQDCACHE_LSU_PORT_NUM];
    logic searchHit[SEQDCACHE_LSU_PORT_NUM];
    SeqDcacheEntryPath hitEntry[SEQDCACHE_LSU_PORT_NUM];


    //
    // Modport definitions
    //

    modport SeqDcacheController(
    input
        clk,
        rst,
        dcFlushReq,
        flushComplete,
        mshrPhase,
        lsuCacheGrt,
        lsuCacheGrtReg,
        mshrFlushComplete,
    output
        dcFlushReqAck,
        dcFlushComplete,
        dcFlushing
    );

    modport SeqDcacheArrayPortArbiter(
    input
        lsuCacheReq,
        mshrCacheReq,
        dcFlushing,
    output
        lsuCacheGrt,
        mshrCacheGrt,
        cacheArrayInSel,
        cacheArrayOutSel,
        cacheArrayInGrant
    );

    modport SeqDcacheArrayPortMultiplexer(
    input
        clk,
        rst,
        rstStart,
        mshrCacheMuxIn,
        lsuMuxIn,
        tagArrayDataOut,
        tagArrayValidOut,
        dataArrayDataOut,
        fifoPtr,
        cacheArrayInSel,
        cacheArrayOutSel,
        cacheArrayInGrant,
        dataArrayDirtyOut,
        mshrAddr,
        mshrValid,
        mshrPhase,
        mshrData,
        searchPhase,
        currentSearchRow,
    output
        mshrCacheMuxTagOut,
        mshrCacheMuxDataOut,
        lsuMuxTagOut,
        lsuMuxDataOut,
        tagArrayWE,
        tagArrayEntryIn,
        tagArrayDataIn,
        tagArrayValidIn,
        dataArrayWE,
        dataArrayEntryIn,
        dataArrayDataIn,
        dataArrayDirtyIn,
        dataArrayByteWE_In,
        dataArrayReadEntry,
        fifoWE,
        nextFifoPtr
    );

    modport SeqDcacheMemoryReqPortArbiter(
    input
        mshrMemReq,
    output
        mshrMemGrt,
        memInSel,
        memValid
    );

    modport SeqDcacheMemoryReqPortMultiplexer(
    input
        memReqAck,
        memSerial,
        memWSerial,
        mshrMemMuxIn,
        memInSel,
    output
        memAddr,
        memData,
        memWE,
        mshrMemMuxOut
    );

    modport SeqDcacheMissHandler(
    input
        clk,
        rst,
        initMSHR,
        initMSHR_Addr,
        initMSHR_ActiveListPtr,
        mshrCacheGrt,
        mshrCacheMuxTagOut,
        mshrCacheMuxDataOut,
        mshrMemGrt,
        mshrMemMuxOut,
        memAccessResult,
        memAccessResponse,
        mshrCanBeInvalidDirect,
        isAllocatedByStore,
        isUncachable,
        storedLineData,
        storedLineByteWE,
        dcFlushing,
        fifoPtr,
    output
        mshrCacheReq,
        mshrCacheMuxIn,
        mshrMemReq,
        mshrMemMuxIn,
        mshrValid,
        mshrAddr,
        mshrPhase,
        mshrData,
        mshrFlushComplete
    );

    modport SeqDcacheArray(
    input
        clk,
        rst,
        rstStart,
        tagArrayWE,
        tagArrayEntryIn,
        tagArrayDataIn,
        tagArrayValidIn,
        dataArrayDataIn,
        dataArrayEntryIn,
        dataArrayDirtyIn,
        dataArrayByteWE_In,
        dataArrayWE,
        dataArrayReadEntry,
        fifoWE,
        nextFifoPtr,
    output
        tagArrayDataOut,
        tagArrayValidOut,
        dataArrayDataOut,
        dataArrayDirtyOut,
        fifoPtr
    );

    modport SeqDcacheSearchController(
    input
        clk,
        rst,
        lsuCacheReq,
        lsuCacheGrt,
        lsuMuxIn,
        tagArrayDataOut,
        tagArrayValidOut,
        mshrValid,
        mshrAddr,
        mshrPhase,
        dcFlushing,
    output
        searchPhase,
        currentSearchRow,
        searchComplete,
        searchHit,
        hitEntry
    );

    modport SeqDcache(
    input
        clk,
        rst,
        lsuCacheGrt,
        lsuMuxTagOut,
        lsuMuxDataOut,
        memAddr,
        memData,
        memWE,
        memValid,
        mshrValid,
        mshrAddr,
        mshrPhase,
        dcFlushReqAck,
        dcFlushComplete,
        searchPhase,
        searchComplete,
        searchHit,
        hitEntry,
    output
        lsuCacheReq,
        lsuMuxIn,
        memReqAck,
        memSerial,
        memWSerial,
        memAccessResponse,
        initMSHR,
        initMSHR_Addr,
        initMSHR_ActiveListPtr,
        isAllocatedByStore,
        isUncachable,
        mshrCanBeInvalidDirect,
        storedLineData,
        storedLineByteWE,
        dcFlushReq,
        flushComplete,
        lsuCacheGrtReg
    );

endinterface

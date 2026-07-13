// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

// Updated TestCacheSystemTop for current cache architecture
// Tests ICache, DCache, MemoryAccessController, and Memory working together

`timescale 1ns/1ps

import BasicTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
import PipelineTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;
import MemoryTypes::*;
import FetchUnitTypes::*;

module TestCacheSystemTop #(
    parameter INIT_HEX_FILE = "../../Verification/TestCode/C/HelloWorld/code.hex"
)(
    input
        logic clk_p, clk_n, rstTrigger,
    output
        logic rstOut,
    // ICache test interface
    input
        logic icRE,
        PhyAddrPath icNextReadAddrIn,
    output
        logic [ FETCH_WIDTH-1:0 ] icReadHit,
        InsnPath [ FETCH_WIDTH-1:0 ] icReadDataOut,
    // DCache load test interface
    input
        logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadReq,
        PhyAddrPath [ LOAD_ISSUE_WIDTH-1:0 ] dcReadAddr,
        logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadUncachable,
    // DCache store test interface
    input
        logic dcWriteReq,
        PhyAddrPath dcWriteAddr,
        DCacheLinePath dcWriteData,
        DCacheByteEnablePath dcWriteByteWE,
        logic dcWriteUncachable,
    // DCache read outputs
    output
        logic        [ LOAD_ISSUE_WIDTH-1:0 ] dcReadHit,
        logic        [ LOAD_ISSUE_WIDTH-1:0 ] dcReadBusy,
        DCacheLinePath [ LOAD_ISSUE_WIDTH-1:0 ] dcReadDataOut,
    // DCache write outputs
    output
        logic dcWriteHit,
        logic dcWriteBusy,
        logic dcWriteReqAck
    );

    logic clk, rst, rstStart;

    `ifdef RSD_SYNTHESIS
        SingleClock clkgen( clk_p, clk_n, clk );
    `else
        assign clk = clk_p;
    `endif

    // Reset controller
    logic mmcmLocked;
    assign mmcmLocked = TRUE;
    ResetController rstController(.*);
    assign rstOut = rst;
    assign rstStart = rst;  // For simplicity in unit test

    // Interfaces
    NextPCStageIF npStageIF( clk, rst, rstStart );
    FetchStageIF ifStageIF( clk, rst, rstStart );
    LoadStoreUnitIF loadStoreUnitIF( clk, rst, rstStart );
    CacheSystemIF cacheSystemIF( clk, rst );
    ControllerIF ctrlIF( clk, rst );
    RecoveryManagerIF recoveryManagerIF( clk, rst );

    // Module instantiations
    ICache iCache( npStageIF, ifStageIF, cacheSystemIF );
`ifdef RSD_USE_HYB_DCACHE
    HybDCache dCache( loadStoreUnitIF, cacheSystemIF, ctrlIF, recoveryManagerIF );
`elsif RSD_USE_FA_DCACHE
    // Pure-FA build: the HybDCache modules with FA forced at reset.
    HybDCache dCache( loadStoreUnitIF, cacheSystemIF, ctrlIF, recoveryManagerIF );
`else
    DCache dCache( loadStoreUnitIF, cacheSystemIF, ctrlIF, recoveryManagerIF );
`endif

    // Memory interface signals
    PhyAddrPath memAccessAddr;
    MemoryEntryDataPath memAccessWriteData;
    logic memAccessRE, memAccessWE;
    logic memAccessReadBusy, memAccessWriteBusy;
    MemAccessSerial nextMemReadSerial, memReadSerial;
    MemWriteSerial nextMemWriteSerial;
    MemoryEntryDataPath memReadData;
    logic memReadDataReady;
    MemAccessResponse memAccessResponse;

    MemoryAccessController memoryAccessController(
        .port( cacheSystemIF.MemoryAccessController ),
        .memAccessAddr( memAccessAddr ),
        .memAccessWriteData( memAccessWriteData ),
        .memAccessRE( memAccessRE ),
        .memAccessWE( memAccessWE ),
        .nextMemReadSerial( nextMemReadSerial ),
        .nextMemWriteSerial( nextMemWriteSerial ),
        .memReadData( memReadData ),
        .memReadDataReady( memReadDataReady ),
        .memReadSerial( memReadSerial ),
        .memAccessResponse( memAccessResponse ),
        .memAccessReadBusy( memAccessReadBusy ),
        .memAccessWriteBusy( memAccessWriteBusy )
    );

    Memory #( .INIT_HEX_FILE(INIT_HEX_FILE) ) memory (
        .clk( clk ),
        .rst( rst ),
        .memAccessAddr( memAccessAddr ),
        .memAccessWriteData( memAccessWriteData ),
        .memAccessRE( memAccessRE ),
        .memAccessWE( memAccessWE ),
        .memAccessBusy( memAccessReadBusy ),
        .nextMemReadSerial( nextMemReadSerial ),
        .nextMemWriteSerial( nextMemWriteSerial ),
        .memReadDataReady( memReadDataReady ),
        .memReadData( memReadData ),
        .memReadSerial( memReadSerial ),
        .memAccessResponse( memAccessResponse )
    );

    // Memory write busy follows read busy for simplicity
    assign memAccessWriteBusy = memAccessReadBusy;

    // Pipeline register for ICache read address
    PhyAddrPath icReadAddrIn;
    always_ff @(posedge clk) begin
        if (rst)
            icReadAddrIn <= '0;
        else
            icReadAddrIn <= icNextReadAddrIn;
    end

    // Connect test inputs to NextPCStageIF (for ICache)
    always_comb begin
        npStageIF.icNextReadAddrIn = icNextReadAddrIn;
    end

    // Connect test inputs to FetchStageIF (for ICache)
    always_comb begin
        ifStageIF.icRE = icRE;
        ifStageIF.icReadAddrIn = icReadAddrIn;
    end

    // Connect ICache outputs to test outputs
    always_comb begin
        for (int i = 0; i < FETCH_WIDTH; i++) begin
            icReadHit[i] = ifStageIF.icReadHit[i];
            icReadDataOut[i] = ifStageIF.icReadDataOut[i];
        end
    end

    // Connect test inputs to LoadStoreUnitIF (for DCache)
    always_comb begin
        // Load requests
        for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
            loadStoreUnitIF.dcReadReq[i] = dcReadReq[i];
            loadStoreUnitIF.dcReadAddr[i] = dcReadAddr[i];
            loadStoreUnitIF.dcReadUncachable[i] = dcReadUncachable[i];
            loadStoreUnitIF.dcReadActiveListPtr[i] = '0;  // Not used in unit test
        end

        // Store requests
        loadStoreUnitIF.dcWriteReq = dcWriteReq;
        loadStoreUnitIF.dcWriteAddr = dcWriteAddr;
        loadStoreUnitIF.dcWriteData = dcWriteData;
        loadStoreUnitIF.dcWriteByteWE = dcWriteByteWE;
        loadStoreUnitIF.dcWriteUncachable = dcWriteUncachable;

        // MSHR invalidation - allow MSHRs in COMPLETE phase to be invalidated
        for (int i = 0; i < MSHR_NUM; i++) begin
            loadStoreUnitIF.makeMSHRCanBeInvalidDirect[i] =
                loadStoreUnitIF.mshrValid[i] &&
                (loadStoreUnitIF.mshrPhase[i] == MSHR_PHASE_MISS_HANDLING_COMPLETE);
        end
    end

    // Connect DCache outputs to test outputs
    always_comb begin
        for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
            dcReadHit[i] = loadStoreUnitIF.dcReadHit[i];
            dcReadBusy[i] = loadStoreUnitIF.dcReadBusy[i];
            dcReadDataOut[i] = loadStoreUnitIF.dcReadData[i];
        end
        dcWriteHit = loadStoreUnitIF.dcWriteHit;
        dcWriteBusy = loadStoreUnitIF.dcWriteBusy;
        dcWriteReqAck = loadStoreUnitIF.dcWriteReqAck;
    end

    // Stub values for ControllerIF (DCache only needs backEnd)
    always_comb begin
        ctrlIF.backEnd.stall = FALSE;
        ctrlIF.backEnd.clear = FALSE;
    end

    // Stub values for RecoveryManagerIF (DCacheMissHandler modport)
    always_comb begin
        recoveryManagerIF.toRecoveryPhase = FALSE;
        recoveryManagerIF.flushRangeHeadPtr = '0;
        recoveryManagerIF.flushRangeTailPtr = '0;
        recoveryManagerIF.flushAllInsns = FALSE;
    end

    // CacheFlushManager signals (not flushing in unit test)
    always_comb begin
        cacheSystemIF.icFlushReq = FALSE;
        cacheSystemIF.dcFlushReq = FALSE;
        cacheSystemIF.flushComplete = FALSE;
    end

    // Debug: monitor memory requests
    always @(posedge clk) begin
        if (!rst) begin
            if (memAccessRE) begin
                $display("[MEM] Read request: addr=0x%08h", memAccessAddr);
            end
            if (memAccessWE) begin
                $display("[MEM] Write request: addr=0x%08h, data=0x%016h", memAccessAddr, memAccessWriteData);
            end
            if (memReadDataReady) begin
                $display("[MEM] Read result: serial=%0d, data=0x%016h", memReadSerial, memReadData);
            end
        end
    end

endmodule

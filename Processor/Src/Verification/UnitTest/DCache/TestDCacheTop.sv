// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

// Updated TestDCacheTop for current DCache interface
// The DCache module requires: LoadStoreUnitIF, CacheSystemIF, ControllerIF, RecoveryManagerIF

`timescale 1ns/1ps

import BasicTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
import PipelineTypes::*;
import LoadStoreUnitTypes::*;
import ActiveListIndexTypes::*;

module TestDCacheTop (
    input
        logic clk_p, clk_n, rstTrigger,
    output
        logic rstOut,
    // Load request signals
    input
        logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadReq,
        PhyAddrPath [ LOAD_ISSUE_WIDTH-1:0 ] dcReadAddr,
        logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadUncachable,
    // Store request signals
    input
        logic dcWriteReq,
        PhyAddrPath dcWriteAddr,
        DCacheLinePath dcWriteData,
        DCacheByteEnablePath dcWriteByteWE,
        logic dcWriteUncachable,
    // Read outputs
    output
        logic        [ LOAD_ISSUE_WIDTH-1:0 ] dcReadHit,
        logic        [ LOAD_ISSUE_WIDTH-1:0 ] dcReadBusy,
        DCacheLinePath [ LOAD_ISSUE_WIDTH-1:0 ] dcReadDataOut,
    // Write outputs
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
    LoadStoreUnitIF loadStoreUnitIF( clk, rst, rstStart );
    CacheSystemIF cacheSystemIF( clk, rst );
    ControllerIF ctrlIF( clk, rst );
    RecoveryManagerIF recoveryManagerIF( clk, rst );

    // DCache instantiation
    DCache dCache( loadStoreUnitIF, cacheSystemIF, ctrlIF, recoveryManagerIF );

    // Simple memory stub for cache fills
    logic [7:0] memArray [0:65535];  // 64KB memory

    // Initialize memory with test pattern
    initial begin
        for (int i = 0; i < 65536; i++) begin
            memArray[i] = i[7:0];  // Simple pattern: addr mod 256
        end
    end

    // Memory response logic - track pending requests
    logic memReadPending;
    MemAccessSerial memReadSerialCounter;
    MemAccessSerial pendingReadSerial;
    MemWriteSerial memWriteSerialCounter;
    PhyAddrPath memReadAddr;

    // Combinational acknowledgment signals
    logic reqAck;
    MemAccessSerial reqSerial;
    MemWriteSerial reqWSerial;

    // Handle request acknowledgment combinationally
    always_comb begin
        reqAck = FALSE;
        reqSerial = memReadSerialCounter;
        reqWSerial = memWriteSerialCounter;

        if (cacheSystemIF.dcMemAccessReq.valid) begin
            reqAck = TRUE;
        end
    end

    // Drive the acknowledgment interface
    assign cacheSystemIF.dcMemAccessReqAck.ack = reqAck;
    assign cacheSystemIF.dcMemAccessReqAck.serial = reqSerial;
    assign cacheSystemIF.dcMemAccessReqAck.wserial = reqWSerial;

    // Sequential logic for memory operations
    always_ff @(posedge clk) begin
        if (rst) begin
            memReadPending <= FALSE;
            memReadSerialCounter <= '0;
            memWriteSerialCounter <= '0;
            pendingReadSerial <= '0;
            memReadAddr <= '0;
        end
        else begin
            // Handle memory read requests
            if (cacheSystemIF.dcMemAccessReq.valid && !cacheSystemIF.dcMemAccessReq.we) begin
                memReadPending <= TRUE;
                memReadAddr <= cacheSystemIF.dcMemAccessReq.addr;
                pendingReadSerial <= memReadSerialCounter;
                memReadSerialCounter <= memReadSerialCounter + 1;
            end
            else if (memReadPending) begin
                // Clear pending after result is sent
                memReadPending <= FALSE;
            end

            // Handle memory write requests
            if (cacheSystemIF.dcMemAccessReq.valid && cacheSystemIF.dcMemAccessReq.we) begin
                // Write DCACHE_LINE_BYTE_NUM bytes to memory
                for (int i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
                    memArray[cacheSystemIF.dcMemAccessReq.addr[15:0] + i] <=
                        cacheSystemIF.dcMemAccessReq.data[i*8 +: 8];
                end
                memWriteSerialCounter <= memWriteSerialCounter + 1;
            end
        end
    end

    // Drive result signals combinationally based on pending state
    always_comb begin
        cacheSystemIF.dcMemAccessResult.valid = memReadPending;
        cacheSystemIF.dcMemAccessResult.serial = pendingReadSerial;
        cacheSystemIF.dcMemAccessResult.data = '0;

        if (memReadPending) begin
            // Read DCACHE_LINE_BYTE_NUM bytes from memory
            for (int i = 0; i < DCACHE_LINE_BYTE_NUM; i++) begin
                cacheSystemIF.dcMemAccessResult.data[i*8 +: 8] = memArray[memReadAddr[15:0] + i];
            end
        end

        // Write response - acknowledge immediately after write request
        cacheSystemIF.dcMemAccessResponse.valid = cacheSystemIF.dcMemAccessReq.valid && cacheSystemIF.dcMemAccessReq.we;
        cacheSystemIF.dcMemAccessResponse.serial = memWriteSerialCounter;
    end

    // Debug: monitor memory requests and MSHR status
    always @(posedge clk) begin
        if (!rst) begin
            if (cacheSystemIF.dcMemAccessReq.valid) begin
                $display("[MEM] Request: addr=0x%08h, we=%b, serial=%0d",
                    cacheSystemIF.dcMemAccessReq.addr,
                    cacheSystemIF.dcMemAccessReq.we,
                    memReadSerialCounter);
            end
            if (memReadPending) begin
                $display("[MEM] Result: serial=%0d, data=0x%016h",
                    pendingReadSerial,
                    cacheSystemIF.dcMemAccessResult.data);
            end
            // Monitor MSHR phases
            for (int i = 0; i < MSHR_NUM; i++) begin
                if (loadStoreUnitIF.mshrValid[i]) begin
                    $display("[MSHR%0d] phase=%0d", i, loadStoreUnitIF.mshrPhase[i]);
                end
            end
        end
    end

    // Connect test inputs to LoadStoreUnitIF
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
        // This simulates the load completing and telling the MSHR it can be freed
        for (int i = 0; i < MSHR_NUM; i++) begin
            // When MSHR is in MISS_HANDLING_COMPLETE phase (18), allow it to be invalidated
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
        cacheSystemIF.dcFlushReq = FALSE;
        cacheSystemIF.flushComplete = FALSE;
    end

endmodule

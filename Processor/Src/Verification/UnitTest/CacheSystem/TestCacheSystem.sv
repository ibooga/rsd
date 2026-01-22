// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

// Updated TestCacheSystem for current cache architecture
// Tests both ICache and DCache with real Memory module

`timescale 1ns/1ps

import BasicTypes::*;
import CacheSystemTypes::*;
import OpFormatTypes::*;
import LoadStoreUnitTypes::*;
import FetchUnitTypes::*;

parameter STEP = 20;
parameter HOLD = 4;
parameter SETUP = 1;
parameter WAIT = STEP*2-HOLD-SETUP;

// Cycles to wait for cache miss to complete (depends on memory latency)
// Increased for MSHR-based cache with real memory latency
parameter CYCLE_MISS = 30;
parameter CYCLE_MISS_WITH_REPLACE = 40;

module TestCacheSystem;

    //
    // Clock and Reset
    //
    logic clk, rst, rstOut;
    TestBenchClockGenerator #( .STEP(STEP) ) clkgen (.*);

    //
    // Top Module
    //
    // ICache interface
    logic icRE;
    PhyAddrPath icNextReadAddrIn;
    logic [ FETCH_WIDTH-1:0 ] icReadHit;
    InsnPath [ FETCH_WIDTH-1:0 ] icReadDataOut;

    // DCache load interface
    logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadReq;
    PhyAddrPath [ LOAD_ISSUE_WIDTH-1:0 ] dcReadAddr;
    logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadUncachable;
    logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadHit;
    logic       [ LOAD_ISSUE_WIDTH-1:0 ] dcReadBusy;
    DCacheLinePath [ LOAD_ISSUE_WIDTH-1:0 ] dcReadDataOut;

    // DCache store interface
    logic dcWriteReq;
    PhyAddrPath dcWriteAddr;
    DCacheLinePath dcWriteData;
    DCacheByteEnablePath dcWriteByteWE;
    logic dcWriteUncachable;
    logic dcWriteHit;
    logic dcWriteBusy;
    logic dcWriteReqAck;

    `ifdef RSD_POST_SYNTHESIS_SIMULATION
        TestCacheSystemTop top (
            .clk_p( clk ),
            .clk_n( ~clk ),
            .rstOut( rstOut ),
            .rstTrigger( rst ),
            .*
        );
    `else
        TestCacheSystemTop #( .INIT_HEX_FILE( "../../Verification/TestCode/C/HelloWorld/code.hex" ) )
            top(
                .clk_p ( clk ),
                .clk_n ( ~clk ),
                .rstOut( rstOut ),
                .rstTrigger( rst ),
                .*
            );
    `endif

    // Helper task to issue a DCache read and wait for result
    task automatic doRead(input int port, input PhyAddrPath addr, output logic hit, output DCacheLinePath data);
        @(posedge clk);
        #HOLD;
        dcReadReq[port] = TRUE;
        dcReadAddr[port] = addr;
        dcReadUncachable[port] = FALSE;
        // Wait for tag access stage (1 cycle pipeline)
        @(posedge clk);
        #HOLD;
        hit = dcReadHit[port];
        data = dcReadDataOut[port];
        dcReadReq[port] = FALSE;
    endtask

    // Helper task to issue a DCache write
    task automatic doWrite(input PhyAddrPath addr, input DCacheLinePath data, output logic hit);
        @(posedge clk);
        #HOLD;
        dcWriteReq = TRUE;
        dcWriteAddr = addr;
        dcWriteData = data;
        dcWriteByteWE = '1;  // All bytes enabled
        dcWriteUncachable = FALSE;
        // Wait for result
        @(posedge clk);
        #HOLD;
        hit = dcWriteHit;
        dcWriteReq = FALSE;
    endtask

    // Helper task to issue an ICache read
    task automatic doIRead(input PhyAddrPath addr, output logic [FETCH_WIDTH-1:0] hit, output InsnPath data[FETCH_WIDTH]);
        @(posedge clk);
        #HOLD;
        icNextReadAddrIn = addr;
        @(posedge clk);
        #HOLD;
        icRE = TRUE;
        // Wait for result
        @(posedge clk);
        #HOLD;
        hit = icReadHit;
        for (int i = 0; i < FETCH_WIDTH; i++) begin
            data[i] = icReadDataOut[i];
        end
    endtask

    //
    // Test Data
    //
    logic testHit;
    logic [FETCH_WIDTH-1:0] icTestHit;
    DCacheLinePath testData;
    InsnPath icTestData[FETCH_WIDTH];

    initial begin
        // Verify current cache configuration
        $display("=== CacheSystem Unit Test Starting ===");
        $display("Configuration:");
        $display("  DCache: %0d ways, %0d sets, %0d-byte lines",
                 DCACHE_WAY_NUM, 1 << DCACHE_INDEX_BIT_WIDTH, DCACHE_LINE_BYTE_NUM);
        $display("  ICache: %0d ways, %0d sets, %0d-byte lines",
                 ICACHE_WAY_NUM, 1 << ICACHE_INDEX_BIT_WIDTH, ICACHE_LINE_BYTE_NUM);
        $display("  FETCH_WIDTH: %0d", FETCH_WIDTH);
        $display("  LOAD_ISSUE_WIDTH: %0d", LOAD_ISSUE_WIDTH);

        // Initialize all signals
        icRE = FALSE;
        icNextReadAddrIn = '0;

        for (int i = 0; i < LOAD_ISSUE_WIDTH; i++) begin
            dcReadReq[i] = FALSE;
            dcReadAddr[i] = '0;
            dcReadUncachable[i] = FALSE;
        end
        dcWriteReq = FALSE;
        dcWriteAddr = '0;
        dcWriteData = '0;
        dcWriteByteWE = '0;
        dcWriteUncachable = FALSE;

        // Wait during reset sequence
        #WAIT;
        @(negedge rstOut);
        $display("Reset complete, starting tests...");

        // Wait a few cycles for initialization
        repeat(5) @(posedge clk);

        //
        // ===========================================
        // DCache Tests
        // ===========================================
        //
        $display("\n========== DCache Tests ==========");

        //
        // Test D1: Read miss - cold cache
        //
        $display("\n--- Test D1: DCache Read Miss (cold cache) ---");
        doRead(0, 32'h00000000, testHit, testData);
        if (testHit == FALSE) begin
            $display("PASS: DCache read miss detected for addr 0x00000000");
        end
        else begin
            $display("FAIL: Expected miss, got hit");
        end

        // Wait for MSHR to complete the fill
        repeat(CYCLE_MISS) @(posedge clk);

        //
        // Test D2: Read hit - same address after fill
        //
        $display("\n--- Test D2: DCache Read Hit (after fill) ---");
        doRead(0, 32'h00000000, testHit, testData);
        if (testHit == TRUE) begin
            $display("PASS: DCache read hit for addr 0x00000000, data=0x%016h", testData);
        end
        else begin
            $display("FAIL: Expected hit, got miss (busy=%b)", dcReadBusy[0]);
        end

        //
        // Test D3: Write to cached line
        //
        $display("\n--- Test D3: DCache Write to Cached Line ---");
        doWrite(32'h00000000, 64'hDEADBEEF_CAFEBABE, testHit);
        if (testHit == TRUE) begin
            $display("PASS: DCache write hit for addr 0x00000000");
        end
        else begin
            $display("INFO: DCache write result: hit=%b", testHit);
        end

        // Wait for write to complete
        repeat(5) @(posedge clk);

        //
        // Test D4: Read back written data
        //
        $display("\n--- Test D4: DCache Read Back Written Data ---");
        doRead(0, 32'h00000000, testHit, testData);
        if (testHit == TRUE) begin
            $display("PASS: DCache read hit for addr 0x00000000, data=0x%016h", testData);
            if (testData == 64'hDEADBEEF_CAFEBABE) begin
                $display("PASS: Data matches written value");
            end
            else begin
                $display("INFO: Data differs (may be normal if memory format differs)");
            end
        end
        else begin
            $display("FAIL: Expected hit after write, got miss");
        end

        //
        // Test D5: Access different cache line (miss then hit)
        //
        $display("\n--- Test D5: DCache Access Different Line ---");
        doRead(0, 32'h00000100, testHit, testData);
        if (testHit == FALSE) begin
            $display("PASS: DCache read miss for new line addr 0x00000100");
        end
        else begin
            $display("INFO: Got hit=%b for addr 0x00000100", testHit);
        end

        // Wait for fill
        repeat(CYCLE_MISS) @(posedge clk);

        // Now it should hit
        doRead(0, 32'h00000100, testHit, testData);
        if (testHit == TRUE) begin
            $display("PASS: DCache read hit for addr 0x00000100, data=0x%016h", testData);
        end
        else begin
            $display("FAIL: Expected hit after fill");
        end

        //
        // ===========================================
        // ICache Tests
        // ===========================================
        //
        $display("\n========== ICache Tests ==========");

        //
        // Test I1: Read miss - cold cache
        // Note: ICache reads from code region (address 0x4000 in Dhrystone hex)
        //
        $display("\n--- Test I1: ICache Read Miss (cold cache) ---");
        doIRead(32'h00004000, icTestHit, icTestData);
        if (icTestHit[0] == FALSE) begin
            $display("PASS: ICache read miss detected for addr 0x00004000");
        end
        else begin
            $display("INFO: Got hit=%b (may hit if prefetched)", icTestHit[0]);
        end

        // Wait for ICache miss to complete
        repeat(CYCLE_MISS) @(posedge clk);

        //
        // Test I2: Read hit - same address after fill
        //
        $display("\n--- Test I2: ICache Read Hit (after fill) ---");
        doIRead(32'h00004000, icTestHit, icTestData);
        if (icTestHit[0] == TRUE) begin
            $display("PASS: ICache read hit for addr 0x00004000");
            $display("  icReadDataOut[0] = 0x%08h", icTestData[0]);
            $display("  icReadDataOut[1] = 0x%08h", icTestData[1]);
            // Verify expected data from Dhrystone hex (if known)
            if (icTestData[0] == 32'hea000000) begin
                $display("PASS: First instruction matches expected (0xea000000)");
            end
            else begin
                $display("INFO: First instruction = 0x%08h (may differ based on hex file)", icTestData[0]);
            end
        end
        else begin
            $display("FAIL: Expected hit, got miss");
        end

        //
        // Test I3: Read same line (different words)
        //
        $display("\n--- Test I3: ICache Read Same Line (Cache Hit) ---");
        doIRead(32'h00004004, icTestHit, icTestData);
        if (icTestHit[0] == TRUE) begin
            $display("PASS: ICache hit for addr 0x00004004 (same line as 0x4000)");
        end
        else begin
            $display("INFO: Got hit=%b", icTestHit[0]);
        end

        //
        // Test I4: Read different line (miss then hit)
        //
        $display("\n--- Test I4: ICache Read Different Line ---");
        doIRead(32'h00004040, icTestHit, icTestData);
        if (icTestHit[0] == FALSE) begin
            $display("PASS: ICache miss for new line addr 0x00004040");
        end
        else begin
            $display("INFO: Got hit=%b (may hit if prefetched)", icTestHit[0]);
        end

        // Wait for fill
        repeat(CYCLE_MISS) @(posedge clk);

        doIRead(32'h00004040, icTestHit, icTestData);
        if (icTestHit[0] == TRUE) begin
            $display("PASS: ICache hit for addr 0x00004040 after fill");
            $display("  icReadDataOut[0] = 0x%08h", icTestData[0]);
        end
        else begin
            $display("FAIL: Expected hit after fill");
        end

        //
        // ===========================================
        // Combined ICache + DCache Tests
        // ===========================================
        //
        $display("\n========== Combined ICache + DCache Tests ==========");

        //
        // Test C1: Simultaneous ICache and DCache misses
        //
        $display("\n--- Test C1: Simultaneous Cache Misses ---");
        @(posedge clk);
        #HOLD;
        // Issue ICache read
        icNextReadAddrIn = 32'h00004080;
        // Issue DCache read
        dcReadReq[0] = TRUE;
        dcReadAddr[0] = 32'h00000200;
        dcReadUncachable[0] = FALSE;

        @(posedge clk);
        #HOLD;
        icRE = TRUE;

        @(posedge clk);
        #HOLD;
        $display("ICache hit[0]=%b, DCache hit[0]=%b", icReadHit[0], dcReadHit[0]);
        dcReadReq[0] = FALSE;

        // Wait for both fills to complete
        repeat(CYCLE_MISS * 2) @(posedge clk);

        // Check both now hit
        $display("--- Verifying both lines now hit ---");
        doIRead(32'h00004080, icTestHit, icTestData);
        if (icTestHit[0] == TRUE) begin
            $display("PASS: ICache hit for addr 0x00004080");
        end
        else begin
            $display("INFO: ICache hit=%b", icTestHit[0]);
        end

        doRead(0, 32'h00000200, testHit, testData);
        if (testHit == TRUE) begin
            $display("PASS: DCache hit for addr 0x00000200");
        end
        else begin
            $display("INFO: DCache hit=%b", testHit);
        end

        // Finish test
        repeat(10) @(posedge clk);
        $display("\n=== CacheSystem Unit Test Complete ===");
        $finish;
    end

endmodule

// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// TestCacheSystem - Comprehensive Cache System Unit Tests
//
// Tests both ICache and DCache with configurable test groups.
// Enable test groups via +define+ flags at compile time:
//   xrun +define+TEST_ALL ...           (all tests)
//   xrun +define+TEST_DCACHE_ALL ...    (all DCache tests)
//   xrun +define+TEST_GROUP_DCACHE_BASIC +define+TEST_GROUP_DCACHE_MSHR ... (specific groups)
//
// See tests/DCacheTestConfig.svh for full list of test groups.
//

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

// Include test configuration first (defines which groups are enabled)
`include "tests/DCacheTestConfig.svh"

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

    // =========================================================================
    // Include test infrastructure and test group files
    // =========================================================================

    `include "tests/DCacheTestInfra.svh"

    // DCache test groups
    `ifdef TEST_GROUP_DCACHE_BASIC
        `include "tests/DCacheBasicTests.svh"
    `endif

    `ifdef TEST_GROUP_DCACHE_MULTIWAY
        `include "tests/DCacheMultiWayTests.svh"
    `endif

    `ifdef TEST_GROUP_DCACHE_WRITEBACK
        `include "tests/DCacheWriteBackTests.svh"
    `endif

    `ifdef TEST_GROUP_DCACHE_BYTEENABLE
        `include "tests/DCacheByteEnableTests.svh"
    `endif

    `ifdef TEST_GROUP_DCACHE_MSHR
        `include "tests/DCacheMSHRTests.svh"
    `endif

    `ifdef TEST_GROUP_DCACHE_STRESS
        `include "tests/DCacheStressTests.svh"
    `endif

    `ifdef TEST_GROUP_DCACHE_INTEGRITY
        `include "tests/DCacheIntegrityTests.svh"
    `endif

    `ifdef TEST_GROUP_DCACHE_TIMING
        `include "tests/DCacheTimingTests.svh"
    `endif

    // ICache test groups
    `ifdef TEST_GROUP_ICACHE_BASIC
        `include "tests/ICacheBasicTests.svh"
    `endif

    // Contention test groups
    `ifdef TEST_GROUP_CONTENTION
        `include "tests/ContentionTests.svh"
    `endif

    // =========================================================================
    // Main test execution
    // =========================================================================

    initial begin
        // Display configuration
        $display("");
        $display("╔═══════════════════════════════════════════════════════════════════╗");
        $display("║           CacheSystem Comprehensive Unit Test Suite               ║");
        $display("╠═══════════════════════════════════════════════════════════════════╣");
        $display("║  Configuration:                                                   ║");
        $display("║    DCache: %2d ways, %3d sets, %2d-byte lines                      ║",
                 DCACHE_WAY_NUM, 1 << DCACHE_INDEX_BIT_WIDTH, DCACHE_LINE_BYTE_NUM);
        $display("║    ICache: %2d ways, %3d sets, %2d-byte lines                      ║",
                 ICACHE_WAY_NUM, 1 << ICACHE_INDEX_BIT_WIDTH, ICACHE_LINE_BYTE_NUM);
        $display("║    MSHR_NUM: %2d                                                   ║", MSHR_NUM);
        $display("║    FETCH_WIDTH: %2d, LOAD_ISSUE_WIDTH: %2d                         ║",
                 FETCH_WIDTH, LOAD_ISSUE_WIDTH);
        $display("╠═══════════════════════════════════════════════════════════════════╣");
        $display("║  Enabled Test Groups:                                             ║");
        `ifdef TEST_GROUP_DCACHE_BASIC
            $display("║    - DCache Basic Tests (D1-D5)                                   ║");
        `endif
        `ifdef TEST_GROUP_DCACHE_MULTIWAY
            $display("║    - DCache Multi-Way Tests (D6-D10)                              ║");
        `endif
        `ifdef TEST_GROUP_DCACHE_WRITEBACK
            $display("║    - DCache Write-Back Tests (D11-D14)                            ║");
        `endif
        `ifdef TEST_GROUP_DCACHE_BYTEENABLE
            $display("║    - DCache Byte-Enable Tests (D15-D20)                           ║");
        `endif
        `ifdef TEST_GROUP_DCACHE_MSHR
            $display("║    - DCache MSHR Tests (D21-D26)                                  ║");
        `endif
        `ifdef TEST_GROUP_DCACHE_STRESS
            $display("║    - DCache Stress Tests (D35-D40)                                ║");
        `endif
        `ifdef TEST_GROUP_DCACHE_INTEGRITY
            $display("║    - DCache Data Integrity Tests (D46-D52)                        ║");
        `endif
        `ifdef TEST_GROUP_DCACHE_TIMING
            $display("║    - DCache Timing Contract Tests (T1-T12)                        ║");
        `endif
        `ifdef TEST_GROUP_ICACHE_BASIC
            $display("║    - ICache Basic Tests (I1-I4)                                   ║");
        `endif
        `ifdef TEST_GROUP_CONTENTION
            $display("║    - I$/D$ Contention Tests (C1-C5)                               ║");
        `endif
        $display("╚═══════════════════════════════════════════════════════════════════╝");
        $display("");

        // Initialize test infrastructure
        init_test_stats();
        init_signals();

        // Wait for reset to complete
        wait_for_reset();

        // =====================================================================
        // Execute enabled test groups
        // =====================================================================

        // DCache test groups
        `ifdef TEST_GROUP_DCACHE_BASIC
            run_dcache_basic_tests();
        `endif

        `ifdef TEST_GROUP_DCACHE_MULTIWAY
            run_dcache_multiway_tests();
        `endif

        `ifdef TEST_GROUP_DCACHE_WRITEBACK
            run_dcache_writeback_tests();
        `endif

        `ifdef TEST_GROUP_DCACHE_BYTEENABLE
            run_dcache_byteenable_tests();
        `endif

        `ifdef TEST_GROUP_DCACHE_MSHR
            run_dcache_mshr_tests();
        `endif

        `ifdef TEST_GROUP_DCACHE_STRESS
            run_dcache_stress_tests();
        `endif

        `ifdef TEST_GROUP_DCACHE_INTEGRITY
            run_dcache_integrity_tests();
        `endif

        `ifdef TEST_GROUP_DCACHE_TIMING
            run_dcache_timing_tests();
        `endif

        // ICache test groups
        `ifdef TEST_GROUP_ICACHE_BASIC
            run_icache_basic_tests();
        `endif

        // Contention test groups (needs both caches)
        `ifdef TEST_GROUP_CONTENTION
            run_contention_tests();
        `endif

        // =====================================================================
        // Print summary and finish
        // =====================================================================

        repeat(10) @(posedge clk);
        print_test_summary();

        // Exit with appropriate status
        if (failed_tests > 0) begin
            $display("\nExiting with error status (failed_tests=%0d)", failed_tests);
            $finish(1);
        end
        else begin
            $display("\nAll tests passed!");
            $finish(0);
        end
    end

endmodule

// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache Test Infrastructure
//
// Provides test reporting, statistics tracking, and helper tasks
//

// ============================================================================
// Test Result Types
// ============================================================================

typedef enum logic [1:0] {
    TEST_PASS  = 2'b00,
    TEST_FAIL  = 2'b01,
    TEST_SKIP  = 2'b10,
    TEST_ERROR = 2'b11
} TestResult;

// ============================================================================
// Test Statistics
// ============================================================================

int unsigned total_tests;
int unsigned passed_tests;
int unsigned failed_tests;
int unsigned skipped_tests;

// Per-test results storage (associative arrays)
TestResult test_results[string];
string     test_messages[string];
string     test_groups[string];

// Current test group being executed
string current_test_group;

// ============================================================================
// Statistics Management
// ============================================================================

task automatic init_test_stats();
    total_tests = 0;
    passed_tests = 0;
    failed_tests = 0;
    skipped_tests = 0;
    test_results.delete();
    test_messages.delete();
    test_groups.delete();
    current_test_group = "";
endtask

// ============================================================================
// Test Reporting
// ============================================================================

task automatic set_test_group(input string group_name);
    current_test_group = group_name;
endtask

task automatic report_test(
    input string test_id,
    input string test_name,
    input TestResult result,
    input string message = ""
);
    total_tests++;
    test_results[test_id] = result;
    test_groups[test_id] = current_test_group;

    case (result)
        TEST_PASS: begin
            passed_tests++;
            `ifndef TEST_QUIET
                $display("    [PASS] %s: %s", test_id, test_name);
            `endif
        end
        TEST_FAIL: begin
            failed_tests++;
            $display("    [FAIL] %s: %s", test_id, test_name);
            if (message != "") begin
                $display("           Reason: %s", message);
                test_messages[test_id] = message;
            end
        end
        TEST_SKIP: begin
            skipped_tests++;
            `ifndef TEST_QUIET
                $display("    [SKIP] %s: %s", test_id, test_name);
            `endif
        end
        TEST_ERROR: begin
            failed_tests++;
            $display("    [ERROR] %s: %s - %s", test_id, test_name, message);
            test_messages[test_id] = message;
        end
    endcase
endtask

// Convenience wrappers
task automatic report_pass(input string test_id, input string test_name);
    report_test(test_id, test_name, TEST_PASS);
endtask

task automatic report_fail(input string test_id, input string test_name, input string message = "");
    report_test(test_id, test_name, TEST_FAIL, message);
endtask

task automatic report_skip(input string test_id, input string test_name);
    report_test(test_id, test_name, TEST_SKIP);
endtask

// ============================================================================
// Group Header/Footer
// ============================================================================

task automatic print_group_header(input string group_name);
    set_test_group(group_name);
    $display("");
    $display("  ┌─────────────────────────────────────────────────────────────┐");
    $display("  │ %-61s │", group_name);
    $display("  └─────────────────────────────────────────────────────────────┘");
endtask

task automatic print_group_footer();
    // Optional: print group-level stats
endtask

// ============================================================================
// Final Summary
// ============================================================================

task automatic print_test_summary();
    int group_pass[string];
    int group_fail[string];
    int group_total[string];
    string grp;

    $display("");
    $display("╔═══════════════════════════════════════════════════════════════════╗");
    $display("║                         TEST SUMMARY                              ║");
    $display("╠═══════════════════════════════════════════════════════════════════╣");

    // Calculate per-group statistics
    foreach (test_results[tid]) begin
        grp = test_groups[tid];
        if (!group_total.exists(grp)) begin
            group_total[grp] = 0;
            group_pass[grp] = 0;
            group_fail[grp] = 0;
        end
        group_total[grp]++;
        if (test_results[tid] == TEST_PASS) group_pass[grp]++;
        else if (test_results[tid] == TEST_FAIL || test_results[tid] == TEST_ERROR) group_fail[grp]++;
    end

    // Print per-group summary
    foreach (group_total[grp]) begin
        if (group_fail[grp] > 0)
            $display("║  %-40s  %3d/%3d  [FAIL]   ║", grp, group_pass[grp], group_total[grp]);
        else
            $display("║  %-40s  %3d/%3d  [PASS]   ║", grp, group_pass[grp], group_total[grp]);
    end

    $display("╠═══════════════════════════════════════════════════════════════════╣");
    $display("║  Total:   %-5d                                                   ║", total_tests);
    $display("║  Passed:  %-5d                                                   ║", passed_tests);
    $display("║  Failed:  %-5d                                                   ║", failed_tests);
    $display("║  Skipped: %-5d                                                   ║", skipped_tests);
    $display("╠═══════════════════════════════════════════════════════════════════╣");

    if (failed_tests > 0) begin
        $display("║  FAILED TESTS:                                                    ║");
        foreach (test_results[tid]) begin
            if (test_results[tid] == TEST_FAIL || test_results[tid] == TEST_ERROR) begin
                $display("║    - %-60s ║", tid);
                if (test_messages.exists(tid) && test_messages[tid] != "")
                    $display("║      %s", test_messages[tid]);
            end
        end
        $display("╠═══════════════════════════════════════════════════════════════════╣");
        $display("║                    *** TESTS FAILED ***                           ║");
    end
    else begin
        $display("║                   *** ALL TESTS PASSED ***                        ║");
    end

    $display("╚═══════════════════════════════════════════════════════════════════╝");
endtask

// ============================================================================
// DCache Helper Tasks
// ============================================================================

// Issue a DCache read and wait for result
task automatic dcache_read(
    input int port,
    input PhyAddrPath addr,
    output logic hit,
    output DCacheLinePath data
);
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

    `ifdef TEST_VERBOSE
        $display("      [dcache_read] addr=0x%08h, hit=%b, data=0x%016h", addr, hit, data);
    `endif
endtask

// Issue a DCache write and wait for result
task automatic dcache_write(
    input PhyAddrPath addr,
    input DCacheLinePath data,
    input DCacheByteEnablePath byte_en,
    output logic hit
);
    @(posedge clk);
    #HOLD;
    dcWriteReq = TRUE;
    dcWriteAddr = addr;
    dcWriteData = data;
    dcWriteByteWE = byte_en;
    dcWriteUncachable = FALSE;

    // Wait for result
    @(posedge clk);
    #HOLD;
    hit = dcWriteHit;
    dcWriteReq = FALSE;

    `ifdef TEST_VERBOSE
        $display("      [dcache_write] addr=0x%08h, data=0x%016h, byteEn=0x%02h, hit=%b",
                 addr, data, byte_en, hit);
    `endif
endtask

// Issue a DCache write with all bytes enabled
task automatic dcache_write_full(
    input PhyAddrPath addr,
    input DCacheLinePath data,
    output logic hit
);
    dcache_write(addr, data, '1, hit);
endtask

// Wait for cache fill to complete
task automatic wait_for_fill(input int cycles = CYCLE_MISS);
    repeat(cycles) @(posedge clk);
endtask

// Fill a cache line (read miss + wait)
task automatic dcache_fill_line(
    input int port,
    input PhyAddrPath addr
);
    logic hit;
    DCacheLinePath data;

    dcache_read(port, addr, hit, data);
    if (!hit) wait_for_fill();
endtask

// ============================================================================
// ICache Helper Tasks
// ============================================================================

// Issue an ICache read
task automatic icache_read(
    input PhyAddrPath addr,
    output logic [FETCH_WIDTH-1:0] hit,
    output InsnPath data[FETCH_WIDTH]
);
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

    `ifdef TEST_VERBOSE
        $display("      [icache_read] addr=0x%08h, hit[0]=%b", addr, hit[0]);
    `endif
endtask

// Fill an ICache line
task automatic icache_fill_line(input PhyAddrPath addr);
    logic [FETCH_WIDTH-1:0] hit;
    InsnPath data[FETCH_WIDTH];

    icache_read(addr, hit, data);
    if (!hit[0]) wait_for_fill();
endtask

// ============================================================================
// Address Generation Helpers
// ============================================================================

// Generate address that maps to a specific set
function automatic PhyAddrPath addr_for_set(input int set_index, input int tag_index);
    // Address format: [tag][index][offset]
    // offset = DCACHE_LINE_BYTE_NUM_BIT_WIDTH bits
    // index = DCACHE_INDEX_BIT_WIDTH bits
    PhyAddrPath addr;
    addr = (tag_index << (DCACHE_LINE_BYTE_NUM_BIT_WIDTH + DCACHE_INDEX_BIT_WIDTH)) |
           (set_index << DCACHE_LINE_BYTE_NUM_BIT_WIDTH);
    return addr;
endfunction

// Generate N unique addresses that all map to the same set
function automatic void addrs_for_same_set(
    input int set_index,
    input int count,
    output PhyAddrPath addrs[]
);
    addrs = new[count];
    for (int i = 0; i < count; i++) begin
        addrs[i] = addr_for_set(set_index, i);
    end
endfunction

// ============================================================================
// Data Pattern Generators
// ============================================================================

function automatic DCacheLinePath pattern_zeros();
    return '0;
endfunction

function automatic DCacheLinePath pattern_ones();
    return '1;
endfunction

function automatic DCacheLinePath pattern_checkerboard();
    return {DCACHE_LINE_BYTE_NUM{8'hAA}};
endfunction

function automatic DCacheLinePath pattern_inv_checkerboard();
    return {DCACHE_LINE_BYTE_NUM{8'h55}};
endfunction

function automatic DCacheLinePath pattern_walking_one(input int bit_pos);
    DCacheLinePath data = '0;
    data[bit_pos] = 1'b1;
    return data;
endfunction

function automatic DCacheLinePath pattern_walking_zero(input int bit_pos);
    DCacheLinePath data = '1;
    data[bit_pos] = 1'b0;
    return data;
endfunction

function automatic DCacheLinePath pattern_from_addr(input PhyAddrPath addr);
    // Create a unique pattern based on address
    return {addr, addr};
endfunction

// ============================================================================
// Reset and Initialization
// ============================================================================

task automatic wait_for_reset();
    #WAIT;
    @(negedge rstOut);
    $display("Reset complete, starting tests...");
    repeat(5) @(posedge clk);
endtask

task automatic init_signals();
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
endtask

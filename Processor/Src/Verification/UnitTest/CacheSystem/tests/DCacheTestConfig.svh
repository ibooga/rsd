// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache Test Configuration
//
// Enable/disable test groups via +define+ flags at compile time.
// Example: xrun +define+TEST_GROUP_MULTIWAY +define+TEST_GROUP_WRITEBACK ...
//

// ============================================================================
// Convenience macros
// ============================================================================

// Enable everything (must come first so TEST_DCACHE_ALL etc. are defined before checked)
`ifdef TEST_ALL
    `define TEST_DCACHE_ALL
    `define TEST_ICACHE_ALL
    `define TEST_CONTENTION_ALL
`endif

// Enable all DCache tests
`ifdef TEST_DCACHE_ALL
    `define TEST_GROUP_DCACHE_BASIC
    `define TEST_GROUP_DCACHE_MULTIWAY
    `define TEST_GROUP_DCACHE_WRITEBACK
    `define TEST_GROUP_DCACHE_BYTEENABLE
    `define TEST_GROUP_DCACHE_MSHR
    `define TEST_GROUP_DCACHE_STRESS
    `define TEST_GROUP_DCACHE_INTEGRITY
    `define TEST_GROUP_DCACHE_TIMING
`endif

// Enable all ICache tests
`ifdef TEST_ICACHE_ALL
    `define TEST_GROUP_ICACHE_BASIC
`endif

// Enable all contention tests (requires both caches)
`ifdef TEST_CONTENTION_ALL
    `define TEST_GROUP_CONTENTION
`endif

// ============================================================================
// Default test groups (enabled when no specific groups are selected)
// ============================================================================

// Check if any test group is explicitly enabled
`ifdef TEST_GROUP_DCACHE_BASIC
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_DCACHE_MULTIWAY
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_DCACHE_WRITEBACK
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_DCACHE_BYTEENABLE
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_DCACHE_MSHR
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_DCACHE_STRESS
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_DCACHE_INTEGRITY
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_DCACHE_TIMING
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_ICACHE_BASIC
    `define HAVE_EXPLICIT_TEST_GROUP
`endif
`ifdef TEST_GROUP_CONTENTION
    `define HAVE_EXPLICIT_TEST_GROUP
`endif

// If no explicit test group is enabled, enable basic tests by default
`ifndef HAVE_EXPLICIT_TEST_GROUP
    `define TEST_GROUP_DCACHE_BASIC
    `define TEST_GROUP_ICACHE_BASIC
    `define TEST_GROUP_CONTENTION
`endif

// ============================================================================
// Test timing parameters
// ============================================================================

// Cycles to wait for cache miss to complete (adjust based on memory latency)
parameter CYCLE_MISS = 30;
parameter CYCLE_MISS_WITH_REPLACE = 40;

// Cycles between rapid requests in stress tests
parameter CYCLE_RAPID = 2;

// ============================================================================
// Test verbosity control
// ============================================================================

// Define TEST_VERBOSE for detailed per-operation output
// `define TEST_VERBOSE

// Define TEST_QUIET to suppress individual test PASS messages (only show FAIL)
// `define TEST_QUIET

// ============================================================================
// Test group descriptions (for documentation)
// ============================================================================
//
// TEST_GROUP_DCACHE_BASIC     - Basic read/write/hit/miss (D1-D5)
// TEST_GROUP_DCACHE_MULTIWAY  - Multi-way filling and replacement (D6-D10)
// TEST_GROUP_DCACHE_WRITEBACK - Write-back on eviction (D11-D14)
// TEST_GROUP_DCACHE_BYTEENABLE- Partial writes with byte enables (D15-D20)
// TEST_GROUP_DCACHE_MSHR      - MSHR behavior and capacity (D21-D26)
// TEST_GROUP_DCACHE_STRESS    - Rapid/sequential access patterns (D35-D40)
// TEST_GROUP_DCACHE_INTEGRITY - Data pattern verification (D46-D52)
// TEST_GROUP_DCACHE_TIMING    - Pipeline timing contracts (T1-T12)
// TEST_GROUP_ICACHE_BASIC     - Basic ICache tests (I1-I4)
// TEST_GROUP_CONTENTION       - I$/D$ simultaneous access (C1-C5)
//

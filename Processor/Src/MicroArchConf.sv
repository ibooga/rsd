// Copyright 2021- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


package MicroArchConf;

// ---- Front-end
// Fetch width (instructions). This parameter is configurable.
localparam CONF_FETCH_WIDTH = 2;

// These parameters cannot be changed and currently must be equal to FETCH_WIDTH.
localparam CONF_DECODE_WIDTH = CONF_FETCH_WIDTH;      // Decode width
localparam CONF_RENAME_WIDTH = CONF_FETCH_WIDTH;      // Rename width
localparam CONF_DISPATCH_WIDTH = CONF_FETCH_WIDTH;    // Dispatch width


// ---- Commit
// Commit width (instructions). This parameter is configurable.
// must be equal or larger than RENAME_WIDTH (FETCH_WIDTH) for recovery
localparam CONF_COMMIT_WIDTH = 2;     


// --- Back-end
// The number of physical registers
// INT and FP must be the same at present.
localparam CONF_PSCALAR_NUM = 64;
localparam CONF_PSCALAR_FP_NUM = 64;

// The number of issue-queue entries
localparam CONF_ISSUE_QUEUE_ENTRY_NUM = 16;

// The number of active-list (ROB: reorder buffer) entries
localparam CONF_ACTIVE_LIST_ENTRY_NUM = 64;

// The number of replay-queue entries
localparam CONF_REPLAY_QUEUE_ENTRY_NUM = 20;

// The following macros can be defined from outside this file.
//  (e.g., CoreSources.mk or SynthesisMacros.sv)
// * RSD_MARCH_INT_ISSUE_WIDTH=N:       Set integer issue width to N
// * RSD_MARCH_UNIFIED_MULDIV_MEM_PIPE: Integrate mul/div to a memory pipe
// * RSD_MARCH_UNIFIED_LDST_MEM_PIPE:   Use unified LS/ST pipeline

// The issue width of integer pipelines.
// CONF_INT_ISSUE_WIDTH must be 1 or 2
`ifdef RSD_MARCH_INT_ISSUE_WIDTH
    localparam CONF_INT_ISSUE_WIDTH =`RSD_MARCH_INT_ISSUE_WIDTH;
`else
    localparam CONF_INT_ISSUE_WIDTH = 2;
`endif

// The issue width of complex pipelines.
// CONF_COMPLEX_ISSUE_WIDTH must be zero or one and cannot be changed manually.
`ifdef RSD_MARCH_UNIFIED_MULDIV_MEM_PIPE
    localparam CONF_COMPLEX_ISSUE_WIDTH = 0;
`else
    localparam CONF_COMPLEX_ISSUE_WIDTH = 1;
`endif

// The issue width of memory pipelines.
// These parameters cannot be changed manually.
localparam CONF_LOAD_ISSUE_WIDTH = 1;       // must be 1
localparam CONF_STORE_ISSUE_WIDTH = 1;      // must be 1
`ifdef RSD_MARCH_UNIFIED_LDST_MEM_PIPE
    localparam CONF_MEM_ISSUE_WIDTH = 1;
    localparam CONF_STORE_ISSUE_LANE_BEGIN = 0;   // Load and store share the same lane
`else
    localparam CONF_MEM_ISSUE_WIDTH = 2;
    localparam CONF_STORE_ISSUE_LANE_BEGIN = CONF_LOAD_ISSUE_WIDTH;    // Store uses a dedicated lane
`endif

// The issue width of fp pipelines.
`ifdef RSD_MARCH_FP_PIPE
    localparam CONF_FP_ISSUE_WIDTH = 1;
`else
    localparam CONF_FP_ISSUE_WIDTH = 0;
`endif

// --- Load store unit
// These parameters must be a power of two.
localparam CONF_LOAD_QUEUE_ENTRY_NUM = 16;  // The size of a load queue
localparam CONF_STORE_QUEUE_ENTRY_NUM = 16; // The size of a store queue

// --- Predictors
// Branch predictor
localparam CONF_BTB_ENTRY_NUM = 1024;
localparam CONF_PHT_ENTRY_NUM = 2048;
localparam CONF_BRANCH_GLOBAL_HISTORY_BIT_WIDTH = 10;   // Global history length for g-share 

// Memory dependency predictor
localparam CONF_MDT_ENTRY_NUM = 1024;   // The number of prediction table entries.


// --- D-cache
// Total capacity = CONF_DCACHE_WAY_NUM * rows * CONF_DCACHE_LINE_BYTE_NUM
// The number of ways in a single set
// This parameter must be a power of two. 1 is OK.
localparam CONF_DCACHE_WAY_NUM = 8;

// The cache-geometry parameters below are build-overridable for the
// configuration matrix (Scripts/run_test_matrix.sh) and the dimension
// study: pass +define+RSD_CONF_<NAME>=<value> via RSD_EXTRA_CFG.

// FA mode (RSD_USE_FA_DCACHE): row count is CONF_DCACHE_FA_ROW_NUM.
//   Supports non-power-of-2 values. Searched one row per cycle.
//   Total entries = WAY_NUM * FA_ROW_NUM
//   Search latency = FA_ROW_NUM cycles
`ifdef RSD_CONF_DCACHE_FA_ROW_NUM
localparam CONF_DCACHE_FA_ROW_NUM = `RSD_CONF_DCACHE_FA_ROW_NUM;
`else
localparam CONF_DCACHE_FA_ROW_NUM = 8;  // 8x8: 64 entries, 8-cycle search
`endif

// SA mode: row count is 2^CONF_DCACHE_INDEX_BIT_WIDTH (power-of-2 only).
`ifdef RSD_CONF_DCACHE_INDEX_BIT_WIDTH
localparam CONF_DCACHE_INDEX_BIT_WIDTH = `RSD_CONF_DCACHE_INDEX_BIT_WIDTH;
`else
localparam CONF_DCACHE_INDEX_BIT_WIDTH = 6;  // 64 sets (standard SA)
`endif

// FA victim policy: 0 = tree-PLRU (phantom-clamped), 1 = LFSR-randomized
// (closes the eviction/recency channel; the leakage-vs-hit-rate
// experiment axis).
`ifdef RSD_CONF_DCACHE_FA_POLICY_RANDOM
localparam CONF_DCACHE_FA_POLICY_RANDOM = `RSD_CONF_DCACHE_FA_POLICY_RANDOM;
`else
localparam CONF_DCACHE_FA_POLICY_RANDOM = 0;
`endif

// HYB mode: physical depth of the narrow (SA-only) tag SRAM.
// The narrow region NEEDS exactly (2^INDEX_BIT_WIDTH - FA_ROW_NUM) rows
// (56 here); this parameter is the INSTANTIATED depth, chosen from the
// macro shapes that actually exist. 64 = the proven TSDN28HPCPUHDB64X14
// shape (8 idle rows of padding). Set to the exact need (56) once a
// 56x14 macro is compiled — depth legality must be probed on biaseda
// (HybDCache_TwoRegion_Design.md §10). Must be >= the need; simulation
// works at any value.
`ifdef RSD_CONF_DCACHE_NARROW_TAG_DEPTH
localparam CONF_DCACHE_NARROW_TAG_DEPTH = `RSD_CONF_DCACHE_NARROW_TAG_DEPTH;
`else
// Default: full SA depth — the always-safe padding at any geometry.
localparam CONF_DCACHE_NARROW_TAG_DEPTH = 1 << CONF_DCACHE_INDEX_BIT_WIDTH;
`endif

// Line size. This parameter must be a power of two.
localparam CONF_DCACHE_LINE_BYTE_NUM = 8;     

// The number of MSHR entries.
`ifdef RSD_CONF_DCACHE_MSHR_NUM
localparam CONF_DCACHE_MSHR_NUM = `RSD_CONF_DCACHE_MSHR_NUM;
`else
localparam CONF_DCACHE_MSHR_NUM = 2;
`endif   


// --- I-cache
// The number of ways in a single set
// This parameter must be a power of two. It must be larger than 1.
localparam CONF_ICACHE_WAY_NUM = 2;

// The number of index bits
localparam CONF_ICACHE_INDEX_BIT_WIDTH = 9 - $clog2(CONF_ICACHE_WAY_NUM);

// Line size. This parameter must be a power of two.
localparam CONF_ICACHE_LINE_BYTE_NUM = 8;    // Line size


endpackage : MicroArchConf


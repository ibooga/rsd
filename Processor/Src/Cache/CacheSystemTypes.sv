// Copyright 2020- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.


// The HybDCache modules serve two builds:
//   RSD_USE_HYB_DCACHE - hybrid SA/FA cache with mcachectl mode switching
//   RSD_USE_FA_DCACHE  - pure-FA cache: the same modules with FA forced at
//                        reset and mode switching disabled (thin wrapper)
// RSD_HYB_DCACHE_COMPILE is defined whenever those modules must compile.
`ifdef RSD_USE_HYB_DCACHE
    `define RSD_HYB_DCACHE_COMPILE
`elsif RSD_USE_FA_DCACHE
    `define RSD_HYB_DCACHE_COMPILE
`endif

package CacheSystemTypes;

    import MicroArchConf::*;
    import BasicTypes::*;
    import MemoryMapTypes::*;
    import ActiveListIndexTypes::*;

    //
    // --- DCache
    //

    // Main cache parameters.
    // The remaining cache parameters must be fixed or calculated by the following
    // parameters.
    localparam DCACHE_WAY_NUM = CONF_DCACHE_WAY_NUM;                 // The number of ways in a single set
    localparam DCACHE_FA_POLICY_RANDOM = CONF_DCACHE_FA_POLICY_RANDOM;  // FA victim policy (0=PLRU, 1=random)
    localparam DCACHE_LINE_BYTE_NUM = CONF_DCACHE_LINE_BYTE_NUM;     // Line size
    localparam MSHR_NUM = CONF_DCACHE_MSHR_NUM;                      // The number of MSHR entries.

    // Index (row) count and bit width.
    // SA mode: row count is 2^INDEX_BIT_WIDTH (must be power of 2).
    // FA mode: row count is CONF_DCACHE_FA_ROW_NUM (supports non-power-of-2).
    // HYB mode: arrays sized by SA (the larger), FA uses a subset of rows.
`ifdef RSD_USE_HYB_DCACHE
    // Hybrid: SA dimensions set the physical array size, FA uses a subset.
    localparam DCACHE_INDEX_BIT_WIDTH = CONF_DCACHE_INDEX_BIT_WIDTH;
    localparam DCACHE_INDEX_NUM = 1 << DCACHE_INDEX_BIT_WIDTH;
    localparam DCACHE_FA_ROW_NUM = CONF_DCACHE_FA_ROW_NUM;
    // Instantiated depth of the narrow (SA-only) tag SRAM; >= the need
    // (INDEX_NUM - FA_ROW_NUM), padded up to an existing macro shape.
    localparam DCACHE_NARROW_TAG_DEPTH = CONF_DCACHE_NARROW_TAG_DEPTH;
    // FA row count must not exceed SA row count (physical array depth)
    // (static check via generate-if; initial assert not supported by Verilator)
`elsif RSD_USE_FA_DCACHE
    localparam DCACHE_INDEX_NUM = CONF_DCACHE_FA_ROW_NUM;
    localparam DCACHE_INDEX_BIT_WIDTH = (DCACHE_INDEX_NUM > 1) ? $clog2(DCACHE_INDEX_NUM) : 0;
    localparam DCACHE_FA_ROW_NUM = CONF_DCACHE_FA_ROW_NUM;
    localparam DCACHE_NARROW_TAG_DEPTH = 1;  // No narrow region (pure FA)
`else
    localparam DCACHE_INDEX_BIT_WIDTH = CONF_DCACHE_INDEX_BIT_WIDTH;
    localparam DCACHE_INDEX_NUM = 1 << DCACHE_INDEX_BIT_WIDTH;
    localparam DCACHE_FA_ROW_NUM = 0;  // Not used in SA-only mode
    localparam DCACHE_NARROW_TAG_DEPTH = 1;  // Not used in SA-only mode
`endif
    // Minimum 1-bit to avoid 0-width type when INDEX_BIT_WIDTH = 0
    localparam DCACHE_INDEX_PATH_WIDTH = (DCACHE_INDEX_BIT_WIDTH > 0) ? DCACHE_INDEX_BIT_WIDTH : 1;
    typedef logic [DCACHE_INDEX_PATH_WIDTH-1:0] DCacheIndexPath;

    // The number of the ports of tag/data array.
    localparam DCACHE_ARRAY_PORT_NUM = 2;    // This parameter must be fixed to 2 because block ram has 2 ports.
    localparam DCACHE_ARRAY_PORT_NUM_BIT_WIDTH = $clog2(DCACHE_ARRAY_PORT_NUM);
    typedef logic [DCACHE_ARRAY_PORT_NUM_BIT_WIDTH-1 : 0] DCacheArrayPortIndex;

    // Line size
    localparam DCACHE_LINE_BYTE_NUM_BIT_WIDTH = $clog2(DCACHE_LINE_BYTE_NUM);
    localparam DCACHE_LINE_BIT_WIDTH = DCACHE_LINE_BYTE_NUM * 8;
    typedef logic [DCACHE_LINE_BIT_WIDTH-1:0] DCacheLinePath;
    typedef logic [DCACHE_LINE_BYTE_NUM-1:0] DCacheByteEnablePath;

    // Tag bits
    // HYB/FA mode: tag = full address minus line offset (wider, for FA addressing)
    // SA-only mode: tag = address minus index minus line offset (narrower)
`ifdef RSD_USE_HYB_DCACHE
    // Hybrid: use FA-width tag to accommodate both controllers.
    // SA controller compares only the lower DCACHE_SA_TAG_BIT_WIDTH bits.
    localparam DCACHE_TAG_BIT_WIDTH =
        PHY_ADDR_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH;
    localparam DCACHE_SA_TAG_BIT_WIDTH =
        PHY_ADDR_WIDTH - DCACHE_INDEX_BIT_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH;
`elsif RSD_USE_FA_DCACHE
    localparam DCACHE_TAG_BIT_WIDTH =
        PHY_ADDR_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH;
    // The SA controller still compiles in the pure-FA build (it is never
    // activated); give it a well-formed tag width for the FA geometry.
    localparam DCACHE_SA_TAG_BIT_WIDTH =
        PHY_ADDR_WIDTH - DCACHE_INDEX_BIT_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH;
`else
    localparam DCACHE_TAG_BIT_WIDTH =
        PHY_ADDR_WIDTH - DCACHE_INDEX_BIT_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH;
    localparam DCACHE_SA_TAG_BIT_WIDTH = DCACHE_TAG_BIT_WIDTH;
`endif
    typedef logic [DCACHE_TAG_BIT_WIDTH-1:0] DCacheTagPath;

    // Tag+Index bits
    typedef logic [PHY_ADDR_WIDTH-DCACHE_LINE_BYTE_NUM_BIT_WIDTH-1:0] DCacheLineAddr;

    typedef struct packed {
        logic valid;
        DCacheTagPath tag;
    } DCacheTagValidPath;

    // A signal path for a way number
    localparam DCACHE_WAY_BIT_NUM = (DCACHE_WAY_NUM != 1) ? $clog2(DCACHE_WAY_NUM) : 1;
    typedef logic [DCACHE_WAY_BIT_NUM-1:0] DCacheWayPath;

    // Tree LRU information
    // Each bit represents a node in a binary tree
    // (DCACHE_WAY_NUM - 1) bits are necessary. 
    // DCACHE_TREE_LRU_STATE_BIT_NUM = sum(1+2+4...W/2) = W-1
    localparam DCACHE_TREE_LRU_STATE_BIT_NUM = (DCACHE_WAY_NUM - 1) > 0 ? (DCACHE_WAY_NUM - 1) : 1;
    typedef logic [DCACHE_TREE_LRU_STATE_BIT_NUM-1:0] DCacheTreeLRU_StatePath;

    // FA type definitions — needed for FA-only and HYB modes.
    // In SA-only mode, these are not defined.
`ifdef RSD_USE_FA_DCACHE
    // Total FA entries and global entry ID
    localparam FADCACHE_TOTAL_ENTRIES = DCACHE_WAY_NUM * DCACHE_INDEX_NUM;
    localparam FADCACHE_ENTRY_BIT_NUM = (FADCACHE_TOTAL_ENTRIES > 1) ? $clog2(FADCACHE_TOTAL_ENTRIES) : 1;
    typedef logic [FADCACHE_ENTRY_BIT_NUM-1:0] FaDCacheEntryPath;
    localparam FADCACHE_TOTAL_ENTRIES_POW2 = 1 << FADCACHE_ENTRY_BIT_NUM;
    localparam FADCACHE_GLOBAL_LRU_BIT_NUM = (FADCACHE_TOTAL_ENTRIES_POW2 > 1) ? (FADCACHE_TOTAL_ENTRIES_POW2 - 1) : 1;
    typedef logic [FADCACHE_GLOBAL_LRU_BIT_NUM-1:0] FaDCacheGlobalLRU_StatePath;
`elsif RSD_USE_HYB_DCACHE
    // HYB mode: FA entries = WAY_NUM × FA_ROW_NUM (subset of physical arrays)
    localparam FADCACHE_TOTAL_ENTRIES = DCACHE_WAY_NUM * DCACHE_FA_ROW_NUM;
    localparam FADCACHE_ENTRY_BIT_NUM = (FADCACHE_TOTAL_ENTRIES > 1) ? $clog2(FADCACHE_TOTAL_ENTRIES) : 1;
    typedef logic [FADCACHE_ENTRY_BIT_NUM-1:0] FaDCacheEntryPath;
    localparam FADCACHE_TOTAL_ENTRIES_POW2 = 1 << FADCACHE_ENTRY_BIT_NUM;
    localparam FADCACHE_GLOBAL_LRU_BIT_NUM = (FADCACHE_TOTAL_ENTRIES_POW2 > 1) ? (FADCACHE_TOTAL_ENTRIES_POW2 - 1) : 1;
    typedef logic [FADCACHE_GLOBAL_LRU_BIT_NUM-1:0] FaDCacheGlobalLRU_StatePath;
`endif

    // Subset of index for MSHR identifier in ReplayQueue
    // This value MUST be less than or equal to DCACHE_INDEX_BIT_WIDTH.
    localparam DCACHE_INDEX_SUBSET_BIT_WIDTH = DCACHE_INDEX_BIT_WIDTH;
    // Minimum 1-bit to avoid 0-width type when INDEX_BIT_WIDTH = 0
    localparam DCACHE_INDEX_SUBSET_PATH_WIDTH = (DCACHE_INDEX_SUBSET_BIT_WIDTH > 0) ? DCACHE_INDEX_SUBSET_BIT_WIDTH : 1;
    typedef logic [DCACHE_INDEX_SUBSET_PATH_WIDTH-1:0] DCacheIndexSubsetPath;

    // Memory Access Serial
    // 同時にoutstanding可能なリードトランザクションの最大数を決める
    // D-Cacheからの要求の最大数はMSHR_NUM，I-Cacheからの要求は1，最大要求数はMSHR_NUM+1となる
    // 今後I-Cacheからの同時発行可能な要求数を増やすのであればここを変更
    // NOTE: if you modify this value, you need to modify 
    // MEMORY_AXI4_READ_ID_WIDTH in SysDeps/XilinxMacros.vh
    localparam MEM_ACCESS_SERIAL_BIT_SIZE = $clog2( MSHR_NUM+1 );
    typedef logic [MEM_ACCESS_SERIAL_BIT_SIZE-1 : 0] MemAccessSerial;

    // 同時にoutstanding可能なライトトランザクションの最大数を決める
    // D-Cacheからの要求の最大数はMSHR_NUMなので，最大要求数もMSHR_NUMとなる
    // NOTE: if you modify this value, you need to modify 
    // MEMORY_AXI4_WRITE_ID_WIDTH in SysDeps/XilinxMacros.vh
    localparam MEM_WRITE_SERIAL_BIT_SIZE = $clog2( MSHR_NUM );
    typedef logic [MEM_WRITE_SERIAL_BIT_SIZE-1 : 0] MemWriteSerial;

    //
    // Phase of DCache
    //
    typedef enum logic [1:0]
    {
        DCACHE_PHASE_NORMAL = 0,                // DCache is operating normally.
        DCACHE_PHASE_FLUSH_PROCESSING = 1,      // DCache is flushing.
        DCACHE_PHASE_FLUSH_COMPLETE = 2         // DCache flush is completed, waiting for a completion signal from a manager.
    } DCachePhase;

    //
    // MSHR
    //
    localparam MSHR_NUM_BIT_WIDTH = $clog2(MSHR_NUM);
    typedef logic [MSHR_NUM_BIT_WIDTH-1:0] MSHR_IndexPath;
    typedef logic [MSHR_NUM_BIT_WIDTH:0] MSHR_CountPath;

    // Flush kinds (HybDCache_TwoRegion_Design.md §5.2). FENCE.I always
    // performs the FULL writeback+invalidate walk; mode switches use the
    // direction-specific kinds (TO_SA walks only the FA rows; TO_FA is
    // the full range and, once preservation is enabled, keeps region-N
    // lines valid).
    typedef enum logic [1:0]
    {
        DC_FLUSH_FULL  = 0,
        DC_FLUSH_TO_FA = 1,
        DC_FLUSH_TO_SA = 2
    } DCacheFlushKind;

    typedef enum logic [4:0]
    {
        MSHR_PHASE_INVALID = 0,                   // This entry is invalid

        // For flush
        MSHR_PHASE_FLUSH_VICTIM_REQEUST = 1,        // Read-only: read the victim's tag/data.
        MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG   = 2,  //
        MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA  = 3,  // Receive dirty data.
        MSHR_PHASE_FLUSH_VICTIM_INVALIDATE = 4,     // Invalidate the entry in a separate access.
        // The invalidate must be a separate array access from the victim read:
        // an SRAM macro does not return read data on a write cycle, so a
        // combined write+read access loses the victim (works only on FFs).
        MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM  = 5,  // Victim is written to a main memory.
        MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE = 6, // Wait until victim writeback is complete.
        MSHR_PHASE_FLUSH_CHECK = 7,                 // Check if flush is completed.

        // Victim is read from the cache.
        MSHR_PHASE_VICTIM_REQUEST       = 8,        //
        MSHR_PHASE_VICTIM_RECEIVE_TAG   = 9,        //
        MSHR_PHASE_VICTIM_RECEIVE_DATA  = 10,       // Receive dirty data.
        MSHR_PHASE_VICTIM_WRITE_TO_MEM  = 11,       // Victim is written to a main memory.
        MSHR_PHASE_VICTIM_WRITE_COMPLETE = 12,      // Wait until victim writeback is complete.

        MSHR_PHASE_MISS_MERGE_STORE_DATA = 13,      // Merge the allocator store's data and the fetched line.

        MSHR_PHASE_MISS_READ_MEM_REQUEST = 14,      // Read from a main memory to a cache.
        MSHR_PHASE_MISS_READ_MEM_RECEIVE = 15,      // Read from a main memory to a cache.
        MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM = 16,    // (Uncachable store) Write data to a main memory.
        MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE = 17,  // (Uncachable store) Write data to a main memory.

        // TO_FA keep-valid pass: clear a dirty region-N line's dirty bit
        // WITHOUT invalidating it (dataWE=1, byteWE='0, dirtyIn=0,
        // tagWE=0; the mux steers flush writes to the walked way).
        MSHR_PHASE_FLUSH_DIRTY_CLEAR = 18,

        // FA-mode fill probe (HybDCache_TwoRegion_Design.md §5.3): every
        // cachable FA-mode miss probes region N at the miss's SA index,
        // overlapped with the memory fetch (level-armed line capture),
        // and invalidates a matching preserved SA line so FA dirty
        // evictions can never leave a stale region-N copy.
        MSHR_PHASE_PROBE_REQUEST = 19,              // Read region-N tags at the SA index.
        MSHR_PHASE_PROBE_RECEIVE_TAG = 20,          // Compare; find the matching way.
        MSHR_PHASE_PROBE_INVALIDATE = 21,           // Unconditional write access; tagWE only on match.

        // MSHR_PHASE_MISS_WRITE_CACHE_REQUEST and MSHR_PHASE_MISS_HANDLING_COMPLETE
        // must be the highest numbers in the following order.
        MSHR_PHASE_MISS_WRITE_CACHE_REQUEST = 22,   // (Cachable load/store) Write data to a cache.
        MSHR_PHASE_MISS_HANDLING_COMPLETE = 23

    } MSHR_Phase;

    typedef struct packed   // MissStatusHandlingRegister;
    {
        logic valid;

        MSHR_Phase phase;

        logic victimDirty;
        logic victimValid;
        logic victimReceived;
        PhyAddrPath victimAddr;

        // タグアレイからタグがよめたタイミングではまだ追い出すウェイの確定ができないため
        // 全て持っておく
        DCacheTagPath   [DCACHE_WAY_NUM-1 : 0] tagDataOut;
        logic           [DCACHE_WAY_NUM-1 : 0] tagValidOut;

        logic newValid;
        PhyAddrPath newAddr;

        MemAccessSerial memSerial; // Read request serial
        MemWriteSerial memWSerial; // Write request serial

        // Line data is shared by "new" and "victim".
        DCacheLinePath line;

        // Level-armed memory-result capture: cleared when the line fetch
        // is accepted (serial assigned), set by the FIRST serial match in
        // any subsequent phase (first-match-wins — the 2-bit serial is
        // shared with the ICache and wraps at 4 read-acks; memory read
        // returns are in-order, so the first match is this MSHR's own).
        // Lets the probe phases run under the memory shadow without
        // losing the one-cycle memAccessResult pulse.
        logic lineArrived;

        // FA fill probe: matching region-N way found by PROBE_RECEIVE_TAG.
        logic probeMatchValid;
        DCacheWayPath probeMatchWay;

        // An MSHR entry can be invalid when
        // its allocator is load and has bypassed data.
        logic canBeInvalid;

        // A load that allocates n MSHR entry is flushed.
        logic isAllocatorLoadFlushed;

        // An MSHR entry which has been allocated by store must integrate the store's data into a fetched cache line.
        logic isAllocatedByStore;

        // TRUE if this is uncachable access.
        logic isUncachable;

        // An MSHR entry which is indicating the way to be evicted in DCache.
        DCacheWayPath evictWay;
        DCacheIndexPath evictRow;  // FA mode: row of evicted entry

        // For flush
        DCacheIndexPath flushIndex;
        DCacheWayPath flushWay;    // FA mode: current way during flush iteration

        // AL Ptr info to release MSHR entry when allocator load is flushed
         ActiveListIndexPath activeListPtr;
    } MissStatusHandlingRegister;

    typedef struct packed   // DCachePortMultiplexerIn
    {
        DCacheIndexPath indexIn;

        logic           tagWE;
        DCacheTagPath   tagDataIn;
        logic           tagValidIn;

        logic                   dataWE_OnTagHit;
        logic                   dataWE;
        DCacheLinePath          dataDataIn;
        DCacheByteEnablePath    dataByteWE;
        logic                   dataDirtyIn;

        // To notify DCache which way will be evicted.
        DCacheWayPath   evictWay;

        // If this signal is asserted, this request is one from MSHR to evict a line.
        logic           isVictimEviction;
        // For flush
        logic           isFlushReq;
        // FA fill probe accesses (HybDCache_TwoRegion_Design.md §5.3).
        // Two flags, not one: the read (isProbeReq) is a collision-window
        // READ VICTIM; the invalidate (isProbeInv) counts as a same-index
        // WRITER for window W1 unconditionally — keyed on the access, not
        // on its (match-dependent, secret) tagWE.
        logic           isProbeReq;
        logic           isProbeInv;
    } DCachePortMultiplexerIn;

    typedef struct packed   // DCachePortMultiplexerTagOut
    {
        DCacheTagPath   [DCACHE_WAY_NUM-1 : 0] tagDataOut;
        logic           [DCACHE_WAY_NUM-1 : 0] tagValidOut;
        logic           tagHit;

        logic           mshrConflict;
        logic           mshrAddrHit;
        MSHR_IndexPath  mshrAddrHitMSHRID;
        logic           mshrReadHit;
        DCacheLinePath  mshrReadData;
    } DCachePortMultiplexerTagOut;

    typedef struct packed   // DCachePortMultiplexerDataOut
    {
        DCacheLinePath  dataDataOut;
        logic           dataDirtyOut;
        // Data Array 読み出しと同じタイミングで置き換え対象が取れるので
        // マルチプレクサで選択するためにここで出しておく
        DCacheTreeLRU_StatePath replDataOut;
    } DCachePortMultiplexerDataOut;

    typedef struct packed   // MemoryPortMultiplexerIn
    {
        PhyAddrPath addr;
        DCacheLinePath data;
        logic we;
    } MemoryPortMultiplexerIn;

    typedef struct packed   // MemoryPortMultiplexerOut
    {
        logic ack;              // Request is accepted or not.
        MemAccessSerial serial; // Request serial
        MemWriteSerial wserial; // Request serial
    } MemoryPortMultiplexerOut;


    // ports
    // Read: for load[LOAD_ISSUE_WIDTH], for store(commit), read victim[MSHR_NUM]
    // Write: WriteNew[MSHR_NUM];
    localparam DCACHE_LSU_READ_PORT_NUM = LOAD_ISSUE_WIDTH;
    localparam DCACHE_LSU_WRITE_PORT_NUM = 1;       // +1 for store commit.
    localparam DCACHE_LSU_PORT_NUM = DCACHE_LSU_READ_PORT_NUM + DCACHE_LSU_WRITE_PORT_NUM;

    localparam DCACHE_LSU_READ_PORT_BEGIN  = 0;
    localparam DCACHE_LSU_WRITE_PORT_BEGIN = DCACHE_LSU_READ_PORT_NUM;

    localparam DCACHE_MUX_PORT_NUM = DCACHE_LSU_PORT_NUM + MSHR_NUM;

    typedef logic [$clog2(DCACHE_MUX_PORT_NUM)-1:0] DCacheMuxPortIndexPath;


    //
    // --- ICache
    //

    // Main cache parameters.
    // The remaining cache parameters must be fixed or calculated by the following
    // parameters.
    localparam ICACHE_WAY_NUM = CONF_ICACHE_WAY_NUM;           // Way Num
    localparam ICACHE_INDEX_BIT_WIDTH = CONF_ICACHE_INDEX_BIT_WIDTH;   // The number of index bits
    localparam ICACHE_LINE_BYTE_NUM = CONF_ICACHE_LINE_BYTE_NUM;    // Line size

    // Index bits
    localparam ICACHE_INDEX_NUM = 1 << ICACHE_INDEX_BIT_WIDTH;
    typedef logic [ICACHE_INDEX_BIT_WIDTH-1:0] ICacheIndexPath;

    // Line size
    localparam ICACHE_LINE_BYTE_NUM_BIT_WIDTH = $clog2(ICACHE_LINE_BYTE_NUM);
    localparam ICACHE_LINE_BIT_WIDTH = ICACHE_LINE_BYTE_NUM * 8;
    typedef logic [ICACHE_LINE_BIT_WIDTH-1:0] ICacheLinePath;

    // Line as insn list
    localparam ICACHE_LINE_INSN_NUM = ICACHE_LINE_BYTE_NUM / INSN_BYTE_WIDTH;
    typedef logic [$clog2(ICACHE_LINE_INSN_NUM)-1:0] ICacheLineInsnIndexPath;
    typedef logic [$clog2(ICACHE_LINE_INSN_NUM)  :0] ICacheLineInsnCountPath;
    typedef InsnPath [ICACHE_LINE_INSN_NUM-1:0] ICacheLineInsnPath;

    // Tag bits
    localparam ICACHE_TAG_BIT_WIDTH = 
        PHY_ADDR_WIDTH - ICACHE_INDEX_BIT_WIDTH - ICACHE_LINE_BYTE_NUM_BIT_WIDTH;
    typedef logic [ICACHE_TAG_BIT_WIDTH-1:0] ICacheTagPath;

    // Tag+Index bits
    typedef logic [PHY_ADDR_WIDTH - ICACHE_LINE_BYTE_NUM_BIT_WIDTH - 1:0] ICacheLineAddr;

    typedef struct packed {
        logic valid;
        ICacheTagPath tag;
    } ICacheTagValidPath;

    // Way bits
    typedef logic [$clog2(ICACHE_WAY_NUM)-1:0] ICacheWayPath;

    // NRU Access state bits
    // (N-way NRU -> N bits)
    // These bits correspond to the cache way:
    //   if bit[way] == 1 then the way is referenced recently
    typedef logic [ICACHE_WAY_NUM-1:0] NRUAccessStatePath;

    //
    // --- Memory Access
    //
    typedef struct packed {
        logic ack;              // Request is accepted or not.
        MemAccessSerial serial; // Read request serial
        MemWriteSerial wserial; // Write request serial
    } MemAccessReqAck;

    typedef struct packed {
        logic valid;
        logic we;
        PhyAddrPath addr;
        DCacheLinePath data;
    } MemAccessReq;

    typedef struct packed {
        logic valid;
        PhyAddrPath addr;
    } MemReadAccessReq;

    typedef struct packed {
        logic valid;
        MemAccessSerial serial;
        DCacheLinePath data;
    } MemAccessResult;

    typedef struct packed {
        logic valid;
        MemWriteSerial serial;
    } MemAccessResponse;

endpackage

// Copyright 2020- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.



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
    localparam DCACHE_INDEX_BIT_WIDTH = CONF_DCACHE_INDEX_BIT_WIDTH; // The number of index bits
    localparam DCACHE_LINE_BYTE_NUM = CONF_DCACHE_LINE_BYTE_NUM;     // Line size
    localparam MSHR_NUM = CONF_DCACHE_MSHR_NUM;                      // The number of MSHR entries.

    // Index bits
    localparam DCACHE_INDEX_NUM = 1 << DCACHE_INDEX_BIT_WIDTH;
    typedef logic [DCACHE_INDEX_BIT_WIDTH-1:0] DCacheIndexPath;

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
    localparam DCACHE_TAG_BIT_WIDTH = 
        PHY_ADDR_WIDTH - DCACHE_INDEX_BIT_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH;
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

    // Subset of index for MSHR identifier in ReplayQueue
    // This value MUST be less than or equal to DCACHE_INDEX_BIT_WIDTH.
    localparam DCACHE_INDEX_SUBSET_BIT_WIDTH = DCACHE_INDEX_BIT_WIDTH;
    typedef logic [DCACHE_INDEX_SUBSET_BIT_WIDTH-1:0] DCacheIndexSubsetPath;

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

    typedef enum logic [4:0]
    {
        MSHR_PHASE_INVALID = 0,                   // This entry is invalid

        // For flush
        MSHR_PHASE_FLUSH_VICTIM_REQEUST = 1,        //
        MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG   = 2,  //
        MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA  = 3,  // Receive dirty data.
        MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM  = 4,  // Victim is written to a main memory.
        MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE = 5, // Wait until victim writeback is complete.
        MSHR_PHASE_FLUSH_CHECK = 6,                 // Check if flush is completed.

        // Victim is read from the cache.
        MSHR_PHASE_VICTIM_REQUEST       = 7,        //
        MSHR_PHASE_VICTIM_RECEIVE_TAG   = 8,        //
        MSHR_PHASE_VICTIM_RECEIVE_DATA  = 9,        // Receive dirty data.
        MSHR_PHASE_VICTIM_WRITE_TO_MEM  = 10,       // Victim is written to a main memory.
        MSHR_PHASE_VICTIM_WRITE_COMPLETE = 11,      // Wait until victim writeback is complete.

        MSHR_PHASE_MISS_MERGE_STORE_DATA = 12,      // Merge the allocator store's data and the fetched line.

        MSHR_PHASE_MISS_READ_MEM_REQUEST = 13,      // Read from a main memory to a cache.
        MSHR_PHASE_MISS_READ_MEM_RECEIVE = 14,      // Read from a main memory to a cache.
        MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM = 15,    // (Uncachable store) Write data to a main memory.
        MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE = 16,  // (Uncachable store) Write data to a main memory.
        // MSHR_PHASE_MISS_WRITE_CACHE_REQUEST and MSHR_PHASE_MISS_HANDLING_COMPLETE 
        // must be the highest numbers in the following order.
        MSHR_PHASE_MISS_WRITE_CACHE_REQUEST = 17,   // (Cachable load/store) Write data to a cache.
        MSHR_PHASE_MISS_HANDLING_COMPLETE = 18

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

        // For flush
        DCacheIndexPath flushIndex;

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
    // --- SeqDcache (Sequential Fully Associative Data Cache)
    //

    // Main cache parameters from configuration.
    localparam SEQDCACHE_ROW_NUM = CONF_SEQDCACHE_ROW_NUM;
    localparam SEQDCACHE_WAYS_PER_ROW = CONF_SEQDCACHE_WAYS_PER_ROW;
    localparam SEQDCACHE_LINE_BYTE_NUM = CONF_SEQDCACHE_LINE_BYTE_NUM;
    localparam SEQDCACHE_MSHR_NUM = CONF_SEQDCACHE_MSHR_NUM;

    // Total number of cache entries
    localparam SEQDCACHE_ENTRY_NUM = SEQDCACHE_ROW_NUM * SEQDCACHE_WAYS_PER_ROW;

    // Bit widths for addressing
    localparam SEQDCACHE_ROW_BIT_WIDTH = $clog2(SEQDCACHE_ROW_NUM) > 0 ? $clog2(SEQDCACHE_ROW_NUM) : 1;
    localparam SEQDCACHE_WAY_BIT_WIDTH = $clog2(SEQDCACHE_WAYS_PER_ROW) > 0 ? $clog2(SEQDCACHE_WAYS_PER_ROW) : 1;
    localparam SEQDCACHE_ENTRY_BIT_WIDTH = $clog2(SEQDCACHE_ENTRY_NUM) > 0 ? $clog2(SEQDCACHE_ENTRY_NUM) : 1;

    // Line size
    localparam SEQDCACHE_LINE_BYTE_NUM_BIT_WIDTH = $clog2(SEQDCACHE_LINE_BYTE_NUM);
    localparam SEQDCACHE_LINE_BIT_WIDTH = SEQDCACHE_LINE_BYTE_NUM * 8;

    // Tag bits: For fully associative, tag is entire address minus byte offset
    localparam SEQDCACHE_TAG_BIT_WIDTH = PHY_ADDR_WIDTH - SEQDCACHE_LINE_BYTE_NUM_BIT_WIDTH;

    // Type definitions
    typedef logic [SEQDCACHE_ROW_BIT_WIDTH-1:0] SeqDcacheRowPath;
    typedef logic [SEQDCACHE_WAY_BIT_WIDTH-1:0] SeqDcacheWayPath;
    typedef logic [SEQDCACHE_ENTRY_BIT_WIDTH-1:0] SeqDcacheEntryPath;
    typedef logic [SEQDCACHE_TAG_BIT_WIDTH-1:0] SeqDcacheTagPath;
    typedef logic [SEQDCACHE_LINE_BIT_WIDTH-1:0] SeqDcacheLinePath;
    typedef logic [SEQDCACHE_LINE_BYTE_NUM-1:0] SeqDcacheByteEnablePath;

    // Tag+valid structure
    typedef struct packed {
        logic valid;
        SeqDcacheTagPath tag;
    } SeqDcacheTagValidPath;

    // Line address (tag bits only, without byte offset)
    typedef logic [SEQDCACHE_TAG_BIT_WIDTH-1:0] SeqDcacheLineAddr;

    // Port configuration - same as DCache for compatibility
    localparam SEQDCACHE_ARRAY_PORT_NUM = 2;
    localparam SEQDCACHE_ARRAY_PORT_NUM_BIT_WIDTH = $clog2(SEQDCACHE_ARRAY_PORT_NUM);
    typedef logic [SEQDCACHE_ARRAY_PORT_NUM_BIT_WIDTH-1:0] SeqDcacheArrayPortIndex;

    // LSU ports - same as DCache for compatibility
    localparam SEQDCACHE_LSU_READ_PORT_NUM = LOAD_ISSUE_WIDTH;
    localparam SEQDCACHE_LSU_WRITE_PORT_NUM = 1;
    localparam SEQDCACHE_LSU_PORT_NUM = SEQDCACHE_LSU_READ_PORT_NUM + SEQDCACHE_LSU_WRITE_PORT_NUM;

    localparam SEQDCACHE_LSU_READ_PORT_BEGIN = 0;
    localparam SEQDCACHE_LSU_WRITE_PORT_BEGIN = SEQDCACHE_LSU_READ_PORT_NUM;

    localparam SEQDCACHE_MUX_PORT_NUM = SEQDCACHE_LSU_PORT_NUM + SEQDCACHE_MSHR_NUM;
    typedef logic [$clog2(SEQDCACHE_MUX_PORT_NUM)-1:0] SeqDcacheMuxPortIndexPath;

    // MSHR for SeqDcache
    localparam SEQDCACHE_MSHR_NUM_BIT_WIDTH = $clog2(SEQDCACHE_MSHR_NUM) > 0 ? $clog2(SEQDCACHE_MSHR_NUM) : 1;
    typedef logic [SEQDCACHE_MSHR_NUM_BIT_WIDTH-1:0] SeqDcache_MSHR_IndexPath;
    typedef logic [SEQDCACHE_MSHR_NUM_BIT_WIDTH:0] SeqDcache_MSHR_CountPath;

    // Memory access serials for SeqDcache (similar to DCache)
    localparam SEQDCACHE_MEM_ACCESS_SERIAL_BIT_SIZE = $clog2(SEQDCACHE_MSHR_NUM + 1);
    typedef logic [SEQDCACHE_MEM_ACCESS_SERIAL_BIT_SIZE-1:0] SeqDcacheMemAccessSerial;
    localparam SEQDCACHE_MEM_WRITE_SERIAL_BIT_SIZE = $clog2(SEQDCACHE_MSHR_NUM) > 0 ? $clog2(SEQDCACHE_MSHR_NUM) : 1;
    typedef logic [SEQDCACHE_MEM_WRITE_SERIAL_BIT_SIZE-1:0] SeqDcacheMemWriteSerial;

    // SeqDcache phase (same as DCache phase for compatibility)
    typedef enum logic [1:0]
    {
        SEQDCACHE_PHASE_NORMAL = 0,           // SeqDcache is operating normally.
        SEQDCACHE_PHASE_FLUSH_PROCESSING = 1, // SeqDcache is flushing.
        SEQDCACHE_PHASE_FLUSH_COMPLETE = 2    // SeqDcache flush is completed.
    } SeqDcachePhase;

    // Search phase for sequential row search
    typedef enum logic [2:0]
    {
        SEQDCACHE_SEARCH_IDLE = 0,        // No active search
        SEQDCACHE_SEARCH_ACTIVE = 1,      // Searching rows
        SEQDCACHE_SEARCH_HIT = 2,         // Hit found
        SEQDCACHE_SEARCH_MISS = 3,        // All rows searched, no hit
        SEQDCACHE_SEARCH_CONFLICT = 4     // MSHR conflict detected
    } SeqDcacheSearchPhase;

    // MSHR Phase for SeqDcache (reusing DCache MSHR phases)
    typedef enum logic [4:0]
    {
        SEQDCACHE_MSHR_PHASE_INVALID = 0,
        SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_REQUEST = 1,
        SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_RECEIVE_TAG = 2,
        SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_RECEIVE_DATA = 3,
        SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_WRITE_TO_MEM = 4,
        SEQDCACHE_MSHR_PHASE_FLUSH_VICTIM_WRITE_COMPLETE = 5,
        SEQDCACHE_MSHR_PHASE_FLUSH_CHECK = 6,
        SEQDCACHE_MSHR_PHASE_VICTIM_REQUEST = 7,
        SEQDCACHE_MSHR_PHASE_VICTIM_RECEIVE_TAG = 8,
        SEQDCACHE_MSHR_PHASE_VICTIM_RECEIVE_DATA = 9,
        SEQDCACHE_MSHR_PHASE_VICTIM_WRITE_TO_MEM = 10,
        SEQDCACHE_MSHR_PHASE_VICTIM_WRITE_COMPLETE = 11,
        SEQDCACHE_MSHR_PHASE_MISS_MERGE_STORE_DATA = 12,
        SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_REQUEST = 13,
        SEQDCACHE_MSHR_PHASE_MISS_READ_MEM_RECEIVE = 14,
        SEQDCACHE_MSHR_PHASE_UNCACHABLE_WRITE_TO_MEM = 15,
        SEQDCACHE_MSHR_PHASE_UNCACHABLE_WRITE_COMPLETE = 16,
        SEQDCACHE_MSHR_PHASE_MISS_WRITE_CACHE_REQUEST = 17,
        SEQDCACHE_MSHR_PHASE_MISS_HANDLING_COMPLETE = 18
    } SeqDcache_MSHR_Phase;

    // MSHR structure for SeqDcache
    typedef struct packed {
        logic valid;
        SeqDcache_MSHR_Phase phase;

        // Victim information
        logic victimDirty;
        logic victimValid;
        logic victimReceived;
        PhyAddrPath victimAddr;

        // Tag data for the searched entries (in fully associative, we store all tags from the row being evicted)
        SeqDcacheTagPath [SEQDCACHE_WAYS_PER_ROW-1:0] tagDataOut;
        logic [SEQDCACHE_WAYS_PER_ROW-1:0] tagValidOut;

        // New access information
        logic newValid;
        PhyAddrPath newAddr;

        // Memory serials
        SeqDcacheMemAccessSerial memSerial;
        SeqDcacheMemWriteSerial memWSerial;

        // Cache line data
        SeqDcacheLinePath line;

        // State tracking
        logic canBeInvalid;
        logic isAllocatorLoadFlushed;
        logic isAllocatedByStore;
        logic isUncachable;

        // Eviction target (global entry index for FIFO)
        SeqDcacheEntryPath evictEntry;

        // For flush operations
        SeqDcacheEntryPath flushEntry;

        // Active list pointer for flush tracking
        ActiveListIndexPath activeListPtr;
    } SeqDcacheMissStatusHandlingRegister;

    // Port multiplexer input structure for SeqDcache
    typedef struct packed {
        SeqDcacheEntryPath entryIn;        // Target entry (for writes)
        logic tagWE;                        // Tag write enable
        SeqDcacheTagPath tagDataIn;        // Tag to write
        logic tagValidIn;                   // Valid bit to write
        logic dataWE_OnTagHit;              // Write data only on tag hit
        logic dataWE;                       // Write data unconditionally
        SeqDcacheLinePath dataDataIn;      // Data to write
        SeqDcacheByteEnablePath dataByteWE; // Byte write enables
        logic dataDirtyIn;                  // Dirty bit to write
        SeqDcacheEntryPath evictEntry;     // Entry to evict (from FIFO)
        logic isVictimEviction;             // Reading victim for eviction
        logic isFlushReq;                   // Flush request
    } SeqDcachePortMultiplexerIn;

    // Tag output structure for SeqDcache
    typedef struct packed {
        SeqDcacheTagPath [SEQDCACHE_WAYS_PER_ROW-1:0] tagDataOut;  // Tags from current row
        logic [SEQDCACHE_WAYS_PER_ROW-1:0] tagValidOut;            // Valid bits from current row
        logic tagHit;                                               // Hit detected in current row
        SeqDcacheWayPath hitWay;                                   // Which way hit in current row
        SeqDcacheRowPath hitRow;                                   // Which row had the hit
        logic mshrConflict;                                        // MSHR address conflict
        logic mshrAddrHit;                                         // MSHR address match
        SeqDcache_MSHR_IndexPath mshrAddrHitMSHRID;               // Matching MSHR ID
        logic mshrReadHit;                                         // Can bypass from MSHR
        SeqDcacheLinePath mshrReadData;                           // MSHR data for bypass
    } SeqDcachePortMultiplexerTagOut;

    // Data output structure for SeqDcache
    typedef struct packed {
        SeqDcacheLinePath dataDataOut;     // Cache line data
        logic dataDirtyOut;                 // Dirty bit
        SeqDcacheEntryPath fifoPtr;        // Current FIFO pointer for replacement
    } SeqDcachePortMultiplexerDataOut;

    // Memory port multiplexer structures for SeqDcache
    typedef struct packed {
        PhyAddrPath addr;
        SeqDcacheLinePath data;
        logic we;
    } SeqDcacheMemoryPortMultiplexerIn;

    typedef struct packed {
        logic ack;
        SeqDcacheMemAccessSerial serial;
        SeqDcacheMemWriteSerial wserial;
    } SeqDcacheMemoryPortMultiplexerOut;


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

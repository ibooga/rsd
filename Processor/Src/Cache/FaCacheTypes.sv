// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

package FaCacheTypes;

    import MicroArchConf::*;
    import BasicTypes::*;
    import MemoryMapTypes::*;
    import CacheSystemTypes::*;

    // Re-use some constants from CacheSystemTypes but define FA-specific ones.
    
    // We treat the "Index" bits from the standard cache as part of the "Sequential Row Index".
    // In FA cache, we have:
    // Rows = DCACHE_INDEX_NUM (preserved)
    // Ways = DCACHE_WAY_NUM (preserved)
    
    // The Tag in FA cache must cover the entire address block.
    // Standard Cache Tag: Addr[PHY:INDEX+OFFSET]
    // FA Cache Tag: Addr[PHY:OFFSET]
    // Width = PHY_ADDR_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH
    
    localparam FA_DCACHE_TAG_BIT_WIDTH = PHY_ADDR_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH;
    typedef logic [FA_DCACHE_TAG_BIT_WIDTH-1:0] FaDCacheTagPath;

    // Structure for storing in the Tag Array
    typedef struct packed {
        logic valid;
        FaDCacheTagPath tag;
    } FaDCacheTagValidPath;
    
    // Type for Row Index (equivalent to Index in standard cache, but used for iteration)
    typedef DCacheIndexPath FaDCacheRowPath;
    
    // Type for Way Index
    typedef DCacheWayPath FaDCacheWayPath;
    
    // Search State Machine
    // Sequential row search for fully-associative lookup
    typedef enum logic [2:0] {
        FA_SEARCH_IDLE       = 3'b000,  // Waiting for search request
        FA_SEARCH_READ_ROW   = 3'b001,  // Reading tags from current row
        FA_SEARCH_CHECK_ROW  = 3'b010,  // Comparing tags (combinational), then advance or complete
        FA_SEARCH_COMPLETE   = 3'b011   // Search finished (hit or miss)
    } FaSearchState;

    // Total number of cache entries (for eviction pointer)
    localparam FA_DCACHE_ENTRY_NUM = DCACHE_WAY_NUM * DCACHE_INDEX_NUM;
    localparam FA_DCACHE_ENTRY_BIT_WIDTH = (FA_DCACHE_ENTRY_NUM > 1) ? $clog2(FA_DCACHE_ENTRY_NUM) : 1;
    typedef logic [FA_DCACHE_ENTRY_BIT_WIDTH-1:0] FaDCacheEntryPath;

    // Helper functions
    function automatic FaDCacheTagPath ToFaTag(input PhyAddrPath addr);
        return addr[PHY_ADDR_WIDTH-1 : DCACHE_LINE_BYTE_NUM_BIT_WIDTH];
    endfunction

endpackage

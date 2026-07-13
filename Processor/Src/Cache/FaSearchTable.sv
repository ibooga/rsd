// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// FaSearchTable: address-keyed, constant-time search-status table for the
// sequential fully-associative cache (design: notes/FaSearchTable_Design.md).
//
// Side-channel requirement (R1): every search visits ALL ROW_NUM rows in
// fixed ascending order — no early exit, no result-dependent scheduling.
// Hit latency is independent of hit position and access history. The unit
// bench asserts this as an invariant (T2).
//
// This module is parameter-pure (no project imports) so it can be tested
// thoroughly in isolation and shared by the HybDCache (SA/FA) and the
// pure-FA build.
//

module FaSearchTable #(
    parameter ENTRY_NUM       = 4,
    parameter ROW_NUM         = 8,
    parameter WAY_NUM         = 8,
    parameter TAG_WIDTH       = 19,
    parameter ALLOC_PORT_NUM  = 2,
    parameter QUERY_PORT_NUM  = 2,
    parameter SNOOP_PORT_NUM  = 2,
    parameter SCAN_PORT_NUM   = 2,
    parameter EPOCH_WIDTH     = 2,
    parameter ORPHAN_TIMEOUT  = 64,  // cycles a DONE entry may wait unconsumed
    localparam ID_WIDTH  = (ENTRY_NUM <= 1) ? 1 : $clog2(ENTRY_NUM),
    localparam ROW_WIDTH = (ROW_NUM   <= 1) ? 1 : $clog2(ROW_NUM),
    localparam WAY_WIDTH = (WAY_NUM   <= 1) ? 1 : $clog2(WAY_NUM)
)(
    input  logic clk,
    input  logic rst,

    // --- Allocation / attach ---
    // A request whose tag matches an existing entry attaches to it (dedup).
    // Otherwise a free or reusable (DONE) entry is claimed; if none exists,
    // no grant is given and the requester must retry. At most one NEW entry
    // is created per cycle; port 0 has priority as the creator, but port 1
    // creates when port 0 does not (otherwise a port-1-only requester —
    // the store port — could never start a search). Attaches, including to
    // the same-cycle new entry, are unrestricted.
    input  logic                 allocReq  [ALLOC_PORT_NUM],
    input  logic [TAG_WIDTH-1:0] allocTag  [ALLOC_PORT_NUM],
    output logic                 allocGrant[ALLOC_PORT_NUM],
    output logic [ID_WIDTH-1:0]  allocID   [ALLOC_PORT_NUM],
    output logic [EPOCH_WIDTH-1:0] allocEpoch[ALLOC_PORT_NUM],

    // --- Scan ports (to tag-array ports, via the cache's arbiter) ---
    // Up to SCAN_PORT_NUM rows are issued per cycle. Consecutive rows of
    // the SAME entry may issue together (rows k, k+1): the per-search work
    // is still exactly ROW_NUM row-reads in fixed ascending order, so this
    // is a UNIFORM latency reduction — identical for every search, hit or
    // miss, at any position — which R1 permits. Remaining ports serve
    // other SCANNING entries (inter-search overlap).
    // Issue: when scanReq[s] && scanGrant[s], scanRow[s] is presented to a
    // tag-array port this cycle; that row's tags arrive on scan port s in
    // the NEXT cycle. scanCollided[s] arrives with the data.
    output logic                 scanReq  [SCAN_PORT_NUM],
    output logic [ROW_WIDTH-1:0] scanRow  [SCAN_PORT_NUM],
    input  logic                 scanGrant[SCAN_PORT_NUM],
    input  logic [TAG_WIDTH-1:0] scanTag     [SCAN_PORT_NUM][WAY_NUM],
    input  logic                 scanTagValid[SCAN_PORT_NUM][WAY_NUM],
    input  logic                 scanCollided[SCAN_PORT_NUM],

    // --- Query (serve path) ---
    // One-shot results (side-channel R1): asserting queryConsume with a
    // matching DONE query frees the entry at the clock edge. Every access
    // therefore pays the full constant-time search — a table-resident
    // result must not create a recency-dependent fast path.
    input  logic [TAG_WIDTH-1:0] queryTag    [QUERY_PORT_NUM],
    input  logic                 queryConsume[QUERY_PORT_NUM],
    output logic                 queryPresent[QUERY_PORT_NUM],
    output logic                 queryDone   [QUERY_PORT_NUM],
    output logic                 queryHit    [QUERY_PORT_NUM],
    output logic [ROW_WIDTH-1:0] queryHitRow [QUERY_PORT_NUM],
    output logic [WAY_WIDTH-1:0] queryHitWay [QUERY_PORT_NUM],
    output logic [ID_WIDTH-1:0]  queryID     [QUERY_PORT_NUM],

    // --- Snoop: tag-array writes on all array ports ---
    // Drives the single restart rule (replaces the legacy invalidation
    // rules): an entry restarts its scan from row 0 when a write
    //   (a) carries the entry's own tag (a matching line appeared), or
    //   (b) lands on a DONE entry's recorded hit (row, way), or
    //   (c) lands on a row a SCANNING entry has already covered.
    // Restart cost is a constant-time unit repeated; its frequency depends
    // only on write traffic, never on stored contents.
    input  logic                 snoopWE   [SNOOP_PORT_NUM],
    input  logic [ROW_WIDTH-1:0] snoopRow  [SNOOP_PORT_NUM],
    input  logic [WAY_WIDTH-1:0] snoopWay  [SNOOP_PORT_NUM],
    input  logic [TAG_WIDTH-1:0] snoopTag  [SNOOP_PORT_NUM],
    input  logic                 snoopValid[SNOOP_PORT_NUM],

    // --- Status export (ReplayQueue wakeup) ---
    // A waiter holds while (entryEpoch[id] == savedEpoch && !entryDone[id]);
    // an epoch mismatch means the entry was reused — re-issue and re-allocate.
    output logic                  entryDone [ENTRY_NUM],
    output logic [EPOCH_WIDTH-1:0] entryEpoch[ENTRY_NUM]
);

    // ------------------------------------------------------------------
    // Entry state
    // ------------------------------------------------------------------
    logic                   valid_  [ENTRY_NUM];
    logic [TAG_WIDTH-1:0]   tag_    [ENTRY_NUM];
    logic                   done_   [ENTRY_NUM];   // 0: SCANNING, 1: DONE
    logic [ROW_WIDTH:0]     curRow_ [ENTRY_NUM];   // next row to ISSUE (0..ROW_NUM)
    logic                   hit_    [ENTRY_NUM];
    logic [ROW_WIDTH-1:0]   hitRow_ [ENTRY_NUM];
    logic [WAY_WIDTH-1:0]   hitWay_ [ENTRY_NUM];
    logic [EPOCH_WIDTH-1:0] epoch_  [ENTRY_NUM];
    logic                   serial_ [ENTRY_NUM];   // squashes stale in-flight reads
    // DONE-age for orphan expiry. One-shot consumption is the only normal
    // way an entry dies; an entry whose owner was flushed would leak, so a
    // DONE entry unconsumed for ORPHAN_TIMEOUT cycles is reclaimed. The
    // timeout is a fixed constant (content-independent — no side channel).
    logic [$clog2(ORPHAN_TIMEOUT+1)-1:0] doneAge_[ENTRY_NUM];

    // In-flight scan reads (issued last cycle, data arriving now)
    logic                 ifValid [SCAN_PORT_NUM];
    logic [ID_WIDTH-1:0]  ifID    [SCAN_PORT_NUM];
    logic [ROW_WIDTH-1:0] ifRow   [SCAN_PORT_NUM];
    logic                 ifSerial[SCAN_PORT_NUM];

    // Round-robin pointers
    logic [ID_WIDTH-1:0] scanPtr;   // among SCANNING entries
    logic [ID_WIDTH-1:0] allocPtr;  // reuse victim among DONE entries

    // ------------------------------------------------------------------
    // Restart rule (combinational)
    // ------------------------------------------------------------------
    logic restartBySnoop[ENTRY_NUM];
    always_comb begin
        for (int e = 0; e < ENTRY_NUM; e++) begin
            restartBySnoop[e] = 1'b0;
            if (valid_[e]) begin
                for (int p = 0; p < SNOOP_PORT_NUM; p++) begin
                    if (snoopWE[p]) begin
                        // (a) a write of our tag anywhere
                        if (snoopValid[p] && snoopTag[p] == tag_[e])
                            restartBySnoop[e] = 1'b1;
                        // (b) our recorded hit is overwritten/invalidated
                        if (done_[e] && hit_[e] &&
                            snoopRow[p] == hitRow_[e] && snoopWay[p] == hitWay_[e])
                            restartBySnoop[e] = 1'b1;
                        // (c) a write to a row we already covered
                        //     (curRow_ counts issued rows, so the in-flight
                        //      row is included)
                        if (!done_[e] &&
                            {1'b0, snoopRow[p]} < curRow_[e])
                            restartBySnoop[e] = 1'b1;
                    end
                end
            end
        end
    end

    // Collision restart for the in-flight reads' entries (R5)
    logic restartByCollision[ENTRY_NUM];
    always_comb begin
        for (int e = 0; e < ENTRY_NUM; e++)
            restartByCollision[e] = 1'b0;
        for (int sp = 0; sp < SCAN_PORT_NUM; sp++) begin
            if (ifValid[sp] && scanCollided[sp] &&
                serial_[ifID[sp]] == ifSerial[sp] && valid_[ifID[sp]])
                restartByCollision[ifID[sp]] = 1'b1;
        end
    end

    logic restart[ENTRY_NUM];
    always_comb begin
        for (int e = 0; e < ENTRY_NUM; e++)
            restart[e] = restartBySnoop[e] || restartByCollision[e];
    end

    // ------------------------------------------------------------------
    // Scan issue (combinational): round-robin over SCANNING entries.
    // The rotation is independent of any search's result (R1).
    // ------------------------------------------------------------------
    logic scanPick[SCAN_PORT_NUM];
    logic [ID_WIDTH-1:0] scanPickID[SCAN_PORT_NUM];
    always_comb begin
        automatic int issuedRows[ENTRY_NUM];   // rows given out this cycle
        for (int e = 0; e < ENTRY_NUM; e++)
            issuedRows[e] = 0;
        for (int sp = 0; sp < SCAN_PORT_NUM; sp++) begin
            scanPick[sp] = 1'b0;
            scanPickID[sp] = '0;
            // Prefer continuing the entry already issued this cycle
            // (dual-row: rows k and k+1 of one search), then any other
            // SCANNING entry, round-robin.
            for (int k = 0; k < ENTRY_NUM; k++) begin
                automatic int e = (int'(scanPtr) + k) % ENTRY_NUM;
                if (!scanPick[sp] && issuedRows[e] > 0 &&
                    valid_[e] && !done_[e] && !restart[e] &&
                    (curRow_[e] + (ROW_WIDTH+1)'(issuedRows[e])) < ROW_NUM) begin
                    scanPick[sp] = 1'b1;
                    scanPickID[sp] = ID_WIDTH'(e);
                end
            end
            for (int k = 0; k < ENTRY_NUM; k++) begin
                automatic int e = (int'(scanPtr) + k) % ENTRY_NUM;
                if (!scanPick[sp] && issuedRows[e] == 0 &&
                    valid_[e] && !done_[e] &&
                    curRow_[e] < ROW_NUM && !restart[e]) begin
                    scanPick[sp] = 1'b1;
                    scanPickID[sp] = ID_WIDTH'(e);
                end
            end
            scanReq[sp] = scanPick[sp];
            scanRow[sp] = ROW_WIDTH'(curRow_[scanPickID[sp]] +
                                     (ROW_WIDTH+1)'(issuedRows[scanPickID[sp]]));
            if (scanPick[sp])
                issuedRows[scanPickID[sp]]++;
        end
    end

    // ------------------------------------------------------------------
    // Allocation / attach (combinational decision)
    // ------------------------------------------------------------------
    logic                match       [ALLOC_PORT_NUM];
    logic [ID_WIDTH-1:0] matchID     [ALLOC_PORT_NUM];
    logic                newAlloc;                    // an entry is created
    logic                newAllocByPort1;             // ... by port 1
    logic [ID_WIDTH-1:0] newAllocID;
    logic                newAllocFound;

    always_comb begin
        // CAM by tag
        for (int p = 0; p < ALLOC_PORT_NUM; p++) begin
            match[p] = 1'b0;
            matchID[p] = '0;
            for (int e = 0; e < ENTRY_NUM; e++) begin
                if (valid_[e] && tag_[e] == allocTag[p]) begin
                    match[p] = 1'b1;
                    matchID[p] = ID_WIDTH'(e);
                end
            end
        end

        // A new entry may claim only a FREE slot. Reusing DONE entries is
        // forbidden: their owners are still in the replay loop, and evicting
        // a waiter's result thrashes collectively when in-flight misses
        // exceed ENTRY_NUM (measured: 396k re-allocations, total stall).
        // Slots are freed by one-shot consumption or orphan expiry only.
        newAllocFound = 1'b0;
        newAllocID = '0;
        for (int k = 0; k < ENTRY_NUM; k++) begin
            automatic int e = (int'(allocPtr) + k) % ENTRY_NUM;
            if (!newAllocFound && !valid_[e]) begin
                newAllocFound = 1'b1;
                newAllocID = ID_WIDTH'(e);
            end
        end

        // Port 0 (priority creator)
        newAlloc = 1'b0;
        newAllocByPort1 = 1'b0;
        allocGrant[0] = 1'b0;
        allocID[0] = '0;
        if (allocReq[0]) begin
            if (match[0]) begin
                allocGrant[0] = 1'b1;
                allocID[0] = matchID[0];
            end
            else if (newAllocFound) begin
                allocGrant[0] = 1'b1;
                allocID[0] = newAllocID;
                newAlloc = 1'b1;
            end
        end

        // Port 1: attach freely; create only when port 0 does not
        allocGrant[1] = 1'b0;
        allocID[1] = '0;
        if (ALLOC_PORT_NUM > 1 && allocReq[1]) begin
            if (match[1]) begin
                allocGrant[1] = 1'b1;
                allocID[1] = matchID[1];
            end
            else if (newAlloc && allocTag[1] == allocTag[0]) begin
                allocGrant[1] = 1'b1;
                allocID[1] = newAllocID;
            end
            else if (!newAlloc && newAllocFound) begin
                allocGrant[1] = 1'b1;
                allocID[1] = newAllocID;
                newAlloc = 1'b1;
                newAllocByPort1 = 1'b1;
            end
        end

        // Epoch outputs: the epoch the waiter must remember. A NEW entry's
        // epoch is the incremented value it will hold from the next cycle.
        for (int p = 0; p < ALLOC_PORT_NUM; p++) begin
            if (match[p])
                allocEpoch[p] = epoch_[matchID[p]];
            else
                allocEpoch[p] = EPOCH_WIDTH'(epoch_[newAllocID] + 1'b1);
        end
    end

    // ------------------------------------------------------------------
    // Query (combinational CAM)
    // ------------------------------------------------------------------
    always_comb begin
        for (int p = 0; p < QUERY_PORT_NUM; p++) begin
            queryPresent[p] = 1'b0;
            queryDone[p]   = 1'b0;
            queryHit[p]    = 1'b0;
            queryHitRow[p] = '0;
            queryHitWay[p] = '0;
            queryID[p]     = '0;
            for (int e = 0; e < ENTRY_NUM; e++) begin
                if (valid_[e] && tag_[e] == queryTag[p]) begin
                    queryPresent[p] = 1'b1;
                    // A restarting entry must not serve this cycle
                    queryDone[p]   = done_[e] && !restart[e];
                    queryHit[p]    = hit_[e];
                    queryHitRow[p] = hitRow_[e];
                    queryHitWay[p] = hitWay_[e];
                    queryID[p]     = ID_WIDTH'(e);
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Status export
    // ------------------------------------------------------------------
    always_comb begin
        for (int e = 0; e < ENTRY_NUM; e++) begin
            entryDone[e]  = valid_[e] && done_[e] && !restart[e];
            entryEpoch[e] = epoch_[e];
        end
    end

    // ------------------------------------------------------------------
    // State update
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            for (int e = 0; e < ENTRY_NUM; e++) begin
                valid_[e]  <= 1'b0;
                tag_[e]    <= '0;
                done_[e]   <= 1'b0;
                curRow_[e] <= '0;
                hit_[e]    <= 1'b0;
                hitRow_[e] <= '0;
                hitWay_[e] <= '0;
                epoch_[e]  <= '0;
                serial_[e] <= 1'b0;
                doneAge_[e] <= '0;
            end
            for (int sp = 0; sp < SCAN_PORT_NUM; sp++) begin
                ifValid[sp]  <= 1'b0;
                ifID[sp]     <= '0;
                ifRow[sp]    <= '0;
                ifSerial[sp] <= 1'b0;
            end
            scanPtr <= '0;
            allocPtr<= '0;
        end
        else begin
            // 1) Apply returning scan data (unless squashed or restarting)
            for (int sp = 0; sp < SCAN_PORT_NUM; sp++) begin
                if (ifValid[sp] && valid_[ifID[sp]] &&
                    serial_[ifID[sp]] == ifSerial[sp] &&
                    !restart[ifID[sp]] && !scanCollided[sp]) begin
                    for (int w = 0; w < WAY_NUM; w++) begin
                        if (scanTagValid[sp][w] && scanTag[sp][w] == tag_[ifID[sp]] &&
                            !hit_[ifID[sp]]) begin
                            // First (lowest-way) match records the location;
                            // the scan still continues to the last row (R1).
                            hit_[ifID[sp]]    <= 1'b1;
                            hitRow_[ifID[sp]] <= ifRow[sp];
                            hitWay_[ifID[sp]] <= WAY_WIDTH'(w);
                        end
                    end
                    if ({1'b0, ifRow[sp]} == (ROW_WIDTH+1)'(ROW_NUM - 1))
                        done_[ifID[sp]] <= 1'b1;
                end
            end

            // 2) Restarts (win over data application; constant-time redo)
            for (int e = 0; e < ENTRY_NUM; e++) begin
                if (valid_[e] && restart[e]) begin
                    done_[e]   <= 1'b0;
                    curRow_[e] <= '0;
                    hit_[e]    <= 1'b0;
                    serial_[e] <= ~serial_[e];
                end
            end

            // 3) Scan issue bookkeeping. curRow advances by the number of
            // rows actually granted for the entry this cycle; each in-flight
            // slot remembers its own row (scanRow already offsets same-entry
            // dual issues).
            begin
                automatic int grantedRows[ENTRY_NUM];
                for (int e = 0; e < ENTRY_NUM; e++)
                    grantedRows[e] = 0;
                for (int sp = 0; sp < SCAN_PORT_NUM; sp++) begin
                    // A same-entry follow-on row (k+1) is only valid if the
                    // preceding row's port was also granted — otherwise row
                    // k would be skipped and the fixed full-walk broken.
                    automatic logic grantOK;
                    grantOK = scanPick[sp] && scanGrant[sp];
                    for (int lo = 0; lo < sp; lo++) begin
                        if (scanPick[lo] && scanPickID[lo] == scanPickID[sp] &&
                            !scanGrant[lo])
                            grantOK = 1'b0;
                    end
                    if (grantOK) begin
                        ifValid[sp]  <= 1'b1;
                        ifID[sp]     <= scanPickID[sp];
                        ifRow[sp]    <= scanRow[sp];
                        ifSerial[sp] <= serial_[scanPickID[sp]];
                        grantedRows[scanPickID[sp]]++;
                        scanPtr <= ID_WIDTH'((int'(scanPickID[sp]) + 1) % ENTRY_NUM);
                    end
                    else begin
                        ifValid[sp] <= 1'b0;
                    end
                end
                for (int e = 0; e < ENTRY_NUM; e++) begin
                    if (grantedRows[e] > 0)
                        curRow_[e] <= curRow_[e] + (ROW_WIDTH+1)'(grantedRows[e]);
                end
            end

            // 3a2) Orphan expiry: DONE entries age; unconsumed ones are
            // reclaimed after the fixed timeout
            for (int e = 0; e < ENTRY_NUM; e++) begin
                if (valid_[e] && done_[e] && !restart[e]) begin
                    if (doneAge_[e] >= ($clog2(ORPHAN_TIMEOUT+1))'(ORPHAN_TIMEOUT))
                        valid_[e] <= 1'b0;
                    else
                        doneAge_[e] <= doneAge_[e] + 1'b1;
                end
                else begin
                    doneAge_[e] <= '0;
                end
            end

            // 3b) One-shot consumption: a consuming serve frees the entry
            for (int p = 0; p < QUERY_PORT_NUM; p++) begin
                if (queryConsume[p]) begin
                    for (int e = 0; e < ENTRY_NUM; e++) begin
                        if (valid_[e] && done_[e] && !restart[e] &&
                            tag_[e] == queryTag[p])
                            valid_[e] <= 1'b0;
                    end
                end
            end

            // 4) New allocation (one creator per cycle; attaches touch nothing)
            if (newAlloc) begin
                valid_[newAllocID]  <= 1'b1;
                tag_[newAllocID]    <= newAllocByPort1 ? allocTag[1] : allocTag[0];
                done_[newAllocID]   <= 1'b0;
                curRow_[newAllocID] <= '0;
                hit_[newAllocID]    <= 1'b0;
                epoch_[newAllocID]  <= epoch_[newAllocID] + 1'b1;
                serial_[newAllocID] <= ~serial_[newAllocID];
                allocPtr <= ID_WIDTH'((int'(newAllocID) + 1) % ENTRY_NUM);
            end
        end
    end

`ifndef RSD_SYNTHESIS
    // Invariant (simulation only): at most one valid entry per tag. The
    // allocation CAM attaches a matching request to the existing entry
    // rather than creating a duplicate, so two entries must never race the
    // same line — the collective-thrash bug dedup exists to prevent.
    always_ff @(posedge clk) begin
        if (!rst) begin
            for (int a = 0; a < ENTRY_NUM; a++)
                for (int b = a + 1; b < ENTRY_NUM; b++)
                    assert (!(valid_[a] && valid_[b] && tag_[a] == tag_[b]))
                        else $error("FaSearchTable: duplicate valid tag %h in entries %0d and %0d",
                                    tag_[a], a, b);
        end
    end
`endif

endmodule : FaSearchTable

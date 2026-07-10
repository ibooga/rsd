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
// thoroughly in isolation and shared between HybDCache and FaDCache.
//

module FaSearchTable #(
    parameter ENTRY_NUM       = 4,
    parameter ROW_NUM         = 8,
    parameter WAY_NUM         = 8,
    parameter TAG_WIDTH       = 19,
    parameter ALLOC_PORT_NUM  = 2,
    parameter QUERY_PORT_NUM  = 2,
    parameter SNOOP_PORT_NUM  = 2,
    parameter EPOCH_WIDTH     = 2,
    localparam ID_WIDTH  = (ENTRY_NUM <= 1) ? 1 : $clog2(ENTRY_NUM),
    localparam ROW_WIDTH = (ROW_NUM   <= 1) ? 1 : $clog2(ROW_NUM),
    localparam WAY_WIDTH = (WAY_NUM   <= 1) ? 1 : $clog2(WAY_NUM)
)(
    input  logic clk,
    input  logic rst,

    // --- Allocation / attach ---
    // A request whose tag matches an existing entry attaches to it (dedup).
    // Otherwise a free or reusable (DONE) entry is claimed; if none exists,
    // no grant is given and the requester must retry. Port 0 has priority;
    // at most one NEW entry is created per cycle (port 1 can still attach,
    // including to port 0's same-cycle new entry).
    input  logic                 allocReq  [ALLOC_PORT_NUM],
    input  logic [TAG_WIDTH-1:0] allocTag  [ALLOC_PORT_NUM],
    output logic                 allocGrant[ALLOC_PORT_NUM],
    output logic [ID_WIDTH-1:0]  allocID   [ALLOC_PORT_NUM],
    output logic [EPOCH_WIDTH-1:0] allocEpoch[ALLOC_PORT_NUM],

    // --- Scan port (to one tag-array port, via the cache's arbiter) ---
    // Issue: when scanReq && scanGrant, the row address scanRow is presented
    // to the tag array this cycle; all WAY_NUM tags of that row arrive on
    // scanTag/scanTagValid in the NEXT cycle. scanCollided (Phase A staging
    // rules, computed by the mux) arrives with the data and marks the read
    // untrusted.
    output logic                 scanReq,
    output logic [ROW_WIDTH-1:0] scanRow,
    input  logic                 scanGrant,
    input  logic [TAG_WIDTH-1:0] scanTag     [WAY_NUM],
    input  logic                 scanTagValid[WAY_NUM],
    input  logic                 scanCollided,

    // --- Query (serve path) ---
    input  logic [TAG_WIDTH-1:0] queryTag    [QUERY_PORT_NUM],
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

    // In-flight scan read (issued last cycle, data arriving now)
    logic                 ifValid;
    logic [ID_WIDTH-1:0]  ifID;
    logic [ROW_WIDTH-1:0] ifRow;
    logic                 ifSerial;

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

    // Collision restart for the in-flight read's entry (R5)
    logic restartByCollision[ENTRY_NUM];
    always_comb begin
        for (int e = 0; e < ENTRY_NUM; e++)
            restartByCollision[e] = 1'b0;
        if (ifValid && scanCollided && serial_[ifID] == ifSerial && valid_[ifID])
            restartByCollision[ifID] = 1'b1;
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
    logic scanPick;
    logic [ID_WIDTH-1:0] scanPickID;
    always_comb begin
        scanPick = 1'b0;
        scanPickID = '0;
        for (int k = 0; k < ENTRY_NUM; k++) begin
            automatic int e = (int'(scanPtr) + k) % ENTRY_NUM;
            if (!scanPick && valid_[e] && !done_[e] &&
                curRow_[e] < ROW_NUM && !restart[e]) begin
                scanPick = 1'b1;
                scanPickID = ID_WIDTH'(e);
            end
        end
        scanReq = scanPick;
        scanRow = ROW_WIDTH'(curRow_[scanPickID]);
    end

    // ------------------------------------------------------------------
    // Allocation / attach (combinational decision)
    // ------------------------------------------------------------------
    logic                match       [ALLOC_PORT_NUM];
    logic [ID_WIDTH-1:0] matchID     [ALLOC_PORT_NUM];
    logic                newAlloc;                    // port 0 creates an entry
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

        // Victim for a new entry: a free entry first, else a DONE entry
        // (round-robin), never a SCANNING one.
        newAllocFound = 1'b0;
        newAllocID = '0;
        for (int k = 0; k < ENTRY_NUM; k++) begin
            automatic int e = (int'(allocPtr) + k) % ENTRY_NUM;
            if (!newAllocFound && !valid_[e]) begin
                newAllocFound = 1'b1;
                newAllocID = ID_WIDTH'(e);
            end
        end
        for (int k = 0; k < ENTRY_NUM; k++) begin
            automatic int e = (int'(allocPtr) + k) % ENTRY_NUM;
            if (!newAllocFound && valid_[e] && done_[e]) begin
                newAllocFound = 1'b1;
                newAllocID = ID_WIDTH'(e);
            end
        end

        // Port 0
        newAlloc = 1'b0;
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

        // Port 1: attach only (to an existing entry or to port 0's
        // same-cycle new entry); a second new entry is never created in
        // one cycle — the requester retries.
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
            end
            ifValid <= 1'b0;
            ifID    <= '0;
            ifRow   <= '0;
            ifSerial<= 1'b0;
            scanPtr <= '0;
            allocPtr<= '0;
        end
        else begin
            // 1) Apply returning scan data (unless squashed or restarting)
            if (ifValid && valid_[ifID] && serial_[ifID] == ifSerial &&
                !restart[ifID] && !scanCollided) begin
                for (int w = 0; w < WAY_NUM; w++) begin
                    if (scanTagValid[w] && scanTag[w] == tag_[ifID] &&
                        !hit_[ifID]) begin
                        // First (lowest-way) match records the location; the
                        // scan still continues to the last row (R1).
                        hit_[ifID]    <= 1'b1;
                        hitRow_[ifID] <= ifRow;
                        hitWay_[ifID] <= WAY_WIDTH'(w);
                    end
                end
                if ({1'b0, ifRow} == (ROW_WIDTH+1)'(ROW_NUM - 1))
                    done_[ifID] <= 1'b1;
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

            // 3) Scan issue bookkeeping
            if (scanPick && scanGrant) begin
                ifValid  <= 1'b1;
                ifID     <= scanPickID;
                ifRow    <= ROW_WIDTH'(curRow_[scanPickID]);
                ifSerial <= serial_[scanPickID];
                curRow_[scanPickID] <= curRow_[scanPickID] + 1'b1;
                scanPtr  <= ID_WIDTH'((int'(scanPickID) + 1) % ENTRY_NUM);
            end
            else begin
                ifValid <= 1'b0;
            end

            // 4) New allocation (port 0 only; attaches touch nothing)
            if (newAlloc) begin
                valid_[newAllocID]  <= 1'b1;
                tag_[newAllocID]    <= allocTag[0];
                done_[newAllocID]   <= 1'b0;
                curRow_[newAllocID] <= '0;
                hit_[newAllocID]    <= 1'b0;
                epoch_[newAllocID]  <= epoch_[newAllocID] + 1'b1;
                serial_[newAllocID] <= ~serial_[newAllocID];
                allocPtr <= ID_WIDTH'((int'(newAllocID) + 1) % ENTRY_NUM);
            end
        end
    end

endmodule : FaSearchTable

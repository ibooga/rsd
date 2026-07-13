// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// FaVictimSelector: parameterized victim selection for the FA cache
// (design: notes/FaSearchTable_Design.md §3).
//
// POLICY_RANDOM = 0: global tree-PLRU over all entries, with phantom
//   clamping for non-power-of-2 entry counts (the proven FA scheme).
// POLICY_RANDOM = 1: LFSR-based randomized selection — closes the
//   eviction/recency side channel; the parameter exists so the two
//   policies can be compared on hit rate vs leakage.
//
// Both policies apply the invalid-first override (evict an invalid entry
// when one exists) and the per-reservation exclusion: an entry reserved
// by an in-flight miss is NEVER proposed, which is what makes concurrent
// misses safe (replaces the GENUINE-MISS !mshrConflict serialization).
//
// Parameter-pure: no project imports; unit-tested in isolation.
//

module FaVictimSelector #(
    parameter ENTRY_NUM       = 64,
    parameter RESERVATION_NUM = 2,
    parameter RESERVE_PORT_NUM = 2,
    parameter TOUCH_PORT_NUM  = 2,
    parameter POLICY_RANDOM   = 0,
    localparam ENTRY_WIDTH = (ENTRY_NUM <= 1) ? 1 : $clog2(ENTRY_NUM),
    localparam RES_WIDTH   = (RESERVATION_NUM <= 1) ? 1 : $clog2(RESERVATION_NUM)
)(
    input  logic clk,
    input  logic rst,

    // Entry validity (invalid-first override), e.g. the tagValidBitmap
    input  logic [ENTRY_NUM-1:0] entryValidBitmap,

    // Touch on serve-hit (PLRU update; ignored by RANDOM)
    input  logic                   touchValid[TOUCH_PORT_NUM],
    input  logic [ENTRY_WIDTH-1:0] touchEntry[TOUCH_PORT_NUM],

    // Reservation: reserve() at MSHR allocation, release() at completion.
    // Port p reserves into slot reserveSlot[p]; same-cycle reserves on
    // both ports receive DISTINCT entries.
    input  logic                 reserveReq [RESERVE_PORT_NUM],
    input  logic [RES_WIDTH-1:0] reserveSlot[RESERVE_PORT_NUM],
    output logic                 reserveGrant[RESERVE_PORT_NUM],
    output logic [ENTRY_WIDTH-1:0] reserveEntry[RESERVE_PORT_NUM],

    input  logic releaseReq[RESERVATION_NUM],

    // The entry that would be selected next (combinational preview)
    output logic [ENTRY_WIDTH-1:0] proposedVictim
);

    // ------------------------------------------------------------------
    // Reservation state
    // ------------------------------------------------------------------
    logic                   resValid[RESERVATION_NUM];
    logic [ENTRY_WIDTH-1:0] resEntry[RESERVATION_NUM];

    logic [ENTRY_NUM-1:0] reservedMask;
    always_comb begin
        reservedMask = '0;
        for (int r = 0; r < RESERVATION_NUM; r++)
            if (resValid[r])
                reservedMask[resEntry[r]] = 1'b1;
    end

    // ------------------------------------------------------------------
    // Tree-PLRU (POLICY_RANDOM = 0)
    // Node convention: bit=0 -> the LEFT (lower) subtree is colder;
    // pick follows the bits, touch sets bits to point AWAY from the
    // touched entry. Entries >= ENTRY_NUM are phantoms: nodes whose
    // "follow" direction would lead into an all-phantom subtree are
    // clamped so a pick can never land on a phantom.
    // ------------------------------------------------------------------
    localparam P2 = 2 ** ENTRY_WIDTH;         // next power of 2
    localparam NODE_NUM = (P2 <= 1) ? 1 : (P2 - 1);

    logic [NODE_NUM-1:0] plruState;            // 1 = right is colder

    // Static clamp: for node n (heap index, root=0) at depth d, the right
    // subtree covers [base + span/2, base + span). If that range holds no
    // real entry, the node must stay 0 (never point right).
    function automatic logic [NODE_NUM-1:0] ClampForce0Mask();
        logic [NODE_NUM-1:0] m;
        int span, base, idx;
        m = '0;
        idx = 0;
        for (int level = 0; (1 << level) < P2; level++) begin
            span = P2 >> level;
            for (int k = 0; k < (1 << level); k++) begin
                base = k * span;
                if (base + span / 2 >= ENTRY_NUM)
                    m[idx] = 1'b1;           // right subtree is all phantoms
                idx++;
            end
        end
        return m;
    endfunction
    localparam logic [NODE_NUM-1:0] CLAMP_FORCE0 = ClampForce0Mask();

    // Follow the tree to the coldest REAL entry, skipping clamped nodes
    // (heap indexing: root = 0, children of n are 2n+1 / 2n+2).
    logic [ENTRY_WIDTH-1:0] plruVictim;
    always_comb begin
        automatic int nodeIdx;
        automatic int e;
        automatic logic dir;
        nodeIdx = 0;
        e = 0;
        for (int level = 0; (1 << level) < P2; level++) begin
            dir = CLAMP_FORCE0[nodeIdx] ? 1'b0 : plruState[nodeIdx];
            e = e * 2 + int'(dir);
            // child heap index: left = 2*idx+1, right = 2*idx+2
            nodeIdx = 2 * nodeIdx + 1 + int'(dir);
        end
        plruVictim = ENTRY_WIDTH'(e);
    end

    // Touch: set every node on the path to point AWAY from the entry.
    function automatic logic [NODE_NUM-1:0] PlruTouchMaskVal(
        input logic [ENTRY_WIDTH-1:0] entry,
        input logic [NODE_NUM-1:0] state
    );
        logic [NODE_NUM-1:0] s;
        int nodeIdx;
        logic bitAtLevel;
        s = state;
        nodeIdx = 0;
        for (int level = 0; (1 << level) < P2; level++) begin
            bitAtLevel = entry[ENTRY_WIDTH - 1 - level];
            // entry went toward bitAtLevel: colder side is the opposite
            s[nodeIdx] = ~bitAtLevel;
            nodeIdx = 2 * nodeIdx + 1 + int'(bitAtLevel);
        end
        // re-apply phantom clamp
        s = s & ~CLAMP_FORCE0;
        return s;
    endfunction

    // ------------------------------------------------------------------
    // Randomized policy (POLICY_RANDOM = 1): 16-bit Fibonacci LFSR
    // ------------------------------------------------------------------
    localparam logic [15:0] LFSR_SEED = 16'hACE1;   // nonzero reset state
    logic [15:0] lfsr;
    logic lfsrFeedback;
    assign lfsrFeedback = lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10];
    logic [ENTRY_WIDTH-1:0] randomBase;
    assign randomBase = ENTRY_WIDTH'(lfsr % ENTRY_NUM);

    // ------------------------------------------------------------------
    // Selection: invalid-first, then policy, always excluding reserved.
    // If the policy's proposal is reserved, probe linearly from it (the
    // small bias this introduces is bounded by RESERVATION_NUM and
    // affects only cycles where a reservation is already held).
    // ------------------------------------------------------------------
    function automatic logic [ENTRY_WIDTH-1:0] SelectFrom(
        input logic [ENTRY_WIDTH-1:0] base,
        input logic [ENTRY_NUM-1:0] excludeMask
    );
        logic [ENTRY_WIDTH-1:0] pick;
        logic found;
        int e;
        pick = base;
        found = 1'b0;
        for (int k = 0; k < ENTRY_NUM; k++) begin
            e = (int'(base) + k) % ENTRY_NUM;
            if (!found && !excludeMask[e]) begin
                pick = ENTRY_WIDTH'(e);
                found = 1'b1;
            end
        end
        return pick;
    endfunction

    logic [ENTRY_WIDTH-1:0] invalidFirstPick;
    logic anyInvalidFree;
    always_comb begin
        anyInvalidFree = 1'b0;
        invalidFirstPick = '0;
        for (int e = ENTRY_NUM - 1; e >= 0; e--) begin
            if (!entryValidBitmap[e] && !reservedMask[e]) begin
                anyInvalidFree = 1'b1;
                invalidFirstPick = ENTRY_WIDTH'(e);
            end
        end
    end

    logic [ENTRY_WIDTH-1:0] policyPick;
    always_comb begin
        if (POLICY_RANDOM != 0)
            policyPick = SelectFrom(randomBase, reservedMask);
        else
            policyPick = SelectFrom(plruVictim, reservedMask);
    end

    always_comb begin
        proposedVictim = anyInvalidFree ? invalidFirstPick : policyPick;
    end

    // N-port reservation: each port's pick excludes the reserved mask
    // plus every LOWER-numbered requesting port's pick, so any set of
    // same-cycle reserves receives pairwise-distinct entries. (The
    // original two-port special case left ports >= 2 UNDRIVEN — MSHR
    // slots 2+ captured garbage victims at MSHR_NUM > 2; found by the
    // configuration matrix at hyb-mshr4.)
    always_comb begin
        automatic logic [ENTRY_NUM-1:0] ex;
        automatic logic [ENTRY_WIDTH-1:0] pick, inv;
        automatic logic anyInv;
        ex = reservedMask;
        for (int p = 0; p < RESERVE_PORT_NUM; p++) begin
            // Invalid-first among entries not excluded so far.
            anyInv = 1'b0;
            inv = '0;
            for (int e = ENTRY_NUM - 1; e >= 0; e--) begin
                if (!entryValidBitmap[e] && !ex[e]) begin
                    anyInv = 1'b1;
                    inv = ENTRY_WIDTH'(e);
                end
            end
            if (anyInv)
                pick = inv;
            else if (POLICY_RANDOM != 0)
                pick = SelectFrom(ENTRY_WIDTH'((int'(randomBase) + p) % ENTRY_NUM), ex);
            else
                pick = SelectFrom(plruVictim, ex);

            reserveGrant[p] = reserveReq[p];
            reserveEntry[p] = pick;
            if (reserveReq[p])
                ex[pick] = 1'b1;   // later ports exclude this pick
        end
    end

    // ------------------------------------------------------------------
    // State update
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            plruState <= '0;
            lfsr <= LFSR_SEED;
            for (int r = 0; r < RESERVATION_NUM; r++) begin
                resValid[r] <= 1'b0;
                resEntry[r] <= '0;
            end
        end
        else begin
            // Releases first, then reserves (a slot can be re-reserved the
            // same cycle it is released only by the reserve winning below).
            for (int r = 0; r < RESERVATION_NUM; r++) begin
                if (releaseReq[r])
                    resValid[r] <= 1'b0;
            end
            for (int p = 0; p < RESERVE_PORT_NUM; p++) begin
                if (reserveReq[p] && reserveGrant[p]) begin
                    resValid[reserveSlot[p]] <= 1'b1;
                    resEntry[reserveSlot[p]] <= reserveEntry[p];
                end
            end

            // Policy state
            if (POLICY_RANDOM != 0) begin
                // Advance on every reserve so consecutive victims decorrelate
                if (reserveReq[0] || (RESERVE_PORT_NUM > 1 && reserveReq[1]))
                    lfsr <= {lfsr[14:0], lfsrFeedback};
            end
            else begin
                // Touches update the tree; reserves also touch their victim
                // (so the same victim is not proposed to the next miss even
                // before its tag write lands).
                automatic logic [NODE_NUM-1:0] st;
                st = plruState;
                for (int t = 0; t < TOUCH_PORT_NUM; t++) begin
                    if (touchValid[t])
                        st = PlruTouchMaskVal(touchEntry[t], st);
                end
                for (int p = 0; p < RESERVE_PORT_NUM; p++) begin
                    if (reserveReq[p] && reserveGrant[p])
                        st = PlruTouchMaskVal(reserveEntry[p], st);
                end
                plruState <= st;
            end
        end
    end

`ifndef RSD_SYNTHESIS
    // ------------------------------------------------------------------
    // Invariant checks (simulation only). The reservation exclusion is
    // the safety property that lets concurrent in-flight misses share one
    // selector without ever targeting the same victim.
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst) begin
            // (a) The proposed victim is never a reserved entry, whenever
            // at least one non-reserved entry exists to choose instead.
            if (~(&reservedMask))
                assert (!reservedMask[proposedVictim])
                    else $error("FaVictimSelector: proposedVictim %0d is reserved",
                                proposedVictim);
            // (b) No two live reservations point at the same entry.
            for (int a = 0; a < RESERVATION_NUM; a++)
                for (int b = a + 1; b < RESERVATION_NUM; b++)
                    assert (!(resValid[a] && resValid[b] &&
                              resEntry[a] == resEntry[b]))
                        else $error("FaVictimSelector: entry %0d double-reserved (slots %0d,%0d)",
                                    resEntry[a], a, b);
        end
    end
`endif

endmodule : FaVictimSelector

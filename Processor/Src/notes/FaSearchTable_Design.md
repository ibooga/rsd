# FaSearchTable — Design Document (Phase B rework)

Date: 2026-07-09. Status: ACCEPTED (decisions in §9).
Prerequisites: Investigation 7 (+ its measured addenda), the side-channel
threat-model decisions, and the Phase A correctness fixes (all merged on
`sram-macro-verification`).

## 1. Purpose and requirements

Replace HybDCache's per-port (port, tag)-keyed search FSM with an
address-keyed search-status table. Hard requirements, in priority order:

R1. **Constant-time searches** (threat model: position/recency hiding).
    Every search visits all `FA_ROW_NUM` rows in fixed ascending order.
    No early exit, no result-dependent scheduling. Hit latency is
    independent of hit position and access history. Hit-vs-miss latency
    difference is accepted. Queueing/contention delays are accepted
    (contention hiding explicitly out of scope).
R2. **Isolated testability**: the table and the victim selector are
    standalone modules with dedicated unit benches; the side-channel
    property is a testable invariant (see §7).
R3. **Integrated eviction reservation** with a parameterized victim
    policy (global tree-PLRU vs randomized), designed for comparable
    experiments. Removes the GENUINE-MISS `!mshrConflict` serialization.
R4. **One shared implementation**: HybDCache instantiates the modules;
    FaDCache becomes a thin wrapper (pure-FA build preserved).
R5. **SRAM-safe by construction**: scan reads and result state respect
    the macro collision rules established in Phase A.
R6. Structurally eliminate: STALE_TIMEOUT camping, the six
    searchResultValid invalidation rules, blind replay polling, and the
    load-port mismatch waste (6,853 passes in the steady kernel).

## 2. Module: FaSearchTable

Parameters: `ENTRY_NUM` (default 4), `ROW_NUM`, `WAY_NUM`, `TAG_WIDTH`.

Entry fields:
    valid
    tag                  // full FA tag (line address)
    phase: SCANNING | DONE
    curRow               // scan progress
    resultHit, hitRow, hitWay
    epoch                // small counter for orphan expiry / reuse order

State machine per entry (deliberately minimal):
- Allocate: claim a free entry (or the oldest DONE entry if none free);
  tag := request tag, phase := SCANNING, curRow := 0.
- Attach: an allocation request whose tag matches an existing entry
  returns that entry's ID instead of allocating. This is the structural
  fix for both the alternating-tag store waste and duplicate searches:
  a load and a store to the same line share one search.
- Scan: each cycle the table is granted the tag-scan port, it reads the
  next row for one SCANNING entry (round-robin among SCANNING entries,
  independent of any result — R1). All WAY_NUM tags of the row compare
  in parallel; first hit is recorded but the scan CONTINUES to the last
  row (R1). After the last row's compare, phase := DONE.
- Serve: a query by tag returns {present, done, hit, hitRow, hitWay}.
  Serving does not mutate the entry (multiple attached requesters can
  serve from it); the entry is freed lazily by reuse (oldest DONE).
- Restart rule (replaces all six invalidation rules): any tag-array
  WRITE (row, way, newTag) restarts affected entries:
    * an entry whose tag == newTag (a line matching us appeared), or
    * a DONE entry with resultHit and (row, way) == (hitRow, hitWay)
      (our hit was evicted), or
    * a SCANNING entry whose curRow has already passed `row` and whose
      tag == old tag being replaced is NOT tracked — instead any
      SCANNING entry restarts if the write's tag equals its tag OR the
      write hits a row it has already scanned. Restart = curRow := 0,
      phase := SCANNING. Constant-time unit repeated; restart frequency
      depends only on (public) write traffic, not on stored contents.
- SRAM collision rule (R5): if the scan's row read collides with a
  same-row tag write on the other array port in the same cycle, that
  row's compare is untrusted: restart the entry. (Same policy shape as
  the Phase A victim-read retry; expected rare.)

Interfaces (all synchronous, single clock):
    alloc:  req(tag) -> grant(id) | attach(id) | busy
    scan:   tagPortReq -> row address out; tag/valid[WAY] in (1-cycle)
    query:  tag -> {present, done, hit, hitRow, hitWay, id}
    snoop:  tagWrite{valid, row, way, tag} (from both array ports)
    collide: scanReadCollided (from the mux, per Phase A staging rules)
    status: phase[ENTRY_NUM] (exported for ReplayQueue wakeup)

## 3. Module: FaVictimSelector

Parameters: `POLICY` = TREE_PLRU | RANDOM, `ENTRY_NUM` (= ROW*WAY),
`RESERVATION_NUM` (= MSHR_NUM).

- TREE_PLRU: the existing global tree-LRU with phantom clamp, plus the
  tagValidBitmap invalid-first override (both proven in FA work).
- RANDOM: LFSR-indexed selection over entries, invalid-first override
  retained. Closes the eviction/recency channel; the policy parameter
  exists precisely to measure hit-rate cost vs leakage (user decision).
- Reservation table: RESERVATION_NUM slots {valid, entry}. reserve()
  returns a victim not currently reserved and marks it; release(id) on
  MSHR completion/abort. The selector NEVER proposes a reserved entry.
  This replaces the `!mshrConflict` GENUINE-MISS serialization: two
  MSHRs can miss concurrently with distinct victims (R3).
- Touch input: on serve-hit, policy update (PLRU touch / no-op for
  RANDOM). Note: PLRU update timing is data-dependent state but not
  externally timed (updates are constant-latency); the leak difference
  between policies is via eviction CHOICE, which is the experiment.

## 4. Integration into HybDCache

Mux (FA mode), per granted LSU request at TAG stage:
    query(tag):
      done && hit          -> serve: tagHit=TRUE, data-array override to
                              (hitRow, hitWay) [existing plumbing];
                              policy touch.
      done && !hit         -> GENUINE MISS: mshrConflict=FALSE; MSHR
                              allocation proceeds (reservation makes
                              concurrency safe). Keep the existing
                              mshrAddrHit/mshrReadHit bypass logic.
      present && scanning  -> replay: tagHit=FALSE, mshrConflict=TRUE;
                              op records searchID (see ReplayQueue).
      absent               -> allocate/attach + replay as above.
    The Phase A same-index write guard and MSHR bypass pass-throughs
    are preserved unchanged.

Arbiter: `pendingSearchActive` store gating is deleted. Stores retry via
!ack until their entry is DONE (attach dedup makes this cheap); the
storeDeferred interlock is preserved. `searchPortBusy` port locking is
deleted: the table requests the tag port through normal arbitration as
one requester (lowest priority below MSHRs is sufficient — scans are
throughput, not latency-critical; NOTE this makes scan pacing variable,
which R1 permits: per-search WORK is constant, wall time may queue).

ReplayQueue wakeup (replaces blind polling): ops replayed for a search
carry searchID (2 bits for ENTRY_NUM=4) exactly as MSHR-allocated loads
carry mshrID; the ReplayQueue holds them until
`searchPhase[searchID] == DONE || entryReused(epoch mismatch)`.
Epoch check prevents a stale searchID (entry reused for another tag)
from holding an op forever: on mismatch the op re-issues and
re-allocates. Fallback: an op without a valid searchID uses today's
polling behavior — this keeps the integration incremental.

MSHR changes: at initMSHR, reserve() a victim (replacing the live
globalEvictEntry capture); release on MISS_HANDLING_COMPLETE and on
allocator-flush abort. Drop `!mshrConflict` from the GENUINE-MISS serve
condition. The victim/flush read retry from Phase A is unchanged.

## 5. FaDCache disposition (R4)

FaDCache.sv becomes a thin wrapper: instantiate the shared array,
FaSearchTable, FaVictimSelector, and the shared mux/arbiter/miss-handler
(target: reuse the HybDCache sub-modules with activeFA tied to 1, so the
wrapper is configuration, not code). The old FaDCache search FSM and its
private copies of the miss handler are deleted. RSD_USE_FA_DCACHE stays
a supported pure-FA build, regression-tested via a config-gated target
(mirror of test-hyb).

## 6. What is deliberately NOT changed

- Constant full-row scan (R1) — the fixed 8-cycle search cost stays.
- Hit-vs-miss latency difference (accepted by threat model).
- The Phase A interlock, victim-read retry, and flush structure.
- The serve-time statistics (they are the acceptance instruments).

## 7. Unit test plan (R2)

New bench `Verification/UnitTest/FaSearchTable/` driving the table (and
selector) directly:
  T1  allocate/attach/dedup: same-tag requests share an entry.
  T2  CONSTANT-TIME INVARIANT: for every uncontended search, cycles
      from allocation to DONE == ROW_NUM + fixed overhead, asserted for
      hits in row 0, row N-1, and misses ALIKE. This makes the
      side-channel property a regression-checked invariant.
  T3  restart-on-tag-write: each restart trigger class; verify re-scan
      completes and result reflects post-write state.
  T4  scan-collision restart (R5 rule).
  T5  reservation exclusivity: concurrent reserve() calls never return
      the same entry; release/reuse; reservation starvation bound.
  T6  policy A/B: PLRU sequence matches the proven FA implementation on
      a golden trace; RANDOM covers all entries (statistical) and never
      selects reserved/invalid-preferred incorrectly.
  T7  orphan expiry: entries abandoned by flushed ops are reclaimed by
      allocation pressure; epoch mismatch releases waiting ops.

System-level gates (each integration step): test-hyb, test-1 in normal
+ corruption + rand-reset modes, FibonacciFA_Steady (expect load
mismatch passes ~0, FA kernel <= ~100k), plus a NEW multi-line steady
kernel (4+ cache lines) to demonstrate overlapped-search throughput.

## 8. Build order (each step committed and gated)

  B1. FaSearchTable module + unit bench (T1-T4).
  B2. FaVictimSelector + reservation + unit bench (T5-T6).
  B3. HybDCache mux/arbiter integration, polling fallback retained
      (no ReplayQueue change yet) — system gates must hold.
  B4. ReplayQueue searchID wakeup (+T7 system behavior).
  B5. MSHR reservation integration; drop !mshrConflict serialization.
  B6. FaDCache thin wrapper; delete the old FSMs; pure-FA regression
      target.

## 9. Open questions — RESOLVED (2026-07-09, with the user)

  Q1: ENTRY_NUM = 4 (2-bit searchID). Q2: arbitrated scan port, priority
  below MSHRs. Q3: fixed ascending row order; per-search permutation
  deferred as a future experiment. Q4: stores retry until DONE; wakeup
  channel only if post-B3 measurements justify it.
  Status: DRAFT -> ACCEPTED. Build order B1-B6 is authorized.

## 9a. Original open questions (for the record)

  Q1. Table ENTRY_NUM: 4 proposed (2 LSU ports + 2 for overlap). More
      helps multi-line workloads but widens searchID plumbing.
  Q2. Scan port priority: below MSHRs proposed. Alternative: dedicated
      time-slots (1-of-2 cycles) for stronger pacing guarantees.
  Q3. Should RANDOM policy also randomize the scan's row ORDER per
      search (constant length, permuted order)? Not required by R1;
      adds an argument against row-targeted attacks; costs a permute
      network. Proposed: defer, keep fixed order.
  Q4. Store serve ack path: retry-until-DONE via !ack (proposed) vs
      giving stores a wakeup channel too (more plumbing, less retry
      traffic — measurable after B3).

## Amendment (2026-07-09): one-shot results

B3 integration measured FA == SA parity via table-resident result reuse,
but that reuse is a bounded recency channel (hit latency reveals whether
a line is among the ~ENTRY_NUM most recently searched) — excluded by the
agreed threat model. Decision (user): results are ONE-SHOT. A consuming
serve (queryConsume) frees the entry; every access pays the full
constant-time search. Unit test T6 asserts both the closure (entry freed)
and the property (repeat access latency == first access latency).

## Amendment 2 (2026-07-09): measured build-out results

Clean-variant progression on FibonacciFA_Steady (SA kernel = 44,346):
one-shot single-issue 306k -> inter-entry dual-issue 296k -> same-entry
dual-row scan 248k -> store search-hold (Q4 revisited) 76,157 = 1.72x SA
— better than the leak-carrying FSM's 2.4x, threat model intact.

Q4 revision: stores are HELD at the arbiter (pendingSearchActive, the
FSM-era mechanism) while their live-tag query shows a scanning entry.
B4 (ReplayQueue searchID wakeup) is DEFERRED: loads measure ~0.7 replay
passes each — the polling fallback is near-optimal once ports are free —
so B4's value no longer justifies its blast radius (scheduler + memory
pipe + 3 interfaces). The searchID/epoch plumbing plan remains in §4
for a future need. Next: B5 (eviction reservation), B6 (FaDCache
wrapper).

## Amendment 3 (2026-07-09): B5 + B6 landed — build order complete

B5 (commit 127f7c5): FaVictimSelector wired into HybDCacheArray; per-MSHR
victim reservations at initMSHR replace the GENUINE-MISS !mshrConflict
serialization. FAMissStress FA walk 35,658 -> 23,054 cycles (-35%);
steady kernel unchanged. En route, FAMissStress exposed a B3 allocation
policy bug (DONE-entry reuse destroyed waiters' results under >4
in-flight misses) — fixed to allocate-into-free-slots-only with
ORPHAN_TIMEOUT expiry (commit 6b8a0a6).

B6: FaDCache.sv (~2,900 lines, old leaky FSM) and FaDCacheIF.sv are
DELETED. The pure-FA build (RSD_USE_FA_DCACHE) now compiles the
HybDCache modules (RSD_HYB_DCACHE_COMPILE derived macro) with activeFA
forced at reset and mode switching disabled (HYB_PURE_FA localparam) —
the wrapper is configuration, not code. mcachectl writes still trigger
the CacheFlushManager flush; only the SA<->FA swap is inert. Regression
target: test-fa (FibonacciFA, FibonacciFA_Steady, FAMissStress), and
FAMissStress joined HYB_TESTS.

B6 acceptance A/B (pure-FA test-1, 8 rows x 8 ways): old FaDCache 24 NG,
wrapper 21 NG — a strict subset; the 3 fixed tests (CacheFlush, Fence,
UncachableLoadAndStore) inherit the Phase-A flush fixes the old copy
never received. All remaining NGs are pre-existing MAX_TEST_CYCLES
timeouts (serial output correct in every case; caps are sized for SA
latency). Pure-FA measurements match the HYB build's FA mode:
FAMissStress walks ~23.1k/23.9k, steady cold kernel 76,424 (HYB-FA:
76,157) — same modules, same behavior in both builds.

## Amendment 4 (2026-07-12): B4 re-evaluated with measurements — RETIRED

Design-3 re-examined B4 (ReplayQueue searchID wakeup) under the post-
probe / preservation economics, per the pre-campaign review. Verdict:
**B4 stays retired**, and the data redirects FA-performance effort to
search parallelism (SEARCH_ROWS_PER_CYCLE).

Measured replay-pass overhead (passes per SERVED access; B4 can only
recover the re-ISSUE cost of these, not the wait itself):

| workload | load passes/acc | store passes/acc |
|---|---|---|
| FibonacciFA_Steady (99% hit) | 0.69 | 0.80 |
| FAMissStress (52% load hit)  | 1.43 | 0.22 |
| RegionRoundTrip              | 1.56 | 0.28 |

Still ~0.7–1.5, matching the ~0.7 that justified the original deferral
(Amendment 2). The passes are dominated by UNAVOIDABLE waiting — the
constant-time full-row search (R1; not reducible without breaking the
security property) and memory latency on misses — neither of which B4
touches; B4 only removes the polling re-issue.

Scaling vs FA_ROW_NUM (FibonacciFA_Steady) is the decisive result:

| FA_ROW_NUM | load passes/acc | FA cycles | search-ACTIVE % |
|---|---|---|---|
| 4  | 0.99 | 49,113 | 43% |
| 8  | 0.69 | 79,792 | 65% |
| 16 | 1.06 | 94,162 | 78% |

Replay churn is FLAT (~1 pass/acc) across FA sizes, so B4's addressable
overhead neither dominates nor grows. What DOES grow is search-active
cycles (43% -> 78%): the FA bottleneck is SEARCH LATENCY, not replay.
B4 cannot reduce search latency; SEARCH_ROWS_PER_CYCLE (the FF-region-W
"design-1" lever) can — at higher rows/cycle a lookup resolves in
fewer cycles, cutting both search-active time AND the residual replays,
making B4 fully moot. Upper-bound check: even if B4 erased ALL load
replay passes at FA=16 (13,548 / 94,162 = 14% of FA cycles), the kernel
is 78% search-active (latency-bound, not issue-bound), so freed issue
slots would not convert to saved cycles.

Conclusion: do NOT implement B4 (its blast radius — scheduler + memory
pipe + 3 interfaces — is unjustified). The §4 plumbing plan is kept for
the record only. Pursue SEARCH_ROWS_PER_CYCLE for FA throughput.

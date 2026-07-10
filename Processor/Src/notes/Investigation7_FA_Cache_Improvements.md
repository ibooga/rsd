# Investigation 7: FA Cache (HybDCache FA subset) — Improvement Plan

Date: 2026-07-09. Scope: the FA controller inside HybDCache.sv (search FSM
~lines 660-900, serve mux ~1041-1155, overrides ~1160-1290, global LRU
~174-225, FA miss-handler paths, arbiter FA gating ~516-530). Grounded in
the SRAM-verification session's findings and the FibonacciFA_Steady
measurements (SA kernel 44,346 cyc vs FA kernel 247,788 cyc = 5.6×, was
108,128 = 2.4× before the same-index interlock).

## Summary judgment

The FA implementation works (test-hyb green, correct data under the SRAM
corruption model) but is structured as a patch stack around one central
mis-design: the search is keyed to (LSU port, tag) instead of to an
address-keyed transaction. Most of the accumulated hacks (STALE_TIMEOUT,
searchResultValid's six invalidation rules, DONE-camping, blind replay
polling) are symptoms of that one choice. The improvement plan below is
ordered so that cheap, high-information items come first and the big
rework comes last, with everything before it still useful after it.

## Priority 1 — Instrument before optimizing (small)

FA cycle counts are hypersensitive to layout (same kernel measured 108k
and 482k cycles across two builds differing only in return-code
encoding). Before tuning, add proper counters (searches started /
completed / invalidated-by-rule / stale-timeouts; serves; replay passes
per load; store arbiter-block cycles; MSHR wait cycles). The existing
real/unique hit counters are unreliable at multi-row (see
fadcache-hit-counters-unreliable memory): they attribute another
address's search result to the sampled request and count replay passes
as unique accesses. Fix: count at serve time only, keyed by the served
request. Without this, hit-rate-driven decisions are steering on noise.

## Priority 2 — FA-precise same-index interlock (small-medium, ~2.3× FA steady-state)

The interlock compares `indexIn`, which in FA mode has only
FA_ROW_NUM=8 values, so stores/loads serialize far too often (FA kernel
108k → 248k cycles when the interlock landed). The mux knows the load's
true target at serve time (searchHitRow/searchHitWay) and the writer's
true target (indexIn + writeWay): compare row+way instead of index for
FA-mode pairs, and defer stores on FA row+way match only. SA mode keeps
the current index compare (correct there).

## Priority 3 — Early-exit + MRU-first search (medium, biggest latency win)

The search FSM always walks all 8 rows even when row 0 hits; hit latency
is ROWS+2 cycles unconditionally. Two standard serial-lookup-cache
techniques:
- Early exit: transition ACTIVE→DONE as soon as a hit is found (a miss
  still needs all rows). Hit latency becomes hitRow+2.
- MRU-first ordering: search rows in an order derived from the global
  LRU state so hot lines are found in 1-2 rows. With early exit, average
  hit latency drops from 10 to ~3-4 cycles.
Optionally later: a small partial-tag filter (2-4 bits per entry, flops)
to skip rows that cannot hit, which also shortens miss determination.

## Priority 4 — Close the MSHR victim-read window (small-medium, correctness)

Residual from the interlock work: an MSHR victim/flush READ colliding
with a same-index store write captures a garbage victim (wrong writeback
address/data on silicon). Fix at the miss handler: snoop same-index
writes during the read window (VICTIM_REQUEST grant → RECEIVE_DATA) and
loop back to VICTIM_REQUEST when one occurred. Retry is cheap and rare.
Also fix the FA-VICTIM debug monitor's stage skew (tag arrays are
ADDR-stage-addressed; the monitor samples TAG-stage registers).

## Priority 5 — Unserialize misses via eviction reservation (medium, MLP win)

GENUINE MISS currently requires !mshrConflict (no other MSHR active), so
miss-level parallelism is 1. The root cause was two MSHRs capturing the
same globalEvictEntry. Generalize the tagValidBitmap speculative-set
trick: at initMSHR, atomically mark the claimed entry MRU in the global
LRU (or keep a small per-MSHR "reserved entry" CAM checked by the evict
selector) so the next miss picks a different victim. Then drop the
!mshrConflict term and let both MSHRs run.

## Priority 6 — The big rework: address-keyed search table (large)

Replace the per-port (port, tag)-keyed FSM with a small search-status
table (2-4 entries), allocated by address like MSHRs:
- A load/store that needs a search allocates (or attaches to) an entry;
  duplicates attach instead of thrashing.
- ReplayQueue holds requesters until the entry completes, exactly as it
  already holds loads on mshrPhase — the wakeup plumbing exists.
- Search results live in the table, not in per-port registers, so
  nothing camps in DONE waiting for "its" tag to come back
  (STALE_TIMEOUT and the tag-mismatch rules disappear), orphaned
  searches from flushed loads just expire, and most of the six
  searchResultValid invalidation rules reduce to one precise rule
  (invalidate on write to the recorded hit row+way).
- Searches from different entries can interleave rows on the tag port
  (the port is only needed one cycle per row), restoring load MLP.
This subsumes the DONE-camping, polling, and livelock machinery — the
FaDCache evaluation identified it as the root architectural issue.

## Smaller items
- Arbiter FA gating hardcodes `mshrCacheReq[0] || mshrCacheReq[1]`
  (HybDCache.sv ~523, FaDCache same): breaks silently if
  CONF_DCACHE_MSHR_NUM changes. Loop over MSHR_NUM.
- Mode-switch flush (~2,931 cycles) does read then invalidate serially
  per way×index; the two accesses could be pipelined across the two
  array ports to nearly halve switch time. Only matters if switching
  becomes frequent.
- Store path in FA: a store's own 8-cycle search bounds store commit
  throughput; with the search table (P6), stores can attach to an
  existing search for the same line.
- Plain DCache.sv: SA flush is still way-0-only and `isFlushReq` is
  dead (pre-existing, Investigation 2) — separate fix, not FA.

## Measurement targets (after P2+P3, before P6)
- FibonacciFA_Steady FA kernel: expect ~248k → well under 100k cycles.
- Add a pointer-chase / strided kernel to separate hit-latency effects
  from miss-serialization effects (P5).

## Measured results (serve-time instrumentation, 2026-07-09)

FibonacciFA_Steady, whole run (SA kernel + switch + FA kernel; FA portion
253,706 cycles):

- Hit rates are NOT the problem: 98.74% load / 99.27% store (serve-time
  counting). The cache holds the working set; all cost is serve-path
  overhead.
- **Stores are the bottleneck, not loads**: 138,194 store replay passes
  for 16,807 served stores (8.2 granted-and-replayed passes per store),
  plus 100,324 store arbiter-block cycles (FA gating). Loads are
  comparatively healthy: 12,225 replay passes for 12,626 hits (~1/load).
- **Search churn**: 16,244 searches started for ~29,700 serves; 8,078
  abandoned from DONE (half of all searches). Under dense two-port
  traffic the searches chronically invalidate each other: long 8-row
  ACTIVE windows plus the conservative invalidation rules leave the
  store's result invalid at serve time, forcing retry -> new 8-cycle
  search -> invalidated again. Search ACTIVE in 41.7% of FA cycles.
- The same-index interlock is NOT a major cost: 4,021 store deferrals +
  44 guard replays. Priority 2 (FA-precise interlock) is demoted to
  minor. The v5-vs-v3 kernel difference (248k vs 108k cycles) is not
  explained by deferral count — the serve-path feedback loop is chaotic
  (also seen as 108k-vs-482k layout sensitivity), so only structural
  fixes stabilize it.

Revised priority order: (1) store serve path + invalidation-rule
robustness — add per-rule invalidation counters to pinpoint which rule
fires at this scale, then narrow it; (2) early-exit + MRU-first search
(shorter ACTIVE windows shrink both latency and the invalidation
exposure window); (3) eviction reservation; (4) search-table rework;
(minor) FA-precise interlock, MSHR victim-read retry (correctness,
unchanged).

## Root cause named (replay-cause + per-rule counters, 2026-07-09)

The invalidation rules are exonerated: R0..R6 fired 0/0/1/0/0/0/168 times.
Store replay passes break down as 126,057 TAG MISMATCH / 12,018 blocked /
2 invalid. The mechanism: the kernel's variables span two cache lines, so
consecutive stores alternate tags; on DONE+mismatch the FSM camps up to
STALE_TIMEOUT=32 cycles waiting for the original tag to return — a policy
inherited from a load-livelock fix, but the StoreCommitter is in-order so
for the store port the original tag CAN NEVER return. Each line
alternation costs ~40 store-port cycles (32 camp + 8 re-search).

Fix: on DONE + mismatch + granted request, the STORE port should restart
the search immediately for the new tag (camping is pure waste there).
Loads keep the camping policy for now (documented livelock history);
their mismatch cost is 6,792 passes, secondary.

## Store-port mismatch fix — applied and measured (2026-07-09)

On DONE + tag mismatch + granted request, the store port now restarts
the search immediately for the new tag instead of camping (stores commit
in order; the mismatched original tag can never be requested again).
Loads keep the camping policy (documented livelock history).

Measured (FibonacciFA_Steady): FA kernel 247,788 -> 106,101 cycles
(-57%); store mismatch replays 126,057 -> 2,005; total store replay
passes 138,194 -> 12,138. test-1 51/51, test-hyb green, corruption-model
run correct (R10=3). Search-ACTIVE occupancy rose 41.7% -> 80.4% of FA
cycles: FA time is now dominated by actual searching, making early-exit
+ MRU-first row ordering the top remaining lever. Load-side mismatch
camping (6,853 passes) is the secondary target — fixing it properly
means addressing the alternating-load livelock, i.e. the search-table
rework.

## Design constraint added (2026-07-09): side-channel resistance

The FA design's motivation is side-channel resistance. This REJECTS
Priority 3 (early-exit + MRU-first): both make hit latency a function of
hit position / recency — a timing oracle for cache contents. The fixed
full-row walk is the security property, not overhead.

Side-channel-compatible performance levers, replacing P3:
- Overlapping constant-time searches (the search-table rework, P6 —
  now the primary performance path as well as the structural fix).
- Uniform fixed-latency reduction (N rows/cycle via tag banking) —
  cost question, later.

Open threat-model questions to settle before the search-table design:
should hit and miss latency be equalized; should replacement be
randomized instead of global-LRU; what is the attacker model
(prime+probe / flush+reload / occupancy)?

## Decisions (2026-07-09, with the user)

- Threat model: position/recency hiding — hit latency independent of hit
  position and access history (constant full-row search preserved);
  hit-vs-miss latency difference accepted.
- Replacement: parameterized victim policy (global tree-LRU vs
  randomized), built for comparable experiments (hit-rate cost vs
  eviction-channel leakage).
- FaDCache.sv: becomes a thin wrapper over the shared FA search
  component; RSD_USE_FA_DCACHE remains a pure-FA build. The shared
  component gets dedicated unit tests (isolated thorough testing is a
  hard requirement).
- Sequencing: correctness sweep first (MSHR victim-read retry, plain
  DCache flush fix, IntMulZynq rand-reset bug), then the search-table
  rework carrying the four requirements (constant-time searches,
  isolated testability, integrated eviction reservation, shared module).

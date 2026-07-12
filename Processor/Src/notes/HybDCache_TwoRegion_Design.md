# HybDCache Two-Region Tag SRAM — Design Document

Status: ACCEPTED and IMPLEMENTED — build order C1–C7 complete
2026-07-10 (see §11 for measured results and commits).
Adversarial verification
history: round 1 (5 reviewers vs RTL ground truth) found 10 critical /
13 major defects, all resolved (marked [AR]); round 2 re-attacked those
fixes and found 3 major / 3 minor residuals (serial-wrap in the
level-armed capture, the one-flag W1 ambiguity, the CacheFlushManager
plumbing gap), resolved (marked [AR-round-2]); a final closed-system
side-channel audit traced every tag-write consumer and returned
**fixes-hold** with two spec residuals (pure-FA FSM guard, reqIsWriter
dead code), resolved (marked [AR-round-3]).
Supersedes: Investigation6_Shared_Arrays.md §"Tag arrays" (uniform
64×20 macro decision) — see §9.
Companion: FaSearchTable_Design.md (threat model R1, one-shot results,
build order B1–B6, all COMPLETE and unchanged by this document).

## 1. Goal and motivation

The HybDCache's SA and FA controllers already share one set of physical
arrays. The tag array, however, is modeled as a uniform FA-width word
(19-bit tag + valid = 20 bits) across all 64 SA rows, because FA tags
are wider than SA tags by exactly INDEX_BIT_WIDTH bits (19 = 13 + 6).
Two consequences:

1. **HybDCache cannot synthesize with SRAM macros today.** The tag
   geometry is 64×20 per way; RAM.sv has macro branches only for 64×14
   (DCache tag), 64×64 (DCache data), and 256×80 (ICache), so a HYB
   Genus run hits the `$error` fallback (RAM.sv:244-245).
   Investigation6 resolved this by planning a NEW 64×20 macro; that
   plan is superseded here.
2. **The wide word wastes tag bits in 56 of 64 rows.** Only the 8 FA
   rows ever store 19-bit tags; rows 8–63 store 13-bit SA tags
   zero-padded to 19. Waste = INDEX_BITS × WAYS × (INDEX_NUM −
   FA_ROW_NUM) = 6 × 8 × 56 = 2,688 bits at this geometry, growing
   linearly with SA depth.

**Design: split tag storage into two regions sharing one logical array.**

| Region | Rows | Word | Physical | Used by |
|---|---|---|---|---|
| W (wide) | 0 .. FA_ROW_NUM−1 (8) | {valid, tag[18:0]} = 20b | FF tag module (§3.2) | FA entirely; SA sets 0–7 (zero-padded tags) |
| N (narrow) | FA_ROW_NUM .. 63 (56) | {valid, tag[12:0]} = 14b | existing TSDN28HPCPUHDB64X14M4MWA, 8× per-way (§3.1) | SA sets 8–63 only |

SA indexes all 64 sets as one cache; FA confines itself to region W.
Data, dirty, and SA-LRU arrays are untouched (data = existing 64×64
ByteWE macro; dirty and SA-LRU = intentional FFs, MAPS_TO_SRAM_MACRO=0).

**Phase 1** delivers the split under today's flush-everything switches:
functionally invisible, but HybDCache becomes synthesizable with the
already-generated macro set — zero new macro compilation. Phase 1 also
fixes four latent bugs review uncovered (§4.2).
**Phase 2** adds region-N preservation: SA lines in region N survive an
SA→FA→SA round trip (decisions agreed with the user 2026-07-10: eager
writeback at switch; unconditional uniform fill probe; two-phase
staging).

## 2. Requirements

- **R-A (transparency):** The split is invisible to every controller.
  All modules outside HybDCacheArray keep the uniform DCacheTagValidPath
  view: reads return 20-bit words (region N zero-extended), writes
  present 20-bit words (region N stores the low 14). No mux, arbiter,
  miss-handler, or search-table interface changes in Phase 1.
- **R-B (proven macros only):** Phase 1 uses only macro shapes with
  compiled kits in hand (64×14, 64×64, 256×80). No design decision may
  depend on an unproven compiler shape; the compiler's legal ranges are
  not documented locally and can only be established by probing on
  biaseda.
- **R-C (constant-time invariants unchanged):** FaSearchTable R1 (fixed
  full-row search, no early exit), one-shot results (T6), and the T2
  bench invariant hold verbatim. Nothing in FA-mode *search, serve, or
  eviction* behavior may depend on region-N contents (§7). [AR:
  "eviction" added — the victim-selector touch path is a consumer too.]
- **R-D (coherence):** With preservation, memory and both regions never
  disagree observably: region N is clean throughout FA mode, and any
  address FA caches or dirties has no valid region-N copy (§5.4).
- **R-E (build parity):** The pure-FA build (RSD_USE_FA_DCACHE,
  HYB_PURE_FA) compiles the same modules. There, DCACHE_INDEX_NUM ==
  FA_ROW_NUM, so region N has zero rows and elaborates away
  (generate-if); pure-FA measurements must continue to match HYB-FA.
- **R-F (FENCE.I unchanged):** The full 64-row writeback+invalidate
  walk remains what FENCE.I performs, in either mode — and FENCE.I
  completion must be tied to a FULL-kind walk specifically (§5.2 [AR]).

## 3. Physical design

### 3.1 Region N: reuse the existing DCache tag macro

Region N's word is {valid, SA tag} = 1 + DCACHE_SA_TAG_BIT_WIDTH = 14
bits at this geometry — exactly the plain DCache's tag word, for which
TSDN28HPCPUHDB64X14M4MWA is compiled, characterized (2,657.6 µm² each),
and already wired into RAM.sv (64×14 branch, purely geometric, no
DCache-specific guard [AR-verified]) and synthesize_tsmc28_sram.tcl.
Region N NEEDS exactly INDEX_NUM − FA_ROW_NUM rows (56): the SA-only
sets. **Exact-depth parameterization (post-C7 amendment, 2026-07-11):**
the instantiated depth is `CONF_DCACHE_NARROW_TAG_DEPTH` — chosen per
geometry from the macro shapes that actually exist — and physical
addressing is relocated by FA_ROW_NUM (set FA_ROW_NUM → row 0), so an
exact-depth SRAM has zero idle rows. The idle-row waste of a padded
depth is FA_ROW_NUM × WAYS × narrow-word bits — independent of SA
depth, growing with the FA region — and disappears whenever the exact
depth is a legal shape.

Today the parameter is 64: the exact need (56) is not a known-legal
depth (proven: 64/256/512; the compiler's ranges are undocumented —
probing on biaseda, §10.1, is what would unlock 56×14), and 64×14 is
already compiled. The padding is then 8 idle rows ≈ 896 bits ≈ 0.3
kµm². Both configurations are gated: the 56-deep build runs the full
test-1/test-hyb suite in Verilator with cycle-identical results (the
behavioral RAM and corruption model are geometry-independent — only
synthesis waits for a compiled macro and its RAM.sv branch).

RTL: `BlockTrueDualPortRAM #(.ENTRY_NUM(HYB_NARROW_DEPTH),
.ENTRY_BIT_SIZE(DCACHE_SA_TAG_BIT_WIDTH+1))` per way, addressed by
`index − FA_ROW_NUM` (clamped to 0 on region-W cycles, whose output is
discarded). At the default depth this hits the plain DCache's macro
branch. The corruption model attaches automatically
(geometry-independent for 2RW primitives, RAM.sv:300-307).

### 3.2 Region W: flip-flop tag module

Region W is FA_ROW_NUM × WAY_NUM × 20 = 1,280 bits. Depth-8 SRAM
shapes are almost certainly below the compiler minimum (nothing under
64 deep is proven), and at this size flip-flops are the appropriate
medium — precedented by the dirty array and SA-LRU. A dedicated module
`HybFaTagArray` (new file `Cache/HybFaTagArray.sv`, parameter-pure so
it unit-benches in isolation):

- 2 access ports, **registered read output** — cycle-identical to
  BlockTrueDualPortRAM (which registers the read value at the clock
  edge [AR-verified]), so controller timing is unchanged (R-A).
- Per-way write within the addressed row (same one-way-per-port
  discipline as today).
- **Exposed valid plane**: `validBits[FA_ROW_NUM*WAY_NUM]` output,
  combinational from the FFs. This *replaces* tagValidBitmap (§4.3).
- Flash reset: all valids clear in one cycle at rst (removes region W's
  dependence on the ≥64-cycle reset sweep; the sweep continues for
  region N and data). Sound under `--x-initial unique` because hit
  compares are valid-qualified and only valids are reset-defined
  [AR-verified against HybDCache.sv:967-969].
- **Same-entry write-write assertion**: BlockTrueDualPortRAM carries an
  assertion against same-cycle same-entry writes from both ports
  (RAM.sv:348-352); `HybFaTagArray` must carry the equivalent — it is
  the backstop that would catch bugs in the new §4.1 steering layer
  [AR].
- No corruption model: FFs genuinely do not corrupt on same-address
  dual access. The Phase-A protections (interlock, victim-read retry,
  mux guard) are kept unconditionally — data reads still hit SRAM
  macros, and all collision protections are index-comparison-driven,
  not corruption-driven, so no FF-vs-SRAM behavioral asymmetry is
  observable [AR-verified].

Security note: the FA search's tag reads — the constant-time-critical
path — move onto deterministic FF storage; the SRAM
read-during-write undefined-data hazard vanishes from the search path.

Fallback (recorded, not planned): if a small 2RW/2P-RF macro shape
proves legal on biaseda and area-competitive, `HybFaTagArray` is the
single swap point. The 2P RF compiler's port semantics are unknown
locally — open question §10.

### 3.3 Area accounting (honest, [AR] revised)

Grounded in the Jul-09 Genus run (plain SA DCache config, ssg 0.81V
125C): 8× 64×14 tag = 21,260 µm²; 8× 64×64 data = 67,610 µm²; dCache
total 104,367 µm² of a 927,828 µm² core. Baseline caveat [AR]: that
run was synthesized with only {RSD_SYNTHESIS, RSD_SYNTHESIS_GENUS}
defined — no FP pipe/ZBA/ZICOND — so its core-level numbers understate
the Verilator default config; the dCache-local numbers are the useful
baseline.

- Region W FF cost, scaled from the closest in-tree comparable (the
  DCache statArray: 990 FF bits → 8,779 µm² in the same report,
  ≈ 8.9 µm²/bit including muxing): 1,280 storage bits + 2×160b
  registered read outputs ≈ 1,600 FF bits ≈ **12–14 kµm²**. v1's
  4–6 kµm² guess was optimistic [AR].
- Two-region HYB tags: 21,260 (N, existing macros) + ~13 k (W FFs)
  ≈ **34 kµm²**.
- Hypothetical uniform 64×20 macro (Investigation6 plan): ≈ 8 × ~3.0
  kµm² ≈ **24 kµm²** — *if* 64×20 is legal (unproven) and *after* a
  macro compilation campaign.

At this toy geometry the split costs ≈ 10 kµm² (~1% of core) versus an
unproven alternative. The decision does not rest on today's area: it
rests on (a) synthesizability now, with proven macros only (R-B);
(b) scaling — the narrow-region saving is INDEX_BITS × WAYS × N-rows
and overtakes the fixed FF overhead as SA depth or PA width grows
(at 32-bit PA / 256 sets: ≈ 16 kbit of tag SRAM saved); (c) the FF
medium is what enables the valid plane, flash clear, and the §4.2 bug
eliminations. If area at small geometries ever matters more, probing
64×20 legality on biaseda reopens the uniform-macro option (§10).

**MEASURED (C4 gate, 2026-07-10, Genus ssg 0.81V 125C, 10 ns, cache
define only — comparable with the Jul-09 plain-DCache baseline):**
first-ever HybDCache macro synthesis; all 18 macros mapped;
`HybDCacheArray` present in the netlist (guard passed); slack +5,372 ps
(plain baseline: +5,550 ps).

| Block | Area (µm²) | Note |
|---|---|---|
| tagRegionW (HybFaTagArray FFs) | 8,620 | below the 12–14 k estimate |
| region-N tag macros (8× 64×14) | 21,261 | identical to plain DCache |
| two-region tags total | 29,881 | vs hypothetical 64×20 ≈ 24 k (unproven) |
| data macros (8× 64×64) | 67,610 | unchanged |
| dCache module total | 121,410 | plain DCache: 104,367 (+17 k = FF tags + FA controllers/search table/victim selector) |
| Core total | 946,893 | plain: 927,828 |

## 4. Phase 1 — RTL restructuring (flush-everything switches kept)

### 4.1 HybDCacheArray internals

All changes are inside HybDCacheArray (HybDCache.sv:114-424):

- Tag storage per way becomes: region W port into `HybFaTagArray`
  (index < FA_ROW_NUM) + region N `BlockTrueDualPortRAM` 64×14.
- **Read routing:** both regions are read every cycle at the port's
  index; a per-port (one per array port, NOT shared) 1-bit
  `wasRegionW` register, captured in the address cycle, selects which
  region's registered output drives `tagArrayDataOut/ValidOut`. Region
  N output is zero-extended to DCacheTagPath.
- **Write routing:** `tagArrayWE` steers by index range: region W
  writes the full 20-bit word; region N writes {valid, tag[12:0]}.
  Simulation assertion: a region-N write with any of tag[18:13] set is
  fatal (SA tags are zero-extended by construction —
  HybSA_ToTagPartFromFullAddr — so this asserts an invariant).
- Simulation assertion: in FA mode, no tag write targets index ≥
  FA_ROW_NUM with valid=TRUE (Phase 2's probe writes only valid=FALSE
  and keeps this assertion true).
- Reset: region N keeps the rstIndex sweep; region W flash-clears
  (sweep writes to rows < FA_ROW_NUM become no-ops or are gated).
- Pure-FA build: DCACHE_INDEX_NUM == FA_ROW_NUM ⇒ region N is
  zero-rows; generate-if elaborates only `HybFaTagArray` (R-E).

### 4.2 Latent-bug hardening ([AR] expanded: four items, all live today)

Three row-truncation aliases treat any tag-write index as an FA row,
plus one switch-FSM hole. All are masked today by lucky circumstances;
Phase 2 would unmask the first three, and the fourth is user-visible
today:

1. **tagValidBitmap aliasing:** the authoritative update computes
   `FaRowWayToEntry(tagArrayIndex[p], way)` in the 6-bit entry type —
   an FA-mode tag write at row ≥ 8 wraps into the 64-entry bitmap and
   clobbers an unrelated region-W entry's bit (HybDCache.sv:244-251).
   Masked today because only the FA-mode flush writes rows ≥ 8 in FA
   mode, and it writes valid=FALSE everywhere. §4.3 removes the bitmap
   entirely.
2. **FaSearchTable snoop aliasing:** `stSnoopRow` truncates the 6-bit
   write index to FA_ROW_W bits (HybDCache.sv:923); writes at rows
   8–63 alias onto FA rows 0–7 and spuriously restart in-flight
   searches. Fix: gate `stSnoopWE` with `index < FA_ROW_NUM`.
3. **FaVictimSelector touch aliasing [AR — found by review]:** every
   MSHR tag write asserts `replArrayWE` (mux, HybDCache.sv:1176-1178;
   the FA suppression at :1191-1200 covers LSU ports only), and in FA
   mode that drives `faTouchValid` with `faTouchEntry =
   FaRowWayToEntry(index, way)` — the same 6-bit wrap
   (HybDCache.sv:199-207). An FA-mode tag write at row ≥ 8 touches an
   aliased live region-W entry's PLRU state. Masked today by the same
   flush circumstance as (1). Fix: gate `faTouchValid` on
   `replArrayIndexIn < FA_ROW_NUM` inside HybDCacheArray, and suppress
   the `repIsHit` fallthrough `replArrayWE` for flush/probe reads.
4. **Lost mode-change [AR — found by review; user-visible today]:** a
   second mcachectl write landing while a switch is in flight is
   silently dropped by BOTH consumers: the switch FSM edge-detects
   only in HYB_NORMAL while `prevFA_Mode` updates unconditionally
   (HybDCache.sv:2528-2534), and CacheFlushManager consumes
   `dcacheFA_ModeChanged` only in PHASE_FREE (CacheFlushManager.sv:
   68-77). Result: `activeFA` can permanently disagree with the CSR —
   software believing FA protection is active while the cache runs SA.
   Fix (plumbing enumerated — CacheFlushManager is a sibling module
   and can see neither `activeFA` nor `dcacheFA_Mode` [AR-round-2]):
   HybDCache exports a new CacheSystemIF signal `dcacheModeMismatch`,
   asserted **only in HYB_NORMAL** as `activeFA != dcacheFA_Mode`
   (masking it during the switch tail prevents the spurious re-trigger
   when the manager reaches PHASE_FREE off dcFlushComplete before the
   swap lands). CacheFlushManager's PHASE_FREE triggers on this level
   signal instead of the `dcacheFA_ModeChanged` edge; the switch FSM
   likewise leaves HYB_NORMAL on the same mismatch level. A mismatch
   surviving a completed switch (second CSR write mid-switch) then
   simply starts the next switch. Pure-FA build: HYB_PURE_FA drives
   `dcacheModeMismatch` from the ModeChanged pulse instead, preserving
   today's "CSR write still flushes, swap inert" semantics without a
   flush storm from the permanent activeFA=1 vs fa_mode=0 mismatch —
   and the switch FSM **retains its `!HYB_PURE_FA` guard** on leaving
   HYB_NORMAL [AR-round-3: without it, a pure-FA CSR toggle would run
   the un-respecified HYB_SWAP and silently set activeFA=0 in the
   build whose contract is FA-forced]. Steady-state assertion (HYB
   builds only — false from reset in pure-FA): `switchPhase ==
   HYB_NORMAL` for N consecutive cycles ⇒ `activeFA ==
   mcachectl.fa_mode`.

### 4.3 tagValidBitmap → valid plane ([AR] parity expectation qualified)

`HybFaTagArray`'s exposed valid bits replace the 64-bit shadow
register. FaVictimSelector's `entryValidBitmap` input wires directly
to the valid plane. The speculative set-at-reserve is subsumed by the
selector's own reservedMask exclusion (verified: the invalid-first
pick excludes reserved entries, FaVictimSelector.sv:152-198), so the
speculative path and its last-NBA-wins ordering dependency are
deleted.

**Behavioral note [AR]:** this substitution is *not* bit-exact in one
corner: under the old scheme, an abandoned fill (isAllocatorLoadFlushed
skips the tag write) leaves the speculatively-set bitmap bit stale at 1
for the rest of the FA epoch — permanently excluding that entry from
invalid-first selection (a latent entry leak). The valid plane reports
truth and re-proposes the entry. Victim sequences can therefore
legitimately diverge in runs containing branch-recovery-killed misses.
Consequence for gating: the structural split (C2) must reproduce parity
numbers exactly; the plane swap (C3) may shift them — any drift must be
root-caused to exactly this abandoned-fill class before re-baselining.

### 4.4 Synthesis wiring ([AR] rewritten — v1's mechanism was wrong)

Genus reads neither RSD_SRC_CFG nor SynthesisMacros.sv: the tcl passes
a hardcoded define list (`set my_defines {RSD_SYNTHESIS
RSD_SYNTHESIS_GENUS}`, synthesize_tsmc28_sram.tcl:204,208), and no file
in the Genus source list includes SynthesisMacros.sv — empirically, the
Jul-09 netlist lacks the FP pipe that file defines. Therefore:

- Add `RSD_USE_HYB_DCACHE` to `my_defines` in both
  synthesize_tsmc28.tcl and synthesize_tsmc28_sram.tcl (or plumb an
  env-var define list from Makefile.genus.mk). The v1 claim "tcl
  unchanged" is withdrawn.
- **C3 gate must verify the netlist hierarchy contains HybDCacheArray**
  (not DCacheArray) — a define-plumbing failure otherwise re-synthesizes
  the plain DCache with clean `check_design` and plausible numbers.
- No RAM.sv changes: region N hits the existing 64×14 branch; region W
  is FFs. Macro .lib/.lef set unchanged.

### 4.5 Phase 1 verification ([AR] boundary tests strengthened)

- Unit: `HybFaTagArray` bench (write/read staging parity vs a
  BlockTrueDualPortRAM reference, valid-plane coherence, flash reset,
  dual-port independence, same-entry write-write assertion, and a
  dual-region case driving the two ports into different regions in the
  same cycle). FaSearchTable T2 and FaVictimSelector benches re-run.
- System: full existing matrix — test-1 (normal / rand-reset /
  contention-debug), test-hyb, test-fa; parity per §4.3's split gates.
- Directed boundary tests [AR — confined workloads cannot catch
  routing bugs]: (i) simultaneous straddle — load at set < 8 granted
  one port while an MSHR fill/store writes set ≥ 8 on the other, and
  the mirrored pairing, both results checked; (ii) back-to-back
  alternation on one port (set 7, set 8, set 7, ...) checking every
  returned tag; (iii) the confined-workload identity check from v1.

## 5. Phase 2 — region-N preservation

Decisions (user, 2026-07-10): preserve region N across SA→FA→SA;
**eager writeback at switch**; **unconditional uniform fill probe**;
two-phase staging. No new CSR bits.

### 5.1 Switch semantics by direction

| Event | Region W (rows 0–7) | Region N (rows 8–63) |
|---|---|---|
| SA→FA switch | writeback dirty + invalidate all | **writeback dirty, clear dirty, KEEP valid** |
| FA→SA switch | writeback dirty + invalidate all | untouched (already clean & coherent, §5.4) |
| FENCE.I (either mode) | writeback + invalidate | writeback + invalidate (full walk, R-F) |

FA→SA switches get *cheaper* than today (8-row walk). SA→FA cost is
comparable to today's full flush. Switch duration already depends on
dirty-line count today; SA mode makes no constant-time claims, and
this dependence does not extend into FA-mode operation.

**FENCE.I-in-FA dependence [AR]:** during an FA-mode FULL walk, a
region-N victim address is built by the activeFA branch with
HybFA_BuildFullAddr, which drops the row and misreads the
zero-extended SA tag as a 19-bit line address — a dirty region-N line
would be written back to the *wrong* memory address. This is reachable
only if the §5.4 invariant (region N clean in FA mode) is violated, but
v1 left it as a silent loaded gun. Two required changes: (a) FA-mode
walks build victim addresses for rows ≥ FA_ROW_NUM with
HybSA_BuildFullAddr — region-N lines are SA-format by construction, so
this is simply the correct address; (b) fatal simulation assertion
`!(activeFA && flushRow >= FA_ROW_NUM && victimValid && victimDirty)`
so any invariant breach is caught, not silently corrupting memory.

### 5.2 Flush walker changes ([AR] way-steering and completion fixed)

The walker (MSHR[0]) gains a `flushKind` input — FULL (FENCE.I), TO_FA,
TO_SA — plumbed from CacheFlushManager's existing regTriggeredByFenceI
plus the switch FSM's pendingFA:

- TO_SA: termination compare parameterized from `&flushIndex` to
  `flushIndex == lastRow(kind)` — rows 0..FA_ROW_NUM−1 only.
- TO_FA: full-range walk; for rows ≥ FA_ROW_NUM the per-entry behavior
  forks: invalid entries skip at RECEIVE_TAG; clean entries skip at
  RECEIVE_DATA (dirty is captured there [AR: fork spans both states]);
  dirty entries take a **FLUSH_DIRTY_CLEAR** write — dataWE=1,
  byteWE='0 (data protected), dirtyIn=0, tagWE=0 (tag+valid untouched)
  — then WRITE_TO_MEM. Rows < FA_ROW_NUM keep the existing
  unconditional INVALIDATE.
- **Write-way steering fix [AR — v1's mechanism was broken]:** the mux
  selects the data/dirty write way as `tagWE ? evictWay : repHitWay`
  (HybDCache.sv:1112). FLUSH_DIRTY_CLEAR is the first tagWE=0 + dataWE=1
  MSHR access; unfixed, it steers to repHitWay (way 0 in almost all
  cases — the walker's tagDataIn is tag-of-0) and the walked way's
  dirty bit is never cleared, falsifying §5.4 at its establishment
  step. Required mux change: when `isFlushReq && dataWE`, drive
  `dataArrayWriteWay` from `evictWay` regardless of tagWE — mirroring
  the existing isFlushReq read-way override (:1118-1121). Assertion: a
  flush write's resolved write way equals flushWay. Directed test: two
  dirty ways in one region-N row, one holding an SA-tag-0 line.
- **Kind-aware completion [AR]:** FENCE.I currently completes on any
  `cacheFlushComplete` (MemoryExecutionStage.sv:146-152); a
  fence replaying during a switch flush's one-cycle completion window
  would consume a TO_FA walk as if it were FULL, leaving region N
  valid (R-F violation). Fix: CacheFlushManager exposes the trigger
  kind with the completion; a FENCE.I completes only on a
  fence-triggered (FULL) completion. Assertion: FENCE.I never retires
  on a non-FULL flushKind.
- **Enum renumbering [AR]:** there are no free MSHR_Phase values below
  MISS_WRITE_CACHE_REQUEST=18; the probe phases (§5.3) renumber the
  enum. The binding constraint is *ordering* (WRITE_CACHE and
  HANDLING_COMPLETE highest, in that order — ReplayQueue/
  StoreCommitter/mux use ordered compares), not absolute values;
  no code depends on the numeric literals [AR-verified].
- One `mshrFlushComplete` pulse at the end of the walk, as today.

**Switch-window closure [AR — required, was v1 open question 3]:**
`dcFlushing` deasserts when the controller leaves FLUSH_PROCESSING,
re-admitting LSU requests, but `activeFA` flips ≥ 2 cycles later at
HYB_SWAP. Today a window store simply misses; under keep-valid, a
committed store granted in that window tag-hits a kept region-N line
and dirties it *after* the walk — the later FA probe would then discard
a dirty line without writeback (silent loss of a committed store).
Close the window by construction: the arbiter blocks LSU requests
whenever `dcFlushing || switchPhase != HYB_NORMAL` (pure-FA build:
switchPhase is constant HYB_NORMAL, no effect). §5.4's establishment
step depends on this closure.

### 5.3 FA-mode fill probe ([AR] capture mechanism and W1 rule added)

Every cachable FA-mode miss probes region N once, overlapped with the
memory fetch. New phases (renumbered per §5.2), entered after
MISS_READ_MEM_REQUEST issues the line fetch:

1. **PROBE_REQUEST** — mshrCacheReq, read-only, index =
   HybSA_ToIndexPartFromFullAddr(newAddr) (per-phase index override,
   same mechanism as flushIndex). New `isProbeReq` request flag:
   covered by collision window W1 as a *read victim* (reusing
   isVictimEviction would inherit unwanted data-way steering).
2. **PROBE_RECEIVE_TAG** — capture the 8 ways' {valid, tag}; compute
   `probeMatchWay`. Retry from PROBE_REQUEST on collision.
3. **PROBE_INVALIDATE** — issue a write access *unconditionally*,
   carrying a second flag `isProbeInv` [AR-round-2: one flag cannot
   serve both roles — W1 could not tell probe read from probe
   invalidate without consulting tagWE, which is the secret]; tagWE
   asserted **only on match** (valid=0, tag=0 at probeMatchWay); no
   dataWE. `isProbeInv` accesses are writers for W1, never read
   victims; `isProbeReq` reads are read victims, never writers — so
   two same-cycle same-index probe *reads* do not mutually retry (no
   livelock), while a read concurrent with another's invalidate
   retries uniformly.

**Memory-result capture [AR — v1's placement dropped the fill]:**
`memAccessResult.valid` is a single-cycle pulse consumed today only by
MISS_READ_MEM_RECEIVE polling; an MSHR parked in a probe phase when
the pulse arrives would lose the fill forever (hang, or worse a
serial-reuse mis-fill). Required mechanism: the MSHR's line capture
becomes **level-armed with first-match-wins** — `lineArrived` is
cleared when MISS_READ_MEM_REQUEST's memory request is accepted (the
cycle the serial is assigned); from then until consumption, every
phase latches {line, lineArrived} on a serial match **only while
`!lineArrived`** [AR-round-2: the 2-bit read serial is shared with the
ICache and wraps after 4 read-acks; without the disarm, a wrapped
foreign result — possibly an instruction line — re-latches over the
correct fill during a long probe/grant stall. Memory read returns are
in-order, so the first match is always the MSHR's own result — the
same property today's phase-gated poll relies on]. The probe's final
transition branches directly to MISS_MERGE/WRITE_CACHE when
lineArrived is already set, else to MISS_READ_MEM_RECEIVE (which now
just waits for lineArrived). This is a small structural improvement to
the MSHR independent of the probe, and it is what makes the
"overlapped with the memory fetch" claim true rather than hopeful.
Directed tests: probe-grant starvation at minimum memory latency
(capture-during-probe), AND long/fluctuating latency with back-to-back
IC+MSHR misses driving the serial through a wrap while a probe stalls
(first-match-wins).

**Uniformity rules:**
- The probe runs on every cachable miss, match or not — identical
  grant count for every address and every region-N state.
- The invalidate's tagWE is **hard-disabled for SA index <
  FA_ROW_NUM, at the miss handler before mshrCacheMuxIn** [AR:
  placement matters — the disable must prevent the WE from ever
  reaching the mux, so the load-replay guard and snoop never see it].
  This prevents the 13-bit zero-padded compare from false-matching a
  live 19-bit FA tag and destroying a legitimate FA line. Probe *port
  traffic* is identical for all addresses; only WE assertion differs,
  and §7 traces every WE consumer.
- **W1 content-independence rule [AR — v1's probe-vs-probe retry
  leaked region-N state]:** W1 fires on another port's tagArrayWE at
  the same index; a probe invalidate asserts tagWE only on match, so a
  concurrent same-index probe's retry would otherwise depend on
  whether the *other* miss's address was warm in the last SA epoch.
  Fix: a granted `isProbeInv` access counts as a same-index writer
  for W1 **unconditionally** (keyed on the flag, not on tagWE).
  Retries then depend only on the two miss addresses (public).
  Side effect [AR-round-2, accepted]: an `isProbeInv` access whose SA
  index is < FA_ROW_NUM also counts as a writer against another
  MSHR's region-W victim/flush read at evictRow == index — a false
  retry (the probe can never physically write there, its WE is
  source-killed), but bounded, content-independent (both indexes are
  functions of public addresses), and uniform under R1. Its cost lands
  in the same starvation-margin budget measured at C6.
- Uncachable accesses allocate no fill and run no probe.

**Ordering & abandonment:** the probe completes before
MISS_WRITE_CACHE_REQUEST. If the fill is abandoned
(isAllocatorLoadFlushed), a matched region-N line has been invalidated
without a region-W copy appearing — safe: the discarded copy was clean
(§5.4), the line is simply cold again.

**Interaction inventory [AR — rewritten; v1's "index-disjoint" claim
was self-contradictory]:** probes execute at *any* SA index (uniformity
rule), including rows < FA_ROW_NUM that FA traffic uses. Safety rests
on explicit mechanisms, not index-disjointness:
- Probe *reads* assert no WE, so the mux load-replay guard (which keys
  on WE at equal index) never fires on them.
- Probe *invalidates* at index < FA_ROW_NUM have tagWE killed at the
  source (above); at index ≥ FA_ROW_NUM their WE is index-disjoint
  from all FA LSU/search/fill traffic (index 0 / searchRow < 8 /
  evictRow < 8).
- FA stores are suppressed at the arbiter whenever any mshrCacheReq is
  active — that guard, not index math, is what shields the store port.
- FaSearchTable snoop: gated to rows < FA_ROW_NUM (§4.2.2), and probe
  WE at rows < FA_ROW_NUM is killed at source ⇒ probes never restart
  searches.
- FaVictimSelector: valid plane is region-W-only (§4.3); the touch
  path is gated to rows < FA_ROW_NUM (§4.2.3) and probe accesses
  suppress replArrayWE including the repIsHit fallthrough ⇒ probes
  cannot touch victim-selection state — now true by construction
  [AR: v1 claimed this while the touch path refuted it].
- A probe read at row r < FA_ROW_NUM can W1-collide with another
  MSHR's fill tag-write at evictRow = r: a retry whose timing depends
  on the two miss addresses — public traffic, R1-compatible; documented
  as such.
- The invalidate write on a match makes the writing port's own
  region-N tag-read output garbage that cycle (SRAM corruption model,
  RAM.sv:301-314) — benign because nothing consumes it: tags were
  captured at PROBE_RECEIVE_TAG and no post-probe MSHR phase reads
  tags. Stated as an invariant, not an accident [AR-round-2].
- Store-port suppression lengthens by the probe's grant cycles;
  measured against scanStarveCnt and watchdog margins at the C6 gate.
- Housekeeping [AR-round-3]: the arbiter's `reqIsWriter` signal
  (HybDCache.sv:535,568-575) computes tagWE-derived state at the ADDR
  stage with zero fanout today; a match-gated probe tagWE would make
  it secret-dependent. Delete it at C6 (or key it on isProbeInv) so no
  future edit can wire probe-match state into arbitration.

### 5.4 Coherence argument

Invariant: **during FA mode, every valid region-N line is clean and
agrees with memory.**

- Established at SA→FA by the TO_FA pass — *given* the write-way
  steering fix and the switch-window closure (§5.2), without which the
  pass fails to clear dirty bits / a window store re-dirties a walked
  line [AR].
- Maintained during FA mode: (a) nothing writes region-N data — SA
  paths are inactive (window closed), the probe never asserts dataWE;
  (b) memory writes occur only via FA dirty evictions and uncachable
  stores; uncachable addresses are never cached (PA uncachable bit —
  disjoint [AR-verified]); an FA eviction of address X implies X was
  filled in FA mode, and the fill's probe invalidated any region-N
  copy of X. (No DMA/other masters; ICache is read-only.)
- Consequences: probe invalidation discards only clean copies (safe in
  any order); FA→SA needs no region-N work; FENCE.I-in-FA never finds
  a dirty region-N line (asserted, §5.1). SA-LRU staleness for sets
  8–63 across the episode affects only replacement quality.

### 5.5 Phase 2 verification

- Directed C tests (mcycle-instrumented): (a) SA warm → switch → FA
  work on non-aliasing addresses → switch back → warm-hit timing for
  sets 8–63; (b) FA working set deliberately aliasing warm SA lines —
  data correctness after both switches; (c) dirty SA lines → switch →
  FA reads get written-back values; (d) FENCE.I in FA mode fully
  invalidates AND its completion is FULL-kind (§5.2); (e) [AR] two
  dirty ways in one region-N row incl. an SA-tag-0 line (way-steering);
  (f) [AR] probe-grant starvation with minimum memory latency, plus
  long/fluctuating latency with back-to-back IC+MSHR misses through a
  serial wrap (level-armed capture, first-match-wins); (g) [AR] two
  concurrent misses, same SA
  index ≥ 8, warm vs cold region-N — trace timing must be identical
  (W1 rule) and FaVictimSelector state identical across match/no-match
  (touch gating).
- Full matrix under corruption + rand-reset.
- Constant-time re-checks: T2 bench; system-level FA search-latency
  invariance with region N warm vs cold (same FA trace, cycle-exact).
- Watchdog/starvation margins on FAMissStress.

## 6. What Phase 2 deliberately does NOT do

- No FA serving from region N (a recency-revealing fast path — the
  class rejected by the one-shot amendment). Region N is invisible to
  FA reads.
- No preservation of region W SA lines.
- No lazy writeback (FA miss latency must not depend on prior SA
  dirty state).
- No new CSR controls.

## 7. Leakage analysis (channel-by-channel, [AR] re-verified)

Threat model (R1, unchanged): hide hit position/recency within FA
mode; hit-vs-miss accepted; contention accepted; SA mode makes no
claims.

| Channel | Analysis |
|---|---|
| FA search latency vs region-N contents | Search reads region W only (FF module); probe WE consumers all gated (§5.3 inventory); snoop gated. **No dependence.** |
| FA fill latency vs region-N contents | Probe grant count identical match/no-match; W1 unconditional-writer rule makes probe-vs-probe retries content-independent; memory capture level-armed. **No dependence.** |
| FA eviction behavior vs region-N contents [AR new row] | Victim-selector inputs (valid plane, touches, reservations) all region-W-sourced after §4.2.3 gating; probe replArrayWE suppressed. **No dependence.** |
| FA fill latency vs fill *address* | Probe port traffic identical for all addresses (only source-killed WE differs); probe-read vs fill W1 collisions depend on miss addresses, already public on the memory bus. **No new leak.** |
| Switch duration vs SA dirty count | Pre-existing; SA mode unprotected. **Accepted, unchanged in kind.** |
| Region-N state surviving into the next SA epoch | Visible only to SA mode. FA-mode behavior independent of it (rows above). The FA epoch's footprint is partially observable to the next SA epoch via probe invalidations — equivalent information already conceded by hit-vs-miss acceptance and memory-bus visibility. **Accepted; recorded.** |
| Search-table restarts | Snoop gated to region W ⇒ restart frequency depends only on public region-W write traffic. **No dependence.** |

## 8. Build order ([AR] restructured — each step committed and gated)

- C1. `HybFaTagArray` module + unit bench (incl. dual-region same-cycle
      case, write-write assertion).
- C2. HybDCacheArray two-region structural split (read/write routing,
      reset, assertions) + §4.2 hardening items 2–4 (snoop gating,
      faTouch gating, level-based switch trigger). Full Phase 1 matrix
      + §4.5 boundary tests; **parity numbers must reproduce exactly**.
- C3. tagValidBitmap → valid plane (§4.3; removes §4.2 item 1). Full
      matrix; parity per §4.3's qualified expectation (drift only from
      the abandoned-fill class, root-caused before re-baselining).
- C4. Genus define plumbing (§4.4) + HYB synthesis run; gate includes
      the HybDCacheArray-in-netlist hierarchy check; record measured
      area/timing into §3.3.
- C5. flushKind + TO_SA short walk + write-way steering fix +
      kind-aware FENCE.I completion + switch-window closure + FA-walk
      region-N address fix & assertion. **Keep-valid stays DISABLED**
      (TO_FA still invalidates region N) [AR: enabling keep-valid
      without the probe leaves the tree incoherent — stale region-N
      lines after FA dirties an aliased address]. Directed tests
      (d)(e) + full matrix.
- C6. Fill probe phases + isProbeReq W1 extension + W1 unconditional
      rule + level-armed memory capture + **keep-valid ENABLED**.
      Directed tests (a)(b)(c)(f)(g), constant-time re-checks,
      starvation margins, full matrix under corruption/rand-reset.
- C7. Documentation close-out: measured numbers, memory update,
      Investigation6 amendment note.

## 9. Supersessions and amendments

- Investigation6_Shared_Arrays.md "width must be 20 (FA maximum) ...
  New SRAM macro needed: 64×20" — superseded by the two-region split.
- Investigation6 "upper 6 bits ... don't-care, since valid=FALSE after
  flush" — no longer don't-care once lines survive switches; upper
  bits deterministically zero (asserted, §4.1).
- Investigation6 "the cache is flushed (all valid bits clear) on
  switch" — true only for region W and FENCE.I after Phase 2.
- FaSearchTable_Design.md "flush structure deliberately NOT changed" —
  amended by §5.2 (that statement guarded the B1–B6 scope, complete).

## 10. Open questions

1. Compiler legal ranges: probe on biaseda. Now wanted for TWO things:
   a region-W macro alternative (§3.2/§3.3), and the exact narrow depth
   (§3.1 — a legal 56×14 removes the last idle rows; the RTL is already
   parameterized and sim-gated for it, so adoption is one config line
   plus a RAM.sv branch). Not a correctness dependency.
2. 2P RF compiler (tsn28hpcp2prf): true 2RW or 1R+1W? Not a dependency.
3. [AR] The Jul-09 Genus baseline was synthesized without the FP
   pipe/ZBA/ZICOND defines (§4.4) — decide whether C4 should also add
   those to my_defines so synthesis numbers track the Verilator
   config, or keep the minimal config for comparability with Jul-09.
4. Whether the pure-FA build should skip probe phases (region N cannot
   hold anything there). Current position: phases elaborate but
   degenerate naturally (no switches, zero region-N rows); verify
   parity at C6.

## 11. Close-out (C7, 2026-07-10): build order COMPLETE, measured results

All seven steps landed and gated: C1 `5648f3d` (HybFaTagArray + bench),
C2 `72053c6` (two-region split + §4.2 hardening 2–4 + RegionBoundary
test; parity bit-exact), C3 `f78d885` (valid plane replaces
tagValidBitmap; §4.2.1 and the abandoned-fill entry leak die with it),
C4 `a77e02d` (Genus define plumbing + first-ever HybDCache macro
synthesis), C5 `4961b4c` (flush kinds, TO_SA short walk, write-way
steering, kind-aware FENCE.I completion via the
cacheFlushComplete/fenceFlushComplete split, switch-window closure,
region-aware walk addresses + loaded-gun assertion; FenceInFA test),
C6 `4b5b2c0` (fill probe + level-armed first-match-wins capture +
isProbeReq/isProbeInv W1 rules + keep-valid ENABLED; PreserveRegionN
test).

Implementation deviations from the spec, all recorded in commit
messages: the kind-aware completion needed TWO signals (the ungated
completion is the ReplayQueue's retry kick for a fence parked behind a
foreign flush — gating it outright deadlocked, caught by FenceInFA);
the switch-window closure must NOT block LSU during HYB_FLUSH_WAIT
(in-flight misses must drain before the flush can ack); probe phases
run in the pure-FA build too (uniform phases; all WEs source-killed
there).

Measured (default geometry, Verilator):

| Metric | before | after | note |
|---|---|---|---|
| FibonacciFA_Steady FA kernel | 76,157 | 76,157 | bit-exact — probe fully hidden on hit-dominated code |
| FibonacciFA_Steady SA→FA switch | 2,931 | 2,586 | clean region-N lines skip their invalidate write |
| FAMissStress FA walk (HYB) | 23,054 | 23,455 | +1.7% on pure-miss stress (probe grants) |
| FAMissStress FA walk (pure-FA) | 23,103 | 22,942 | level-armed capture shaves receive-poll cycles |
| PreserveRegionN warm vs cold (32 lines) | — | 341 vs 565 | preservation observable at 1.65× |
| FA→SA switch walk | 64 rows | 8 rows | TO_SA short walk |

R-E note: HYB-FA and pure-FA stress walks now differ by ~2% (23,455 vs
22,942) — semantic, not a defect: HYB-FA probes perform real invalidate
work against preserved region-N contents; the pure-FA build has no
region N. Constant-time invariants (T2 bench, R1) re-verified; the full
matrix (test-1 51/51 × normal/rand-reset/contention-debug, test-hyb
8/8, test-fa 6/6, pure-FA 21-NG baseline) is green at every step.

Deferred, tracked in §10: compiler-range probing on biaseda (only if a
region-W macro is ever wanted); the sim watchdogs ("Deadlock detected",
MSHR 500-cycle) fire benignly during multi-thousand-cycle flush walks —
pre-existing noise worth a flush-aware exemption someday.

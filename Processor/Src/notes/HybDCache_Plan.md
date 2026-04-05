# HybDCache Design Plan

## Overview

The HybDCache is a hybrid data cache with two controllers sharing the same SRAM arrays:
- **Set-Associative (SA) controller** — based on DCache
- **Fully-Associative (FA) controller** — based on FaDCache

Only one controller is active at a time. Switching is triggered by the `mcachectl` CSR (address `0x7C0`).

## Architecture (Refined)

```
HybDCache (top module)
|
|-- LoadStoreUnitIF.DCache lsu       ← single interface to pipeline
|-- CacheSystemIF.DCache cacheSystem ← memory bus
|-- RecoveryManagerIF recovery       ← pipeline recovery
|
|-- HybDCacheIF port                 ← internal interface (superset of DCacheIF/FaDCacheIF)
|       |
|       |-- Tag/Data/Stat Arrays (shared, instantiated once)
|       |       DCacheArray or equivalent
|       |
|       |-- SA Arbiter + Multiplexer (from DCache)
|       |       Drives array signals when SA mode active
|       |
|       |-- FA Arbiter + Multiplexer + Search FSM (from FaDCache)
|       |       Drives array signals when FA mode active
|       |
|       |-- Array Signal MUX
|       |       Selects SA or FA arbiter/multiplexer outputs → arrays
|       |
|       |-- SA Miss Handler (DCacheMissHandler)
|       |       Active during SA mode
|       |
|       |-- FA Miss Handler (FaDCacheMissHandler)
|       |       Active during FA mode
|       |
|       |-- Shared Controller (identical for both modes)
|       |       DCacheController — flush FSM
|       |
|       |-- Memory Arbiter + Multiplexer (shared, identical in both)
|               DCacheMemoryReqPortArbiter + Multiplexer
|
|-- Switch Controller (new)
        Manages CSR-triggered mode transitions:
        flush → swap → resume
```

## Design Decisions (Confirmed)

1. **One controller active at a time** — no concurrent operation
2. **Flush before switch** — outgoing controller flushes dirty lines and invalidates all entries before handoff
3. **Shared SRAM arrays** — tag, data, and stat arrays instantiated once, driven by the active controller
4. **Tag width** — sized for FA requirements (wider than SA needs). SA uses a subset of the tag bits. New SRAM macros will be generated as needed.
5. **Valid bit alignment** — both controllers use the same valid bit position in the tag array. Flush clears all valid bits so the incoming controller starts cold.
6. **Single LSU modport** — HybDCache presents one `LoadStoreUnitIF.DCache` interface to the pipeline
7. **CSR switching** — `mcachectl` CSR (`0x7C0`) selects the active controller at runtime
8. **Naming** — `HybDCache.sv`, `HybDCacheIF.sv`, consistent with DCache/FaDCache pattern
9. **SRAM regeneration** — acceptable and expected for different configurations
10. **Isolated controller logic** — HybDCache contains its OWN SA and FA controller logic, derived from but independent of the standalone DCache and FaDCache modules. DCache.sv and FaDCache.sv remain untouched and optimized for standalone use. The HybDCache's FA controller uses `DCACHE_FA_ROW_NUM` for search/addressing, not `DCACHE_INDEX_NUM`. This avoids parameter conflicts when both controllers share arrays with different geometry expectations.
11. **Array dimensions set by SA controller** — SRAM depth and width are determined by the SA parameters (`CONF_DCACHE_INDEX_BIT_WIDTH`, `CONF_DCACHE_WAY_NUM`). The FA controller uses a subset of rows (`CONF_DCACHE_FA_ROW_NUM ≤ DCACHE_INDEX_NUM`). Both parameters are available simultaneously at compile time (no ifdef selection). The FA controller addresses rows 0 through `FA_ROW_NUM - 1` of the full SA-depth arrays.
11. **Fully parameterizable SA:FA ratio** — the SA and FA capacities are independently configurable. The only constraint is `CONF_DCACHE_FA_ROW_NUM ≤ 2^CONF_DCACHE_INDEX_BIT_WIDTH`. Example ratios with 8 ways:

| SA rows | FA rows | SA entries | FA entries | SA:FA ratio |
|---------|---------|------------|-----------|-------------|
| 64 | 8 | 512 | 64 | 8:1 |
| 64 | 16 | 512 | 128 | 4:1 |
| 64 | 64 | 512 | 512 | 1:1 |
| 128 | 8 | 1024 | 64 | 16:1 |

## Open Questions

### Q1: How different are DCacheIF and FaDCacheIF?
What signals would need muxing between the two controllers and the shared arrays?
- **Status**: RESOLVED
- **See**: Investigation 1
- **Answer**: 95% identical. Array, controller, top-level, memory, and miss handler signals are the same. Differences are in arbiter (FA adds search port signals) and multiplexer (FA adds search status + perf counters). The mux only needs to switch arbiter/multiplexer outputs.

### Q2: How different are the flush mechanisms?
Do both controllers clear valid bits the same way? Is the flush output (dirty writeback) compatible?
- **Status**: RESOLVED
- **See**: Investigation 2
- **Answer**: Controllers are identical. Both clear valid bits the same way. Key difference: DCache flush only targets way 0 per set; FaDCache iterates all ways x sets. For HybDCache switching, the full way×set flush (FA-style) must be used to ensure all valid bits are cleared.

### Q3: Can the MSHR (DCacheMissHandler) be shared?
Both DCache and FaDCache may instantiate the same miss handler module. Need to verify.
- **Status**: RESOLVED
- **See**: Investigation 3
- **Answer**: They are separate modules (DCacheMissHandler vs FaDCacheMissHandler) sharing ~85% code but with 7 FA-specific ifdef blocks covering address computation, eviction targets, and flush iteration. Runtime sharing is possible but complex. Recommendation: use two separate instances for initial implementation (MSHR_NUM=2, so duplication is minimal). Can optimize to shared state later.

### Q4: Is the controller switch transparent to the pipeline?
Does the FaDCache present any different signal values to the LSU interface compared to DCache?
- **Status**: RESOLVED
- **See**: Investigation 4
- **Answer**: Fully transparent. Both controllers produce identical `lsu.*` output assignments. The only internal difference is the address splitting functions (ToIndexPartFromFullAddr vs FaToIndexPartFromFullAddr), which are invisible to the pipeline. No pipeline changes needed.

### Q5: What happens to in-flight operations during a switch?
Is the existing dcFlushReq/pipeline stall mechanism sufficient, or is a full pipeline recovery needed?
- **Status**: RESOLVED
- **See**: Investigation 5
- **Answer**: No pipeline squash needed. The existing flush mechanism blocks LSU at the arbiter, waits for MSHRs to idle, and iterates cache entries. Three gaps identified: (1) CacheFlushManager's PHASE_WAITING doesn't exit after CSR-triggered flushes, (2) no explicit controller swap point exists between flush completion and resume, (3) CSR writes don't serialize the pipeline like FENCE.I does. All solvable within existing architecture.

### Q6: Performance counters
Should HybDCache expose both controllers' counters, or only the active one's?
- **Status**: Deferred

## Investigations

### Investigation 1: DCacheIF vs FaDCacheIF Signal Comparison
**Goal**: Map all signals in both interfaces, identify which are shared, which differ, and what the mux requirements are.
**Status**: COMPLETE — see `Investigation1_DCacheIF_vs_FaDCacheIF.md`

### Investigation 2: Flush Mechanism Comparison
**Goal**: Compare how DCache and FaDCache flush dirty lines and invalidate entries. Determine if valid bit handling is compatible.
**Status**: COMPLETE — see `Investigation2_Flush_Mechanisms.md`

### Investigation 3: MSHR Sharing Analysis
**Goal**: Determine if DCacheMissHandler is the same module in both, what inputs differ, and whether sharing is feasible.
**Status**: COMPLETE — see `Investigation3_MSHR_Sharing.md`

### Investigation 4: LSU Interface Compatibility
**Goal**: Compare what DCache and FaDCache present to LoadStoreUnitIF. Identify any signals where the FA controller behaves differently.
**Status**: COMPLETE — see `Investigation4_LSU_Interface.md`

### Investigation 5: Switch Sequencing
**Goal**: Determine the exact sequence of events for a CSR-triggered controller switch, and whether in-flight operations need squashing.
**Status**: COMPLETE — see `Investigation5_Switch_Sequencing.md`

## Implementation Steps

Based on investigations 1-6, the implementation is organized into 7 phases. Each phase is independently testable.

### Phase 0: Consolidate FaDCache data arrays (prerequisite)

**Status**: COMPLETE — commit `0dc296e`

Replaced 64 per-byte-lane `BlockTrueDualPortRAM` instances with 8 per-way `BlockTrueDualPortRAM_ByteWE` instances, matching the DCache layout. Test results identical to baseline.

### Phase 1: Create HybDCacheIF interface and type system changes

**Goal**: Define the shared interface and resolve the type system conflicts that arise when both SA and FA parameters coexist.

**Files**: New `Cache/HybDCacheIF.sv`, modify `Cache/CacheSystemTypes.sv`

**CacheSystemTypes.sv changes**:

Currently, `DCACHE_INDEX_NUM` and `DCACHE_TAG_BIT_WIDTH` are selected by `ifdef RSD_USE_FA_DCACHE`:
```
ifdef RSD_USE_FA_DCACHE → INDEX_NUM = FA_ROW_NUM (8), TAG = full (19 bits)
else                    → INDEX_NUM = 2^INDEX_BIT_WIDTH (64), TAG = partial (13 bits)
```

For HybDCache, BOTH must be available simultaneously. Under `ifdef RSD_USE_HYB_DCACHE`:
- `DCACHE_INDEX_NUM = 2^CONF_DCACHE_INDEX_BIT_WIDTH` (SA depth, e.g., 64) — this sizes the physical arrays
- `DCACHE_TAG_BIT_WIDTH = PHY_ADDR_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH` (FA width, e.g., 19) — the tag SRAM must hold the wider FA tag
- New: `DCACHE_FA_ROW_NUM = CONF_DCACHE_FA_ROW_NUM` (FA row subset, e.g., 8)
- New: `DCACHE_SA_TAG_BIT_WIDTH = PHY_ADDR_WIDTH - DCACHE_INDEX_BIT_WIDTH - DCACHE_LINE_BYTE_NUM_BIT_WIDTH` (SA tag width, e.g., 13) — used by SA controller for tag comparison

The SA controller compares only the lower `SA_TAG_BIT_WIDTH` bits of the stored tag. The FA controller compares the full `TAG_BIT_WIDTH` bits. Both store/read through the same `DCacheTagPath` type (sized to FA width).

**HybDCacheIF.sv**:
- Based on FaDCacheIF (the superset)
- All signals use SA-depth arrays (`DCACHE_INDEX_NUM`) and FA-width tags (`DCACHE_TAG_BIT_WIDTH`)
- Add `activeMode` signal (logic, 0=SA, 1=FA)
- Add modports:
  - `HybDCacheArray` — same as `DCacheArray`/`FaDCacheArray` core signals, plus `initMSHR` and `globalLRU_EvictEntry`
  - `HybDCacheSAMux` — SA arbiter + multiplexer modport
  - `HybDCacheFAMux` — FA arbiter + multiplexer + search modport
  - `HybDCacheSwitchController` — mode switching FSM modport
  - Shared modports: `HybDCacheController`, `HybDCacheMemoryReqPortArbiter`, `HybDCacheMemoryReqPortMultiplexer`, `HybDCacheMissHandler` (× 2, SA and FA)

**Static assert**: `CONF_DCACHE_FA_ROW_NUM <= DCACHE_INDEX_NUM` — compile-time check

### Phase 2: Create shared array module

**Status**: COMPLETE — commit `e9a9da8`

**Goal**: Instantiate tag, data, dirty, and LRU arrays, connectable to either controller.

**Files**: `Cache/HybDCache.sv` (HybDCacheArray module)

**Details** (see Investigation 6 for full analysis):

**Data arrays** — shared directly:
- 8 × `BlockTrueDualPortRAM_ByteWE` (DCACHE_INDEX_NUM × 64-bit, per way, byte WE)
- Depth = SA row count (e.g., 64). FA controller uses rows 0 to FA_ROW_NUM-1.
- Uses the DCache consolidated layout (Phase 0 aligned the FaDCache to this).
- No SRAM macro change needed (same 64×64 data SRAM).

**Tag arrays** — shared with wider tag:
- 8 × `BlockTrueDualPortRAM` (DCACHE_INDEX_NUM × 20-bit, per way)
- Depth = SA row count (e.g., 64). FA controller uses rows 0 to FA_ROW_NUM-1.
- Width accommodates FA tag (19 bits) + valid (1 bit). SA uses lower 13 tag bits.
- **New SRAM macro needed**: 64 × 20 (replaces current 64 × 14)

**Dirty bits** — decoupled from LRU, shared:
- Dirty must be separated from the DCache stat array (which consolidates dirty+LRU)
- Use a shared dirty register file: 64 × 8 bits (512 FFs, one dirty bit per way per set)
- Both controllers read/write the same dirty bits

**SA LRU** — SA controller only:
- Per-set tree-LRU: 64 × 7-bit array (flip-flops)
- Only active when SA mode selected. Reset on switch.

**FA LRU** — FA controller only:
- Global tree-LRU: 63-bit register
- tagValidBitmap: 64-bit register
- Only active when FA mode selected. Reset on switch.

**LRU on switch**: Reset the incoming controller's LRU to initial state (all entries equally fresh). Since the cache is flushed, the LRU state is meaningless until new accesses populate it.

**SRAM macros to generate**:
- Tag: 64 × 20 (new, replaces 64 × 14)
- Data: 64 × 64 (unchanged)

### Phase 3: Integrate SA and FA controller logic

**Status**: COMPLETE — combined SA/FA controller modules implemented.

**Implemented approach**: Combined SA/FA modules that branch on `activeFA` at runtime. This avoids multi-driver conflicts (both SA and FA output the same interface signals) and reduces code duplication. Each module contains both SA and FA logic paths, selected by the `activeFA` signal from the switch FSM.

**Goal**: Create self-contained SA and FA controller logic within HybDCache.sv, sharing the HybDCacheArray.

**Files**: `Cache/HybDCache.sv`, `Cache/HybDCacheIF.sv`

**Combined controller modules** (defined within `HybDCache.sv`):

Three combined modules replace the originally planned separate SA/FA controllers:

- `HybDCacheArbiter` — Combined SA+FA arbiter. FA-specific: blocks store port during `pendingSearchActive` or when MSHR needs a port; skips ports locked by `searchPortBusy`. Connected via `HybDCacheIF.HybDCacheArbiter` modport.

- `HybDCacheMux` — Combined SA+FA multiplexer with FA search FSM. FA-specific: sequential search controller iterating `DCACHE_FA_ROW_NUM` rows, multi-row data/LRU/WE overrides, perf counters. MSHR conflict/tag comparison uses `HybSA_*` or `HybFA_*` address functions based on `activeFA`. Connected via `HybDCacheIF.HybDCacheMux` modport.

- `HybDCacheMissHandler` — Combined SA+FA miss handler. FA-specific: pre-computes evictWay/evictRow from `globalLRU_EvictEntry` at MSHR allocation, iterates all ways×rows during flush, uses `HybFA_BuildFullAddr` for victim addresses. Connected via `HybDCacheIF.HybDCacheMissHandler` modport.

Top-level LSU wiring in HybDCache uses `activeFA` branches for address functions (`HybSA_*` vs `HybFA_*`).

**Why combined modules**: Both SA and FA controllers output the same signal set (lsuCacheGrt, tagArrayWE, mshrCacheReq, etc.) through the shared HybDCacheIF. Separate modules would create multi-driver conflicts. Combined modules avoid this by having only one driver per signal, with internal branching on `activeFA`. Since `activeFA` only changes during the SWAP phase (after full cache flush with no active operations), the runtime branch has no metastability or mid-transaction concerns.

**Why not reuse standalone modules**: The standalone DCache and FaDCache have `DCACHE_INDEX_NUM` hardcoded throughout as "my row count". In HYB mode, `DCACHE_INDEX_NUM = SA depth = 64`, which is correct for SA but wrong for FA (which needs `DCACHE_FA_ROW_NUM = 8`). Modifying the standalone modules to accept a parameterized row count would pollute their code with HYB-specific ifdefs. Isolated copies avoid this.

**Code derivation strategy**: Copy the relevant logic from DCache.sv and FaDCache.sv into the new modules, replacing:
- `DCacheIF port` → `HybDCacheIF port`
- In FA controller: `DCACHE_INDEX_NUM` → `DCACHE_FA_ROW_NUM` for search/flush/addressing
- Address functions: SA uses `ToIndexPartFromFullAddr`/`ToTagPartFromFullAddr` (with SA tag width); FA uses `FaToIndexPartFromFullAddr`/`FaToTagPartFromFullAddr`

**Shared components** (single instances, identical for both modes):
- `HybDCacheArray` — shared arrays (Phase 2, already done)
- Cache controller (flush FSM) — identical logic, single instance
- Memory arbiter + multiplexer — identical logic, single instance

**Top-level mux**:
```
HybDCache top module
├── HybDCacheArray (shared, Phase 2)
├── HybDCacheSAController (SA path, connected to HybDCacheIF)
├── HybDCacheFAController (FA path, connected to HybDCacheIF)
├── Cache controller (shared, flush FSM)
├── Memory arbiter + mux (shared)
├── Switch FSM (Phase 4)
└── always_comb: mux SA/FA signals → arrays, LSU, memory
```

### Phase 4: Implement switch controller

**Goal**: Handle the CSR-triggered mode transition: flush → swap → resume.

**Files**: New module `HybDCacheSwitchController` in `HybDCache.sv`, modify `Cache/CacheFlushManager.sv`

**Switch FSM**:
```
NORMAL → FLUSH_WAIT → FLUSH_ACTIVE → SWAP → NORMAL
```

1. **NORMAL**: `activeMode` register selects SA or FA. Normal cache operation. Monitor `dcacheFA_ModeChanged` pulse from CSR unit.

2. **FLUSH_WAIT**: `dcacheFA_ModeChanged` detected.
   - Assert a signal to block new LSU requests at the cache level (hold `lsuCacheReq = FALSE` for both controllers)
   - Wait for the outgoing controller's MSHRs to drain (`mshrPhase == MSHR_PHASE_INVALID` for all entries) and no in-flight loads/stores (`!lsuCacheGrtReg`)
   - Once idle, signal `dcFlushReq` to the CacheFlushManager

3. **FLUSH_ACTIVE**: The FA miss handler performs a full way×set flush, regardless of which mode was active. Wait for `dcFlushComplete`.
   - During this phase, temporarily activate the FA miss handler's flush path even if SA was the outgoing mode. This ensures all ways × all sets are iterated.
   - The arbiter is in `dcFlushing` mode — only MSHRs can access arrays.

4. **SWAP**: Flush complete, all valid bits cleared.
   - Toggle `activeMode` register (SA ↔ FA)
   - Reset the incoming controller's LRU:
     - SA→FA switch: reset `globalLRU_State` to phantom clamp mask, clear `tagValidBitmap`
     - FA→SA switch: reset per-set tree-LRU to all zeros
   - Reset the FA search FSM to `SEARCH_IDLE` (if switching to FA)
   - Transition to NORMAL

**CacheFlushManager fix** (Investigation 5, Issue 1):

The current `CacheFlushManager` enters `PHASE_WAITING` after flush completes and only exits when `port.cacheFlushReq` is TRUE (from FENCE.I). For CSR-triggered flushes, it stays stuck.

Fix: Add an alternative exit from `PHASE_WAITING`:
```systemverilog
PHASE_WAITING: begin
    cacheFlushComplete = TRUE;
    if (port.cacheFlushReq) begin
        // FENCE.I path: return to FREE
        nextPhase = PHASE_FREE;
    end
    else if (!port.cacheFlushReq && !cacheSystem.dcacheFA_ModeChanged) begin
        // CSR-triggered flush: no FENCE.I waiting, return to FREE
        nextPhase = PHASE_FREE;
    end
end
```

Alternatively, simplify: always return to `PHASE_FREE` from `PHASE_WAITING` after one cycle. The `cacheFlushComplete` pulse is what matters, not staying in `PHASE_WAITING`.

**Full flush guarantee** (Investigation 2):

The SA miss handler's flush only clears way 0 per set. For controller switching, ALL ways × ALL sets must be cleared. Two approaches:

1. **Always use FA miss handler for switch flushes** — activate the FA miss handler for the flush phase, regardless of outgoing mode. It iterates `flushWay` through all ways.

2. **Add full-flush capability to the switch controller itself** — bypass the miss handler and directly iterate tagArrayWE=TRUE, tagValidIn=FALSE for all ways × all rows. Simpler, no miss handler dependency, but requires direct array access from the switch controller.

**Recommendation**: Approach 2 — the switch controller directly drives the tag array to clear all valid bits. This is simpler than temporarily swapping miss handlers and avoids the complexity of the miss handler's dirty-writeback path (we need dirty writeback too, but the outgoing controller's miss handler already handles that in FLUSH_ACTIVE before the valid bits are cleared).

Actually, the flush DOES need dirty writeback — we can't just clear valid bits without writing back dirty data. So the miss handler IS needed for flush. Approach 1 (always use FA miss handler) is correct.

**Revised approach**: During FLUSH_ACTIVE, the HybDCache temporarily connects the FA miss handler to the shared arrays (even if SA was the outgoing mode). The FA miss handler's flush iterates all ways × all sets, writes back dirty lines, and clears valid bits. After `dcFlushComplete`, the switch controller proceeds to SWAP.

### Phase 5: Wire up to Core.sv

**Goal**: Add HybDCache as a third compile-time option alongside DCache and FaDCache.

**Files**: Modify `Core.sv`, `Makefiles/CoreSources.inc.mk`

**Details**:
- Currently `Core.sv` instantiates either `DCache` or `FaDCache` based on `RSD_USE_FA_DCACHE`
- Add a new define `RSD_USE_HYB_DCACHE` that selects HybDCache
- All three options coexist:
  - No define → `DCache` (original SA, default)
  - `RSD_USE_FA_DCACHE` → `FaDCache` (FA only)
  - `RSD_USE_HYB_DCACHE` → `HybDCache` (SA+FA, runtime switchable via CSR)
- Add `HybDCache.sv` and `HybDCacheIF.sv` to `CoreSources.inc.mk`
- Add `+define+RSD_USE_HYB_DCACHE` option to `RSD_SRC_CFG` (commented out by default)
- `CacheSystemTypes.sv` will need an `ifdef RSD_USE_HYB_DCACHE` path for the wider FA tag width (same as `RSD_USE_FA_DCACHE` path)

### Phase 6: Testing and validation

**Goal**: Verify correctness in both modes and during switching.

**Tests**:
1. **SA mode only**: PASS — all 51 test-1 tests pass, including CacheFlush (which the all-ways flush iteration fixes vs baseline DCache).
2. **FA mode within-mode**: PASS — FA mode writes and reads work correctly within FA mode. Verified via HybDCacheTest P4/P5 and HybFAStressTest P2-P5, P7.
3. **Mode switch + cross-mode data persistence**: PASS — HybDCacheTest P1-P8 all pass. Dirty data correctly written back to memory during flush, re-fetched by incoming controller. Both SA→FA and FA→SA directions verified.
4. **FA capacity overflow + LRU eviction**: PASS — HybFAStressTest P2-P5, P7 pass. 192-line sequential scan (3× capacity) with correct eviction and dirty writeback.
5. **FA store-after-eviction**: 1 ERROR — HybFAStressTest P6 has 1 eviction target collision (line 118 gets line 22's data). This is a pre-existing FA-mode bug confirmed in standalone FaDCache (same test pattern produces similar collision). Caused by `globalLRU_EvictEntry` not updating fast enough between consecutive MSHR allocations.
6. **FA→SA mode switch**: PASS — HybFAStressTest P8 correctly flushes FA dirty data and SA mode reads it back.

**Known Issues (resolved)**:
- Makefile `#` comment with `\` continuation swallowed `+define+RSD_USE_HYB_DCACHE` — fixed by restructuring define lines.
- `initial assert` not supported by Verilator — removed from CacheSystemTypes.sv.
- Inline `logic` declarations in `always_comb` not supported by Verilator — moved to module scope.

**Known Issues (remaining)**:
- FA eviction target collision: pre-existing bug in FA mode where `globalLRU_EvictEntry` + `tagValidBitmap` NBA timing allows consecutive MSHR allocations to target the same cache entry. Affects both standalone FaDCache and HybDCache FA path. Rare (1 collision per 128+ evictions in stress test).

## Remaining Open Questions

### Tag width unification
How to handle the tag width difference at the type system level.
- **Decision**: Use FA width for `DCacheTagPath` under `RSD_USE_HYB_DCACHE`. SA stores its 13-bit tag in the lower bits. Add `DCACHE_SA_TAG_BIT_WIDTH` for SA-specific comparisons.
- **Status**: Resolved in Phase 1 design.

### Flush controller selection during switch
Which miss handler performs the flush?
- **Decision**: Always use FA miss handler (iterates all ways × all sets). The switch controller temporarily connects the FA miss handler to the shared arrays during FLUSH_ACTIVE, regardless of outgoing mode.
- **Status**: Resolved in Phase 4 design.

### Interface architecture (Phase 3)
Should both controllers connect to separate `HybDCacheIF` instances or share one?
- Separate instances: cleaner, no signal contention, more wiring
- Single interface with mux: more compact, needs careful structuring
- **Status**: Needs decision during implementation.

### Performance counters (Q6)
- Deferred. Both controllers maintain their own counters. The HybDCache can expose whichever set is active, or both.

## Configuration Space (Future Work)

Both controllers are fully parameterizable. The SA controller sets the physical array dimensions; the FA controller uses a configurable subset of rows. Key parameters in `MicroArchConf.sv`:

- `CONF_DCACHE_WAY_NUM` — ways (shared, e.g., 8)
- `CONF_DCACHE_INDEX_BIT_WIDTH` — SA row count as log2 (e.g., 6 → 64 rows)
- `CONF_DCACHE_FA_ROW_NUM` — FA row count (must be ≤ SA row count)
- `CONF_DCACHE_LINE_BYTE_NUM` — line size (shared, e.g., 8 bytes)

Example configurations (8 ways, 8-byte lines):

| SA rows | FA rows | SA capacity | FA capacity | SA:FA ratio | FA search cycles |
|---------|---------|-------------|-------------|-------------|-----------------|
| 64 | 1 | 4KB | 64B | 64:1 | 1 |
| 64 | 8 | 4KB | 512B | 8:1 | 8 |
| 64 | 16 | 4KB | 1KB | 4:1 | 16 |
| 64 | 64 | 4KB | 4KB | 1:1 | 64 |
| 128 | 8 | 8KB | 512B | 16:1 | 8 |

SRAM macros are determined by SA dimensions (the larger):
- Data: SA_rows × 64-bit per way (e.g., 64×64)
- Tag: SA_rows × (FA_tag_width + 1) per way (e.g., 64×20)

Different configurations require regenerating SRAM macros via the TSMC compiler on biaseda. The tag SRAM width depends on the FA tag width, which varies with `CONF_DCACHE_INDEX_BIT_WIDTH` (fewer SA index bits → wider FA tag).

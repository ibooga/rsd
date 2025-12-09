# FaDCache (Fully Associative Data Cache) Design Notes

## Overview

This is a classic write-back, write-allocate cache design, which is more efficient for memory
bandwidth than write-through since multiple writes to the same line only result in one memory write
when the line is evicted.

## Architecture

FaDCache implements a fully associative cache with:
- **Sequential row search**: Rows are searched one at a time (variable latency)
- **Parallel way search**: All ways within a row are compared in parallel
- **Single MSHR**: Only one outstanding miss can be handled at a time
- **Round-robin replacement**: Global victim selection across all cache lines

## Key Design Decisions

### 1. dcReadBusy Blocking Strategy

**Problem**: Unlike DCache (set-associative) which can provide single-cycle cache hits via
`dcReadHit`, FaDCache uses sequential search and cannot determine hit/miss in one cycle.
All loads must go through the MSHR path, receiving data via `mshrReadHit`.

**Issue Discovered**: If we only block loads to *different* addresses when MSHR is busy,
same-address loads would pass through with:
- `dcReadBusy = FALSE` (not blocked)
- `dcReadHit = FALSE` (no single-cycle hit possible)
- `mshrReadHit = FALSE` (if MSHR phase < MISS_WRITE_CACHE_REQUEST)

This leaves the load with no way to get data, causing incorrect behavior or deadlock.

**Solution**: Block same-address loads UNTIL data is ready in MSHR:
```systemverilog
mshrSameAddrButNotReady = mshr.valid && lsu.dcReadReq[0] &&
    (ToLinePartFromFullAddr(lsu.dcReadAddr[0]) == ToLinePartFromFullAddr(mshr.addr)) &&
    (mshr.phase < MSHR_PHASE_MISS_WRITE_CACHE_REQUEST);

lsu.dcReadBusy[0] = mshrConflictLoad || mshrSameAddrButNotReady;
```

Once `mshr.phase >= MISS_WRITE_CACHE_REQUEST`, `mshrReadHit` will be TRUE and the load
can successfully get data via the MSHR bypass path.

### 2. MSHR Flush Handling

**Problem**: If a load allocates the MSHR and is subsequently flushed (e.g., due to branch
misprediction), the MSHR would wait forever for `makeMSHRCanBeInvalidDirect` which never comes.

**Solution**: Use `SelectiveFlushDetector` to detect when the allocating load is flushed,
and mark `isAllocatorLoadFlushed = TRUE`. This allows the MSHR to skip to completion phase
and be cleared without waiting for the flushed load.

### 3. loadHasAllocatedMSHR Identification

**Problem**: `loadHasAllocatedMSHR` must correctly identify which load allocated the MSHR,
even when multiple loads to the same address exist in the pipeline.

**Solution**: Compare `activeListPtr` to uniquely identify the allocating load:
```systemverilog
lsu.loadHasAllocatedMSHR[i] =
    (mshr.valid && !mshr.isStore && (i == 0) &&
     (mshr.activeListPtr == lsu.dcReadActiveListPtr[i])) ||
    (state == ST_IDLE && !mshr.valid && lsu.dcReadReq[0] && (i == 0));
```

### 4. Registered MSHR Hit Signals

**Problem**: `dcReadAddr` is sent by MemoryExecutionStage in cycle N, but `mshrReadHit`
is read by MemoryTagAccessStage in cycle N+1. If we compute `mshrReadHit` combinationally
from `dcReadAddr`, the address will have changed by the time TagAccessStage reads it.

**Solution**: Register the MSHR hit signals (`regMshrReadHit`, `regMshrAddrHit`) so that
TagAccessStage reads the correct values computed from the previous cycle's address.

### 5. Registered loadHasAllocatedMSHR Signal

**Problem**: Similar to MSHR hit signals, `loadHasAllocatedMSHR` compares `mshr.activeListPtr`
with `lsu.dcReadActiveListPtr`. But `dcReadActiveListPtr` is only valid during the cycle
when `dcReadReq` is asserted (from MemoryExecutionStage). By the time MemoryTagAccessStage
reads `loadHasAllocatedMSHR` (one cycle later), `dcReadActiveListPtr` has changed to a
different load's value.

**Solution**: Register `loadHasAllocatedMSHR` like the other MSHR signals:
```systemverilog
regLoadHasAllocatedMSHR[i] <=
    (effectiveMshrValid && !mshr.isStore && (i == 0) &&
     (mshr.activeListPtr == lsu.dcReadActiveListPtr[i])) ||
    (state == ST_IDLE && !mshr.valid && lsu.dcReadReq[0] && (i == 0));

lsu.loadHasAllocatedMSHR[i] = regLoadHasAllocatedMSHR[i];
```

This ensures TagAccessStage sees the correct allocation status for the load that sent
dcReadReq in the previous cycle.

### 6. MSHR Being Invalidated Handling

**Problem**: When the MSHR is in "being invalidated" state (`valid=TRUE`, `canBeInvalid=TRUE`,
`phase=MSHR_PHASE_MISS_HANDLING_COMPLETE`), it will be cleared on the next clock edge. However,
if a new load arrives during this cycle:

1. **Combinational block** sees `mshr.valid=TRUE` → blocks the load via `mshrConflictLoad`
2. **Sequential block** (with `mshrBeingInvalidated` check) → sets `regLoadHasAllocatedMSHR=TRUE`

This creates an inconsistency: the load is blocked but thinks it has allocated the MSHR.

**Solution**: Add `mshrBeingInvalidated_comb` and `mshrEffectiveValid` to the combinational block:

```systemverilog
// Detect MSHR being invalidated state
mshrBeingInvalidated_comb = mshr.valid && mshr.canBeInvalid &&
    (mshr.phase == MSHR_PHASE_MISS_HANDLING_COMPLETE);

// For conflict detection, treat as not valid when being invalidated
mshrEffectiveValid = mshr.valid && !mshrBeingInvalidated_comb;

// Use mshrEffectiveValid instead of mshr.valid for conflict detection
mshrConflictLoad = mshrEffectiveValid && lsu.dcReadReq[0] && (different_address);
mshrSameAddrButNotReady = mshrEffectiveValid && lsu.dcReadReq[0] && (same_address && phase_early);
mshrConflictWrite = mshrEffectiveValid && lsu.dcWriteReq;
```

Note: `mshrAlreadyAllocatedForThisLoad` still uses `mshr.valid` (not `mshrEffectiveValid`)
because we want to prevent replaying loads from starting a new search when the MSHR still
has their data available via `mshrReadHit`.

## Comparison with DCache

| Aspect | DCache | FaDCache |
|--------|--------|----------|
| Hit detection | Single-cycle (parallel tag compare) | Multi-cycle (sequential search) |
| dcReadHit | Set TRUE on cache hit | Always FALSE |
| Conflict detection | INDEX-based | Full ADDRESS-based |
| MSHR count | Multiple (MSHR_NUM) | Single |
| Load data path | Cache hit OR MSHR bypass | MSHR bypass only |

### 7. Store Hit MSHR Phase

**Problem**: For store hits in FaDCache, we were setting `nextMSHR.phase = MSHR_PHASE_INVALID`
when clearing the MSHR. But the StoreCommitter uses the MSHR path and waits for
`mshrPhase > MSHR_PHASE_MISS_WRITE_CACHE_REQUEST` (i.e., phase == MISS_HANDLING_COMPLETE).
Since INVALID = 0 is NOT > 8, the StoreCommitter would stall forever.

**Solution**: Set phase to MISS_HANDLING_COMPLETE before clearing the MSHR:
```systemverilog
// In ST_HIT_PROCESSING for stores:
nextMSHR.phase = MSHR_PHASE_MISS_HANDLING_COMPLETE;
nextMSHR.valid = FALSE;
```

### 8. storeHasAllocatedMSHR Timing

**Problem**: `storeHasAllocatedMSHR` was computed from `mshr.valid && mshr.isStore`, but when
`dcWriteReqAck` is TRUE (store accepted), the MSHR hasn't been registered yet. This caused
the StoreCommitter to see `storeHasAllocatedMSHR = FALSE` and use the `dcWriteHit` path
instead of the MSHR path. Since FaDCache cannot determine hit/miss in a single cycle,
`dcWriteHit = FALSE` and the store would stall forever.

**Solution**: Include stores being allocated in the current cycle:
```systemverilog
logic storeAllocatingThisCycle;
storeAllocatingThisCycle = (state == ST_IDLE) && lsu.dcWriteReq && !mshrConflictWrite;
lsu.storeHasAllocatedMSHR[i] = (mshr.valid && mshr.isStore) || storeAllocatingThisCycle;
```

This ensures the StoreCommitter uses the MSHR path (waiting for `mshrPhase > MISS_WRITE_CACHE_REQUEST`)
for ALL stores, since FaDCache cannot provide single-cycle hits.

### 9. loadHasAllocatedMSHR for Flushed and Re-issued Loads

**Problem**: When a load allocates the MSHR, gets flushed (branch misprediction), and is re-issued,
the new load has a DIFFERENT `activeListPtr`. The original `loadHasAllocatedMSHR` check requires
`mshr.activeListPtr == lsu.dcReadActiveListPtr[i]`, which fails for re-issued loads.

Without `hasAllocatedMSHR=TRUE`, the load cannot signal `makeMSHRCanBeInvalidDirect`, leaving
the MSHR stuck forever even when data is ready.

**Solution**: Add a condition that allows ANY load to the same address (when MSHR data is ready)
to have `loadHasAllocatedMSHR=TRUE`:
```systemverilog
regLoadHasAllocatedMSHR[i] <=
    // FIX: MSHR has data ready for THIS load's address (handles flushed & re-issued loads)
    (effectiveMshrValid && !mshr.isStore && (i == 0) &&
     (effectiveMshrPhase == MSHR_PHASE_MISS_WRITE_CACHE_REQUEST ||
      effectiveMshrPhase == MSHR_PHASE_MISS_HANDLING_COMPLETE) &&
     lsu.dcReadReq[i] &&
     (ToLinePartFromFullAddr(lsu.dcReadAddr[i]) == ToLinePartFromFullAddr(effectiveMshrAddr))) ||
    // MSHR is allocated for THIS specific load (compare activeListPtr)
    (effectiveMshrValid && !mshr.isStore && (i == 0) &&
     (mshr.activeListPtr == lsu.dcReadActiveListPtr[i])) ||
    // OR we're allocating MSHR right now for a new load miss
    (state == ST_IDLE && (!mshr.valid || mshrBeingInvalidated) &&
     lsu.dcReadReq[0] && !mshrAlreadyAllocForLoad_seq && (i == 0));
```

### 10. Flush Detection at MSHR Allocation Time

**Problem**: If a load is flushed in the SAME cycle as MSHR allocation, the flush detection
at lines 352-359 (using `SelectiveFlushDetector`) won't fire because `mshr.valid` is still
FALSE (the old value). By the time `mshr.valid` becomes TRUE (next cycle), the recovery
phase has ended and `toRecoveryPhase` is FALSE.

**Solution**: Check for flush during allocation using the allocating load's `activeListPtr`:
```systemverilog
// During MSHR allocation in ST_IDLE:
nextMSHR.isAllocatorLoadFlushed = SelectiveFlushDetector(
    recovery.toRecoveryPhase,
    recovery.flushRangeHeadPtr,
    recovery.flushRangeTailPtr,
    recovery.flushAllInsns,
    lsu.dcReadActiveListPtr[0]
);
nextMSHR.canBeInvalid = nextMSHR.isAllocatorLoadFlushed;
```

### 11. Sequential Block Overwriting Flush Handling

**Problem**: The original flush handling code in the sequential block:
```systemverilog
if (flushMSHR_Entry && mshr.valid && !mshr.isStore) begin
    mshr.isAllocatorLoadFlushed <= TRUE;
    mshr.canBeInvalid <= TRUE;
end
```

This was being OVERWRITTEN by `mshr <= nextMSHR;` later in the same block. In SystemVerilog,
when you have multiple non-blocking assignments to the same variable in an always_ff block,
the LAST assignment wins. Since `mshr <= nextMSHR` came after the individual field assignments,
those field assignments had no effect.

**Solution**: Move the flush handling to the combinational block to modify `nextMSHR`:
```systemverilog
// In combinational block:
if (flushMSHR_Entry && mshr.valid && !mshr.isStore) begin
    nextMSHR.isAllocatorLoadFlushed = TRUE;
    nextMSHR.canBeInvalid = TRUE;
end
```

This ensures the flush flag is properly propagated through `nextMSHR` to `mshr`.

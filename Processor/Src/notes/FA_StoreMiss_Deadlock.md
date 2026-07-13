# FA store-miss pipeline deadlock — found by ModeSwitchFuzz (2026-07-12)

Status: OPEN. Found by validation-3 (the mode-switch fuzzer). Real,
previously-unknown bug; NOT introduced by recent work (reproduces with
the store-vs-fill victim lock disabled, and in the pure-FA build).
Fixing it is delicate (the ReplayQueue / store-commit / MSHR-wakeup
interaction — the area the FA design iterated on repeatedly).

## Symptom

Under sustained FA-mode store + miss pressure, the cache and pipeline
FREEZE completely (a deadlock, not a livelock — nothing spins). The
last cache event is a STORE that misses and allocates an MSHR; after
that there is zero cache activity (no mshrCacheReq, no memory request,
no re-issue) for the rest of the run. The TestMain pipeline watchdog
prints "Deadlock detected" continuously to the cycle cap.

Trace tail (pure-FA, ModeSwitchFuzz OPS=2000 HOTN=72):
```
[DC-REQ 215753] STORE addr=00010730 FA MISS->MSHR
[DC-REQ 215754] STORE addr=00010730 FA     REPLAY
   ... no cache activity for the remaining ~2.78M cycles ...
```

## What is confirmed

- It is a PIPELINE/replay freeze upstream of the cache, NOT cache store
  arbitration: the cache goes idle (no requests), so the store's MSHR
  is not spinning — the store is simply never re-issued after its miss.
- Trigger is FA-mode store MISSES under pressure, independent of:
  - the store-vs-fill victim lock (reproduces with it disabled);
  - mode switching (reproduces in the pure-FA build, no switches);
  - FA capacity overflow (reproduces with a hot set of 56 < 64 entries).
- Timing-narrow: whether it fires depends on exact instruction timing.
  `OPS` is a compile-time constant, so different values reschedule the
  fuzzer loop and move the trigger — OPS=2000 hangs, OPS=2500 completes,
  OPS=3000 hangs (pure-FA, HOTN=72). This is why it evaded the earlier
  directed tests, whose store/miss timing never hit the window.

## Reproduction

`Verification/TestCode/C/ModeSwitchFuzz` at OPS=3000, HOTN=72 hangs on
the default HYB build; OPS=2000, HOTN=72 hangs on the pure-FA build.
The hot window (72 lines, just over FA capacity) + ~44% store rate is
what sustains the store-miss pressure. A smaller store rate or a
working set with fewer store misses reduces (but given timing-narrowness
does not provably eliminate) the trigger.

## Why it is not yet fixed

The FA store-miss path threads StoreCommitter -> StoreQueue -> MSHR
allocation -> ReplayQueue hold -> MSHR-phase wakeup -> re-issue. A
freeze here means one of those hand-offs has a missing wakeup or a
resource cycle under a specific timing. The FaSearchTable design doc
§4 (deferred B4: ReplayQueue searchID wakeup) is adjacent territory.
This needs a dedicated, careful investigation with the value trace +
pipeline (Kanata) log, not an end-of-session patch — the area has a
history of fix attempts that broke other tests.

## Next steps (proposed)

1. Capture a Kanata pipeline log at the freeze to see which instruction
   is stuck at which stage and what it waits on.
2. Instrument the ReplayQueue / StoreCommitter / MSHR wakeup for the
   final store's lifecycle (allocated MSHR id, its phase progression,
   the replay-queue wakeup condition).
3. Determine whether the MSHR completed (and the wakeup was missed) or
   never issued its memory request (allocation resource cycle).
4. Fix; then wire ModeSwitchFuzz into HYB_TESTS/FA_TESTS as a gating
   regression (it is deliberately NOT wired in yet — it would hang the
   suite).

## Deepened diagnosis (2026-07-12, after a fix attempt)

The deadlock was root-caused precisely, and a natural fix was attempted
and REJECTED because it corrupts data — the bug is more entangled than
a simple completion-edge miss. Findings, as the starting point for a
dedicated effort:

### Exact mechanism
The head store, once it allocates an MSHR, stalls in StoreCommitter
(tag stage) until `portMSHRPhase[storeMSHRID] > MISS_WRITE_CACHE_REQUEST`
— i.e., the single MISS_HANDLING_COMPLETE cycle, because a
store-allocated MSHR self-frees immediately (`isAllocatedByStore ->
INVALID`). Freeze-state dump at the hang:
```
[FREEZE-SC] tagStageValid=1 condEn=1 hasMSHR=1 mshrID=0 mshrPhase=0 stall=1
[FREEZE]    mshr0 valid=0 phase=0 ...   mshr1 valid=0 phase=0 ...
```
The store believes it holds MSHR 0 and waits for phase>22, but MSHR 0
is INVALID (0). It missed the completion.

### Why a completion-edge fix is not enough
Two candidate fixes, each fails a different way — which is the tell
that the real bug is in the store's MSHR-id TRACKING, not the edge:

1. Release also on `phase == INVALID` (after allocated): removes the
   hang, but INTRODUCES DATA CORRUPTION (ModeSwitchFuzz OPS=1500 went
   0 fails -> 6 fails). Notably, several released-on-INVALID stores DID
   write their data (DC-FILLDATA present), so the corruption is a
   TIMING SIDE EFFECT of releasing stores earlier (the pipeline then
   proceeds into a different, still-broken interleaving) rather than a
   simple lost store — i.e., removing the hang unmasks a second issue.

2. Pin the MSHR in MISS_HANDLING_COMPLETE until the store acks (make
   the completion a stable level): would re-DEADLOCK on the case where
   the store's tracking points at an MSHR that never reaches COMPLETE
   (a stale/mis-latched storeMSHRID).

### Suspected root cause
`storeMSHRID` and `headStoreHasAllocatedMSHRPipeReg` (StoreCommitter.sv
~112-124) update on separate conditions: `storeMSHRID <=
portStoreMSHRID` fires unconditionally whenever `portStoreHasAllocatedMSHR`,
while the flag has a `!stallStoreTagStage`-clear / `!flag`-set guard.
Across the release-clear vs new-allocation-latch boundary these can
desync, so the store can end up watching an MSHR that is not the one
handling its write. Fixing this needs the two to be latched ATOMICALLY
(only the current head store's FIRST allocation) and cleared together,
AND then a level-based completion — but the OPS=1500 6-fail side effect
above means even that must be validated against the fuzzer at several
OPS values, the full suite, and the config matrix before trusting it.

### Recommended approach for the fix
1. Get a Kanata log at the freeze to confirm the stuck instruction is
   the head store and identify the exact desync cycle.
2. Rework the StoreCommitter MSHR tracking to latch storeMSHRID +
   headStoreHasAllocatedMSHRPipeReg atomically on the head store's
   first allocation only.
3. Make completion level-based on that (correctly-tracked) MSHR.
4. Validate: ModeSwitchFuzz at OPS in {1500,2000,2500,3000} on HYB +
   pure-FA (0 fails, no hang), full test-1/test-hyb, and test-matrix.
5. Only then wire ModeSwitchFuzz into the suite as a gating regression.

The StoreCommitter is SHARED with the plain DCache; whether the plain
SA build also hangs under this fuzzer was not tested and should be
checked (it determines whether the fix is FA-specific or a shared,
pre-existing RSD bug).

## Refined diagnosis (2026-07-12, second fix attempt)

Two more candidate fixes were built and measured, isolating the cause:

| Change | OPS=1500 | OPS=3000 | suite |
|---|---|---|---|
| (baseline, committed) | 0 fails, completes | HANG | green |
| atomic MSHR-id latch only | 0 fails, completes | HANG | green |
| atomic latch + release-on-INVALID | 6 fails | 8 fails | green |

Conclusions:
- **Release-on-INVALID corrupts and must NOT be used.** Isolating it
  (atomic-latch-only is clean; adding the INVALID release is what turns
  0 fails into 6) shows the store is watching the WRONG (idle) MSHR:
  releasing on that MSHR's INVALID skips the store's real writeback.
  This also explains the earlier "released stores DID write" trace —
  those were the correctly-tracked ones; the corrupting releases are the
  mis-tracked ones.
- **The atomic MSHR-id latch (storeMSHRID + flag set together only on
  the head store's first allocation) is a genuine improvement** (removes
  a real desync, keeps the suite green and parity bit-exact) but is
  INSUFFICIENT: OPS=3000 still hangs, so a residual tracking desync (or
  the completion edge) survives under higher store pressure.

### Real fix required
Make `storeMSHRID` robustly and ALWAYS identify the head store's
in-flight MSHR, then a level-based completion on THAT id. The atomic
latch is a start; the residual OPS=3000 hang means there is a further
path where the store's tracked id and its actual MSHR diverge — likely
needs the store to re-confirm its MSHR id against the live
`storeHasAllocatedMSHR`/`storeMSHRID` from the cache each cycle rather
than a one-shot latch, or the MSHR-pin (store-ack) approach so the id
never has to be re-derived. Do NOT paper over a mis-tracked id with an
INVALID-based release — it silently drops the store.

### Not committed
No RTL change was committed: the atomic-latch-only fix does not resolve
the hang, and every fix that removes the hang so far corrupts data.
Turning a detectable hang into silent data corruption would be a
regression, so the baseline (deadlock present, suite green, fuzzer
un-gated) is preserved pending the proper tracking rework.

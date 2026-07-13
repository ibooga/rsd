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

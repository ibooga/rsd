#!/bin/bash
# Configuration-matrix gate for the HybDCache (validation for the
# dimension-study campaign): builds and tests the cache at multiple
# geometries WITHOUT editing any source file, via RSD_CACHE_MODE_DEFINE
# and RSD_EXTRA_CFG (see Makefiles/CoreSources.inc.mk).
#
# Usage (from Processor/Src):
#   Scripts/run_test_matrix.sh                 # full matrix
#   Scripts/run_test_matrix.sh hyb-fa16 fa-8   # selected configs only
#
# Test tiers:
#   full     = test-1 + test-hyb (only valid at the default geometry:
#              PreserveRegionN/RegionRoundTrip assume FA=8, INDEX=6)
#   portable = test-1 + geometry-independent hybrid tests
#   fa       = test-fa (pure-FA build; test-1 has a known cycle-cap
#              NG baseline there, recorded but not gating)
#   sa       = test-1 only (plain DCache baseline)
set -u
cd "$(dirname "$0")/.."

MAKE="make -f Makefile.verilator.mk"
PORTABLE_TESTS="test-CacheModeToggle test-FibonacciFA test-FibonacciFA_Steady test-FAMissStress test-RegionBoundary test-FenceInFA"
OUT="matrix_results"
mkdir -p "$OUT"
SUMMARY="$OUT/summary.txt"
: > "$SUMMARY"

# name | mode-define | extra defines | tier
CONFIGS=(
  "hyb-default|+define+RSD_USE_HYB_DCACHE||full"
  "hyb-exact56|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_NARROW_TAG_DEPTH=56|full"
  "hyb-mshr4|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_MSHR_NUM=4|full"
  "hyb-random|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_FA_POLICY_RANDOM=1|full"
  "hyb-fa4|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_FA_ROW_NUM=4|portable"
  "hyb-fa16|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_FA_ROW_NUM=16|portable"
  "hyb-fa6|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_FA_ROW_NUM=6|portable"
  "hyb-idx5|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_INDEX_BIT_WIDTH=5|portable"
  "hyb-idx7|+define+RSD_USE_HYB_DCACHE|+define+RSD_CONF_DCACHE_INDEX_BIT_WIDTH=7|portable"
  "fa-8|+define+RSD_USE_FA_DCACHE||fa"
  "fa-16|+define+RSD_USE_FA_DCACHE|+define+RSD_CONF_DCACHE_FA_ROW_NUM=16|fa"
  "sa-plain|||sa"
)

FAILED=0
for spec in "${CONFIGS[@]}"; do
  IFS='|' read -r name mode extra tier <<< "$spec"
  # Config selection by argument
  if [ $# -gt 0 ]; then
    match=0
    for want in "$@"; do [ "$want" = "$name" ] && match=1; done
    [ $match -eq 0 ] && continue
  fi
  echo "==== [$name] mode='$mode' extra='$extra' tier=$tier ===="
  log="$OUT/$name"
  export RSD_CACHE_MODE_DEFINE="$mode"
  export RSD_EXTRA_CFG="$extra"

  $MAKE clean > /dev/null 2>&1
  if ! $MAKE -j12 > "$log.build.log" 2>&1; then
    echo "$name BUILD-FAIL" | tee -a "$SUMMARY"; FAILED=1; continue
  fi

  result="OK"
  case "$tier" in
  full)
    $MAKE test-1 -k > "$log.t1.log" 2>&1 || result="t1-FAIL"
    ng=$(grep -c '^NG' "$log.t1.log")
    [ "$ng" != "0" ] && result="t1-NG=$ng"
    $MAKE test-hyb > "$log.thyb.log" 2>&1 || result="$result thyb-FAIL"
    ;;
  portable)
    $MAKE test-1 -k > "$log.t1.log" 2>&1 || result="t1-FAIL"
    ng=$(grep -c '^NG' "$log.t1.log")
    [ "$ng" != "0" ] && result="t1-NG=$ng"
    $MAKE $PORTABLE_TESTS > "$log.thyb.log" 2>&1 || result="$result hybP-FAIL"
    ;;
  fa)
    $MAKE test-fa > "$log.tfa.log" 2>&1 || result="tfa-FAIL"
    $MAKE test-1 -k > "$log.t1.log" 2>&1
    ng=$(grep -c '^NG' "$log.t1.log")
    result="$result (t1 NG=$ng, cycle-cap baseline expected)"
    ;;
  sa)
    $MAKE test-1 -k > "$log.t1.log" 2>&1 || result="t1-FAIL"
    ng=$(grep -c '^NG' "$log.t1.log")
    [ "$ng" != "0" ] && result="t1-NG=$ng"
    ;;
  esac
  case "$result" in OK*) : ;; *) FAILED=1 ;; esac
  echo "$name $result" | tee -a "$SUMMARY"
done

echo; echo "==== MATRIX SUMMARY ===="; cat "$SUMMARY"
exit $FAILED

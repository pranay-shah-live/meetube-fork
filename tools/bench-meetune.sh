#!/bin/bash
# Repeatable MeeTune performance benchmark. Run once with the old build, once with the new.
# Usage: bash tools/bench-meetune.sh <label>   e.g. bash tools/bench-meetune.sh before
# All samples go to bench-<label>/ in this directory. Run through `rish` (Shizuku) where possible.

set -u
LABEL="${1:-run}"
OUT="$(cd "$(dirname "$0")/.." && pwd)/bench-$LABEL"
mkdir -p "$OUT"
PKG=io.yash.meetube

echo "=== MeeTune benchmark [$LABEL] ==="
echo "Output: $OUT"
echo

echo "--- version ---"
dumpsys package "$PKG" | grep -E 'versionName|versionCode' | tee "$OUT/version.txt"

PID=$(pidof "$PKG" || true)
echo "pid=$PID" | tee "$OUT/pid.txt"
if [ -z "$PID" ]; then
  echo "App not running. Open MeeTune and start a song, then re-run."
  exit 1
fi

echo
echo "--- baseline memory (immediately after starting a song) ---"
dumpsys meminfo "$PKG" | grep -E 'TOTAL|VIEW|Bitmap|Native Heap|Dalvik Heap' | tee "$OUT/mem-baseline.txt"

echo
echo "--- baseline codecs (cover visible) ---"
dumpsys media.codec 2>/dev/null | grep -iE 'codec|instance|ExoPlayer|OMX' | head -20 | tee "$OUT/codec-visible.txt"

echo
echo "--- baseline CPU sample (5s, cover visible) ---"
top -p "$PID" -n 1 -b 2>/dev/null | tail -2 | tee "$OUT/cpu-visible.txt"

echo
echo ">>> NOW: open the lyrics page (tap the lyrics button), keep the song playing. <<<"
echo "Waiting 60 seconds while you leave the lyrics page open..."
echo "After 60s I will sample memory, codecs and CPU again."
sleep 60

echo
echo "--- memory after 60s with lyrics page open ---"
dumpsys meminfo "$PKG" | grep -E 'TOTAL|VIEW|Bitmap|Native Heap|Dalvik Heap' | tee "$OUT/mem-lyrics-60s.txt"

echo
echo "--- codecs with lyrics page open (expect zero MeeTune canvas decoders on new build) ---"
dumpsys media.codec 2>/dev/null | grep -iE 'codec|instance|ExoPlayer|OMX' | head -20 | tee "$OUT/codec-lyrics.txt"

echo
echo "--- CPU sample with lyrics page open ---"
top -p "$PID" -n 1 -b 2>/dev/null | tail -2 | tee "$OUT/cpu-lyrics.txt"

echo
echo "--- gfxinfo framestats (jank proxy) ---"
dumpsys gfxinfo "$PKG" framestats 2>/dev/null | tail -40 | tee "$OUT/gfxinfo.txt"
dumpsys gfxinfo "$PKG" 2>/dev/null | grep -E 'Janky frames|50th percentile|95th percentile' | tee "$OUT/gfxinfo-summary.txt"

echo
echo "Done. Compare bench-before/ and bench-after/ side by side."

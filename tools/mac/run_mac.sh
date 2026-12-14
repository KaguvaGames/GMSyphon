#!/bin/bash
# Builds the GMSyphon demo for macOS with Igor (VM) and runs its autotest in the logged-in desktop session.
#     bash tools/mac/run_mac.sh [-ref] [work folder]
# Builds libGMSyphon.dylib first (CMake preset macos-release; cmake/ninja on PATH or in ~/tools/bin).
# Igor then makes and signs the .app, which fails over SSH (the keychain is locked), but the game data
# (assets/game.ios + the extension and included files) is done by then and the runner only needs that.
# -ref: runs tools/ref/out/SyphonRef.app beside the game (build it with tools/mac/ref_build.sh)
set -u
REF=""; if [ "${1:-}" = "-ref" ]; then REF="-ref"; shift; fi
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmx_gmsyphon}"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
YYP="$ROOT/source/GMSyphon_gml/GMSyphon.yyp"
EXT="$ROOT/source/GMSyphon_gml/extensions/GMSyphon/source"
BIN="$WORK/bin"; OUT="$WORK/out"
mkdir -p "$WORK" "$OUT"; rm -rf "$BIN" "$WORK/cache" "$WORK/temp"; rm -f "$OUT"/*; mkdir -p "$BIN"

echo "== dylib"
(cd "$EXT" && cmake --preset macos-release > "$OUT/cmake.log" 2>&1 && cmake --build --preset macos-release >> "$OUT/cmake.log" 2>&1) \
    || { echo "DYLIB BUILD FAILED"; tail -30 "$OUT/cmake.log"; exit 1; }
grep -E "warning|error" "$OUT/cmake.log" | head -20
lipo -info "$EXT/../libGMSyphon.dylib"

echo "== igor ($(basename "$RT"))"
(cd "$WORK" && "$IGOR" -j=8 "--project=$YYP" --config=Default "--rp=$RT" "--uf=$UF" "--cache=$WORK/cache" "--temp=$WORK/temp" \
    "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$OUT/igor.log" 2>&1)
DATA="$BIN/assets/game.ios"
if grep -q "^Error : " "$OUT/igor.log"; then echo "COMPILE FAILED"; grep "^Error : " "$OUT/igor.log" | head -20; exit 1; fi
if [ ! -f "$DATA" ]; then echo "COMPILE FAILED"; grep -E "Error|error" "$OUT/igor.log" | head -20; tail -15 "$OUT/igor.log"; exit 1; fi
echo "build ok"
# the runner looks for the extension and the included files beside its data file (Igor puts them in bin/, lower-case)
cp "$BIN/assets/game.ios" "$BIN/game.ios"; DATA="$BIN/game.ios"
ls "$BIN" | grep -E "dylib|js" | tr '\n' ' '; echo

echo "== run"
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/gmsyphon_autotest_*
if [ -n "$REF" ]; then
    R="$ROOT/tools/ref/out/SyphonRef.app"
    open -n -a "$R" --stdout "$OUT/ref_send.txt" --args send "VS Ref Sender" 320 180 100
    open -n -a "$R" --stdout "$OUT/ref_recv.txt" --args recv "VS Ref Target" 100
fi
open -n -a "$RT/mac/YoYo Runner.app" --stdout "$OUT/runner.log" --stderr "$OUT/runner.log" --args -game "$DATA" -autotest $REF
sleep 3
SECS=0
while pgrep -f "game $DATA" > /dev/null && [ $SECS -lt 240 ]; do sleep 1; SECS=$((SECS + 1)); done
if pgrep -f "game $DATA" > /dev/null; then pkill -f "game $DATA"; echo "TIMED OUT"; fi
cp "$SAVE"/gmsyphon_autotest_* "$OUT"/ 2>/dev/null
if [ -f "$OUT/gmsyphon_autotest_log.txt" ]; then cat "$OUT/gmsyphon_autotest_log.txt"; else echo "NO gmsyphon_autotest_log.txt (is someone logged in at the Mac?)"; fi
if [ -n "$REF" ]; then
    sleep 2; pkill -f "SyphonRef.app/Contents/MacOS/SyphonRef send"; pkill -f "SyphonRef.app/Contents/MacOS/SyphonRef recv"
    echo "reference sender:"; cat "$OUT/ref_send.txt"; echo "reference receiver:"; cat "$OUT/ref_recv.txt"
fi
echo "output: $OUT"

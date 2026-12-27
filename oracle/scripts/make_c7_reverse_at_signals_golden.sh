#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_reverse_at_signals.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
set-pf-settings 1 2 2 30 20
dump-command-state $GOLD/c7_reverse_at_signals_before.cmdstate
dump-c4-settings $GOLD/c7_reverse_at_signals_before.c4settings
dump-map-checksum $GOLD/c7_reverse_at_signals_before.mapchecksum
dump-vehicle-detail $GOLD/c7_reverse_at_signals_before.vehicles
dump-train-motion $GOLD/c7_reverse_at_signals_before.motion
record $GOLD/c7_reverse_at_signals.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-signal 1490 0 0 0 0 0 0 0 0 0 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
vehicle-ticks 100
cmd start-stop-vehicle-post 5 1
EOF2
for t in 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600 620 640 660 680 700; do
    prev=$((t-20))
    cat >> "$SCRIPT" <<EOF2
vehicle-ticks 20
dump-command-state $GOLD/c7_reverse_at_signals_${t}.cmdstate
dump-c4-settings $GOLD/c7_reverse_at_signals_${t}.c4settings
dump-map-checksum $GOLD/c7_reverse_at_signals_${t}.mapchecksum
dump-vehicle-detail $GOLD/c7_reverse_at_signals_${t}.vehicles
dump-train-motion $GOLD/c7_reverse_at_signals_${t}.motion
EOF2
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_reverse_at_signals.log" 2>&1
echo "generated C7 reverse_at_signals goldens in $GOLD"

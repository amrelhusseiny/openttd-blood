#!/bin/sh
# Generate C8 straight road vehicle depot-exit movement golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_curve.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_curve_before.cmdstate
dump-c4-settings $GOLD/c8_rv_curve_before.c4settings
dump-map-checksum $GOLD/c8_rv_curve_before.mapchecksum
record $GOLD/c8_rv_curve.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-road 1491 10 0 0 65535
cmd build-road 1490 6 0 0 65535
cmd build-road 1618 5 0 0 65535
cmd build-road 1746 5 0 0 65535
cmd build-vehicle-post 1492 116 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c8_rv_curve_0.cmdstate
dump-c4-settings $GOLD/c8_rv_curve_0.c4settings
dump-map-checksum $GOLD/c8_rv_curve_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_curve_0.vehicles
dump-train-motion $GOLD/c8_rv_curve_0.motion
dump-map $GOLD/c8_rv_curve_0.map
dump-vehicle-cache $GOLD/c8_rv_curve_0.cache
EOF3
for t in 10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 220 230 240; do
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_curve_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_curve_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_curve_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_curve_${t}.vehicles
dump-train-motion $GOLD/c8_rv_curve_${t}.motion
dump-map $GOLD/c8_rv_curve_${t}.map
EOF3
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_curve.log" 2>&1
echo "generated C8 road movement goldens in $GOLD"

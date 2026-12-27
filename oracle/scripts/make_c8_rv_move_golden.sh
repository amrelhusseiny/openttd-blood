#!/bin/sh
# Generate C8 straight road vehicle depot-exit movement golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_move.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_move_before.cmdstate
dump-c4-settings $GOLD/c8_rv_move_before.c4settings
dump-map-checksum $GOLD/c8_rv_move_before.mapchecksum
record $GOLD/c8_rv_move.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-road 1491 10 0 0 65535
cmd build-road 1490 10 0 0 65535
cmd build-road 1489 10 0 0 65535
cmd build-road 1488 10 0 0 65535
cmd build-vehicle-post 1492 116 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c8_rv_move_0.cmdstate
dump-c4-settings $GOLD/c8_rv_move_0.c4settings
dump-map-checksum $GOLD/c8_rv_move_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_move_0.vehicles
dump-train-motion $GOLD/c8_rv_move_0.motion
dump-map $GOLD/c8_rv_move_0.map
dump-vehicle-cache $GOLD/c8_rv_move_0.cache
EOF3
for t in 10 20 30 40 50 60; do
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_move_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_move_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_move_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_move_${t}.vehicles
dump-train-motion $GOLD/c8_rv_move_${t}.motion
dump-map $GOLD/c8_rv_move_${t}.map
EOF3
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_move.log" 2>&1
echo "generated C8 road movement goldens in $GOLD"

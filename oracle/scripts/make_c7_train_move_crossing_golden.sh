#!/bin/sh
# Generate C7 level-crossing train movement and barrier-state golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_crossing.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_crossing_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_crossing_before.c4settings
dump-map-checksum $GOLD/c7_train_move_crossing_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_crossing_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_crossing_before.cache
dump-train-motion $GOLD/c7_train_move_crossing_before.motion
record $GOLD/c7_train_move_crossing.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-road 1488 5 0 0 65535
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
EOF3
for t in $(seq 0 10 1000); do
    if [ "$t" != 0 ]; then
        echo "vehicle-ticks 10" >> "$SCRIPT"
    fi
    cat >> "$SCRIPT" <<EOF3
dump-command-state $GOLD/c7_train_move_crossing_${t}.cmdstate
dump-c4-settings $GOLD/c7_train_move_crossing_${t}.c4settings
dump-map-checksum $GOLD/c7_train_move_crossing_${t}.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_crossing_${t}.vehicles
dump-train-motion $GOLD/c7_train_move_crossing_${t}.motion
EOF3
    if [ "$t" = 0 ] || [ "$t" = 200 ] || [ "$t" = 600 ] || [ "$t" = 1000 ]; then
        echo "dump-vehicle-cache $GOLD/c7_train_move_crossing_${t}.cache" >> "$SCRIPT"
    fi
done
cat >> "$SCRIPT" <<'EOF3'
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_crossing.log" 2>&1
echo "generated C7 train move crossing goldens in $GOLD"

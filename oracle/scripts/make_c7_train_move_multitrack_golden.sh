#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_multitrack.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_multitrack_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_multitrack_before.c4settings
dump-map-checksum $GOLD/c7_train_move_multitrack_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_multitrack_before.vehicles
dump-train-motion $GOLD/c7_train_move_multitrack_before.motion
record $GOLD/c7_train_move_multitrack.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail-depot 1620 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-rail-long 1600 1619 0 0 0 0
cmd build-signal 1490 0 0 0 0 0 0 0 0 0 0 0
cmd build-signal 1618 0 0 0 0 0 0 0 0 0 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1620 0 0 255
cmd start-stop-vehicle-post 4 1
cmd start-stop-vehicle-post 5 1
EOF2
for t in $(seq 0 20 400); do
    if [ "$t" != 0 ]; then echo "vehicle-ticks 20" >> "$SCRIPT"; fi
    cat >> "$SCRIPT" <<EOF2
dump-command-state $GOLD/c7_train_move_multitrack_${t}.cmdstate
dump-c4-settings $GOLD/c7_train_move_multitrack_${t}.c4settings
dump-map-checksum $GOLD/c7_train_move_multitrack_${t}.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_multitrack_${t}.vehicles
dump-train-motion $GOLD/c7_train_move_multitrack_${t}.motion
EOF2
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_multitrack.log" 2>&1
echo "generated C7 multi-track signal goldens in $GOLD"

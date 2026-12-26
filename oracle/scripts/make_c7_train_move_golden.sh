#!/bin/sh
# Generate C7 train movement/tick golden on flat.sav (depot exit, acceleration, rail traversal).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_before.c4settings
dump-map-checksum $GOLD/c7_train_move_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_before.cache
dump-train-motion $GOLD/c7_train_move_before.motion
record $GOLD/c7_train_move.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c7_train_move_0.cmdstate
dump-c4-settings $GOLD/c7_train_move_0.c4settings
dump-map-checksum $GOLD/c7_train_move_0.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_0.vehicles
dump-vehicle-cache $GOLD/c7_train_move_0.cache
dump-train-motion $GOLD/c7_train_move_0.motion
vehicle-ticks 20
dump-command-state $GOLD/c7_train_move_20.cmdstate
dump-c4-settings $GOLD/c7_train_move_20.c4settings
dump-map-checksum $GOLD/c7_train_move_20.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_20.vehicles
dump-train-motion $GOLD/c7_train_move_20.motion
vehicle-ticks 20
dump-command-state $GOLD/c7_train_move_40.cmdstate
dump-c4-settings $GOLD/c7_train_move_40.c4settings
dump-map-checksum $GOLD/c7_train_move_40.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_40.vehicles
dump-train-motion $GOLD/c7_train_move_40.motion
vehicle-ticks 60
dump-command-state $GOLD/c7_train_move_100.cmdstate
dump-c4-settings $GOLD/c7_train_move_100.c4settings
dump-map-checksum $GOLD/c7_train_move_100.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_100.vehicles
dump-train-motion $GOLD/c7_train_move_100.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_200.cmdstate
dump-c4-settings $GOLD/c7_train_move_200.c4settings
dump-map-checksum $GOLD/c7_train_move_200.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_200.vehicles
dump-vehicle-cache $GOLD/c7_train_move_200.cache
dump-train-motion $GOLD/c7_train_move_200.motion
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move.log" 2>&1
echo "generated C7 train move goldens in $GOLD"

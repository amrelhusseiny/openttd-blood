#!/bin/sh
# Generate C7 train red-signal stopping golden (timed second train start at frame 101).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_signal_red.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_signal_red_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_red_before.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_red_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_red_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_signal_red_before.cache
dump-train-motion $GOLD/c7_train_move_signal_red_before.motion
record $GOLD/c7_train_move_signal_red.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-signal 1490 0 0 0 0 0 0 0 0 0 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
vehicle-ticks 100
cmd start-stop-vehicle-post 5 1
vehicle-ticks 200
dump-command-state $GOLD/c7_train_move_signal_red_300.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_red_300.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_red_300.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_red_300.vehicles
dump-train-motion $GOLD/c7_train_move_signal_red_300.motion
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_signal_red.log" 2>&1
echo "generated C7 train move signal red goldens in $GOLD"

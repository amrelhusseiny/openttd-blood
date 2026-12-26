#!/bin/sh
# Generate C7 train passing a block signal golden (signal segment state updates).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_signal.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_signal_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_before.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_signal_before.cache
dump-train-motion $GOLD/c7_train_move_signal_before.motion
record $GOLD/c7_train_move_signal.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-signal 1490 0 0 0 0 0 0 0 0 0 0 0
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c7_train_move_signal_0.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_0.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_0.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_0.vehicles
dump-vehicle-cache $GOLD/c7_train_move_signal_0.cache
dump-train-motion $GOLD/c7_train_move_signal_0.motion
vehicle-ticks 40
dump-command-state $GOLD/c7_train_move_signal_40.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_40.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_40.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_40.vehicles
dump-train-motion $GOLD/c7_train_move_signal_40.motion
vehicle-ticks 40
dump-command-state $GOLD/c7_train_move_signal_80.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_80.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_80.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_80.vehicles
dump-train-motion $GOLD/c7_train_move_signal_80.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_signal_90.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_90.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_90.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_90.vehicles
dump-train-motion $GOLD/c7_train_move_signal_90.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_signal_100.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_100.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_100.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_100.vehicles
dump-train-motion $GOLD/c7_train_move_signal_100.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_signal_110.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_110.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_110.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_110.vehicles
dump-train-motion $GOLD/c7_train_move_signal_110.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_signal_120.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_120.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_120.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_120.vehicles
dump-train-motion $GOLD/c7_train_move_signal_120.motion
vehicle-ticks 30
dump-command-state $GOLD/c7_train_move_signal_150.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_150.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_150.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_150.vehicles
dump-train-motion $GOLD/c7_train_move_signal_150.motion
vehicle-ticks 50
dump-command-state $GOLD/c7_train_move_signal_200.cmdstate
dump-c4-settings $GOLD/c7_train_move_signal_200.c4settings
dump-map-checksum $GOLD/c7_train_move_signal_200.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_signal_200.vehicles
dump-vehicle-cache $GOLD/c7_train_move_signal_200.cache
dump-train-motion $GOLD/c7_train_move_signal_200.motion
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_signal.log" 2>&1
echo "generated C7 train move signal goldens in $GOLD"

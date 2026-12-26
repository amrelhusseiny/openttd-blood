#!/bin/sh
# Generate C7 train line-end slowdown/reversal (backing up) golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_reverse.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_reverse_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_before.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_reverse_before.cache
dump-train-motion $GOLD/c7_train_move_reverse_before.motion
record $GOLD/c7_train_move_reverse.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail 1491 0 0 0
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c7_train_move_reverse_0.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_0.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_0.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_0.vehicles
dump-vehicle-cache $GOLD/c7_train_move_reverse_0.cache
dump-train-motion $GOLD/c7_train_move_reverse_0.motion
vehicle-ticks 40
dump-command-state $GOLD/c7_train_move_reverse_40.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_40.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_40.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_40.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_40.motion
vehicle-ticks 20
dump-command-state $GOLD/c7_train_move_reverse_60.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_60.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_60.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_60.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_60.motion
vehicle-ticks 20
dump-command-state $GOLD/c7_train_move_reverse_80.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_80.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_80.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_80.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_80.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_reverse_90.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_90.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_90.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_90.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_90.motion
vehicle-ticks 30
dump-command-state $GOLD/c7_train_move_reverse_120.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_120.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_120.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_120.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_120.motion
vehicle-ticks 30
dump-command-state $GOLD/c7_train_move_reverse_150.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_150.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_150.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_150.vehicles
dump-vehicle-cache $GOLD/c7_train_move_reverse_150.cache
dump-train-motion $GOLD/c7_train_move_reverse_150.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_reverse_160.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_160.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_160.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_160.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_160.motion
vehicle-ticks 20
dump-command-state $GOLD/c7_train_move_reverse_180.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_180.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_180.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_180.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_180.motion
vehicle-ticks 20
dump-command-state $GOLD/c7_train_move_reverse_200.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_200.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_200.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_200.vehicles
dump-vehicle-cache $GOLD/c7_train_move_reverse_200.cache
dump-train-motion $GOLD/c7_train_move_reverse_200.motion
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_reverse.log" 2>&1
echo "generated C7 train move reverse goldens in $GOLD"

#!/bin/sh
# Generate C7 wagon-consist line-end flip reversal golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_reverse_wagon.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_reverse_wagon_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_wagon_before.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_wagon_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_wagon_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_reverse_wagon_before.cache
dump-train-motion $GOLD/c7_train_move_reverse_wagon_before.motion
record $GOLD/c7_train_move_reverse_wagon.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1489 1491 0 0 0 0
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 0 1 255
cmd start-stop-vehicle-post 6 1
dump-command-state $GOLD/c7_train_move_reverse_wagon_0.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_wagon_0.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_wagon_0.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_wagon_0.vehicles
dump-vehicle-cache $GOLD/c7_train_move_reverse_wagon_0.cache
dump-train-motion $GOLD/c7_train_move_reverse_wagon_0.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_reverse_wagon_100.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_wagon_100.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_wagon_100.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_wagon_100.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_wagon_100.motion
vehicle-ticks 60
dump-command-state $GOLD/c7_train_move_reverse_wagon_160.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_wagon_160.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_wagon_160.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_wagon_160.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_wagon_160.motion
vehicle-ticks 20
dump-command-state $GOLD/c7_train_move_reverse_wagon_180.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_wagon_180.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_wagon_180.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_wagon_180.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_wagon_180.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_reverse_wagon_190.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_wagon_190.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_wagon_190.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_wagon_190.vehicles
dump-train-motion $GOLD/c7_train_move_reverse_wagon_190.motion
vehicle-ticks 10
dump-command-state $GOLD/c7_train_move_reverse_wagon_200.cmdstate
dump-c4-settings $GOLD/c7_train_move_reverse_wagon_200.c4settings
dump-map-checksum $GOLD/c7_train_move_reverse_wagon_200.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_reverse_wagon_200.vehicles
dump-vehicle-cache $GOLD/c7_train_move_reverse_wagon_200.cache
dump-train-motion $GOLD/c7_train_move_reverse_wagon_200.motion
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_reverse_wagon.log" 2>&1
echo "generated C7 train move reverse wagon goldens in $GOLD"

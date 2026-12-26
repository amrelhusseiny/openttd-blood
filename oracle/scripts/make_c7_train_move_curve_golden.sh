#!/bin/sh
# Generate C7 curved-rail train movement, line-end reversal and depot return golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_curve.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_curve_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_before.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_curve_before.cache
dump-train-motion $GOLD/c7_train_move_curve_before.motion
record $GOLD/c7_train_move_curve.record oracle/saves/flat.sav
cmd build-rail-depot 2644 0 0
cmd build-rail 2643 0 0 0
cmd build-rail 2642 0 0 0
cmd build-rail 2641 0 3 0
cmd build-rail 2769 0 1 0
cmd build-rail 2897 0 2 0
cmd build-rail 2896 0 0 0
cmd build-rail 2895 0 0 0
cmd build-rail 2894 0 0 0
cmd build-rail 2893 0 0 0
cmd build-rail 2892 0 0 0
cmd build-rail 2891 0 0 0
cmd build-rail 2890 0 0 0
cmd build-vehicle-post 2644 0 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c7_train_move_curve_0.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_0.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_0.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_0.vehicles
dump-vehicle-cache $GOLD/c7_train_move_curve_0.cache
dump-train-motion $GOLD/c7_train_move_curve_0.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_curve_100.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_100.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_100.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_100.vehicles
dump-train-motion $GOLD/c7_train_move_curve_100.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_curve_200.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_200.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_200.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_200.vehicles
dump-vehicle-cache $GOLD/c7_train_move_curve_200.cache
dump-train-motion $GOLD/c7_train_move_curve_200.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_curve_300.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_300.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_300.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_300.vehicles
dump-train-motion $GOLD/c7_train_move_curve_300.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_curve_400.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_400.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_400.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_400.vehicles
dump-train-motion $GOLD/c7_train_move_curve_400.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_curve_500.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_500.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_500.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_500.vehicles
dump-train-motion $GOLD/c7_train_move_curve_500.motion
vehicle-ticks 100
dump-command-state $GOLD/c7_train_move_curve_600.cmdstate
dump-c4-settings $GOLD/c7_train_move_curve_600.c4settings
dump-map-checksum $GOLD/c7_train_move_curve_600.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_curve_600.vehicles
dump-vehicle-cache $GOLD/c7_train_move_curve_600.cache
dump-train-motion $GOLD/c7_train_move_curve_600.motion
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_curve.log" 2>&1
echo "generated C7 train move curve goldens in $GOLD"

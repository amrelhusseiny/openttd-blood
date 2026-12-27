#!/bin/sh
# Generate C7 straight-line PBS train movement golden with entry/exit signals.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_pbs.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_pbs_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_pbs_before.c4settings
dump-map-checksum $GOLD/c7_train_move_pbs_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_pbs_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_pbs_before.cache
dump-train-motion $GOLD/c7_train_move_pbs_before.motion
record $GOLD/c7_train_move_pbs.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-signal 1490 0 4 0 0 0 0 0 0 0 0 0
cmd build-signal 1488 0 4 1 0 0 0 0 0 0 0 0
dump-map $GOLD/c7_train_move_pbs_build.map
dump-command-state $GOLD/c7_train_move_pbs_build.cmdstate
dump-c4-settings $GOLD/c7_train_move_pbs_build.c4settings
dump-map-checksum $GOLD/c7_train_move_pbs_build.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_pbs_build.vehicles
dump-vehicle-cache $GOLD/c7_train_move_pbs_build.cache
dump-train-motion $GOLD/c7_train_move_pbs_build.motion
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
EOF3
for t in $(seq 0 50 300); do
    if [ "$t" != 0 ]; then
        echo "vehicle-ticks 50" >> "$SCRIPT"
    fi
    cat >> "$SCRIPT" <<EOF3
dump-command-state $GOLD/c7_train_move_pbs_${t}.cmdstate
dump-c4-settings $GOLD/c7_train_move_pbs_${t}.c4settings
dump-map-checksum $GOLD/c7_train_move_pbs_${t}.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_pbs_${t}.vehicles
dump-train-motion $GOLD/c7_train_move_pbs_${t}.motion
dump-map $GOLD/c7_train_move_pbs_${t}.map
EOF3
    if [ "$t" = 0 ] || [ "$t" = 100 ] || [ "$t" = 200 ] || [ "$t" = 300 ]; then
        echo "dump-vehicle-cache $GOLD/c7_train_move_pbs_${t}.cache" >> "$SCRIPT"
    fi
done
cat >> "$SCRIPT" <<'EOF3'
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_pbs.log" 2>&1
echo "generated C7 train move PBS goldens in $GOLD"

#!/bin/sh
# Generate C7 rail-bridge train movement, line-end reversal and depot return golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_move_bridge.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_move_bridge_before.cmdstate
dump-c4-settings $GOLD/c7_train_move_bridge_before.c4settings
dump-map-checksum $GOLD/c7_train_move_bridge_before.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_bridge_before.vehicles
dump-vehicle-cache $GOLD/c7_train_move_bridge_before.cache
dump-train-motion $GOLD/c7_train_move_bridge_before.motion
record $GOLD/c7_train_move_bridge.record oracle/saves/flat.sav
cmd build-bridge 2612 2616 0 0 0 63
cmd build-rail-depot 2620 0 0
cmd build-rail 2619 0 0 0
cmd build-rail 2618 0 0 0
cmd build-rail 2617 0 0 0
cmd build-rail 2611 0 0 0
cmd build-rail 2610 0 0 0
cmd build-rail 2609 0 0 0
cmd build-rail 2608 0 0 0
cmd build-vehicle-post 2620 0 0 255
cmd start-stop-vehicle-post 4 1
EOF3
for t in 0 100 200 300 400 500 600 700 800 900 1000 1100 1200; do
    if [ "$t" != 0 ]; then
        echo "vehicle-ticks 100" >> "$SCRIPT"
    fi
    cat >> "$SCRIPT" <<EOF3
dump-command-state $GOLD/c7_train_move_bridge_${t}.cmdstate
dump-c4-settings $GOLD/c7_train_move_bridge_${t}.c4settings
dump-map-checksum $GOLD/c7_train_move_bridge_${t}.mapchecksum
dump-vehicle-detail $GOLD/c7_train_move_bridge_${t}.vehicles
dump-train-motion $GOLD/c7_train_move_bridge_${t}.motion
EOF3
    if [ "$t" = 0 ] || [ "$t" = 200 ] || [ "$t" = 600 ] || [ "$t" = 1200 ]; then
        echo "dump-vehicle-cache $GOLD/c7_train_move_bridge_${t}.cache" >> "$SCRIPT"
    fi
done
cat >> "$SCRIPT" <<'EOF3'
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_move_bridge.log" 2>&1
echo "generated C7 train move bridge goldens in $GOLD"

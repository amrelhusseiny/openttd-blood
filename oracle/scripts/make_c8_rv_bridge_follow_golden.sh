#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_bridge_follow.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_bridge_follow_before.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_follow_before.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_follow_before.mapchecksum
record $GOLD/c8_rv_bridge_follow.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-bridge 2612 2616 1 0 0 0
cmd build-road-depot 2620 0 0
cmd build-road 2619 10 0 0 65535
cmd build-road 2618 10 0 0 65535
cmd build-road 2617 10 0 0 65535
cmd build-road 2611 10 0 0 65535
cmd build-road 2610 10 0 0 65535
cmd build-road 2609 10 0 0 65535
cmd build-road 2608 10 0 0 65535
cmd build-vehicle-post 2620 116 0 255
cmd build-vehicle-post 2620 116 0 255
cmd start-stop-vehicle-post 4 1
cmd start-stop-vehicle-post 5 1
dump-command-state $GOLD/c8_rv_bridge_follow_0.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_follow_0.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_follow_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_follow_0.vehicles
dump-train-motion $GOLD/c8_rv_bridge_follow_0.motion
dump-map $GOLD/c8_rv_bridge_follow_0.map
dump-vehicle-cache $GOLD/c8_rv_bridge_follow_0.cache
EOF3
for t in 100 200 300 400 500 600 700 800; do
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_follow_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_follow_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_follow_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_follow_${t}.vehicles
dump-train-motion $GOLD/c8_rv_bridge_follow_${t}.motion
EOF3
    if [ "$t" = "300" ] || [ "$t" = "600" ] || [ "$t" = "800" ]; then
        echo "dump-map $GOLD/c8_rv_bridge_follow_${t}.map" >> "$SCRIPT"
    fi
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_bridge_follow.log" 2>&1
echo "generated C8 road bridge following goldens in $GOLD"

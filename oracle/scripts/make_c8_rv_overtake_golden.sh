#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_overtake.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_overtake_before.cmdstate
dump-c4-settings $GOLD/c8_rv_overtake_before.c4settings
dump-map-checksum $GOLD/c8_rv_overtake_before.mapchecksum
record $GOLD/c8_rv_overtake.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-road 1491 10 0 0 65535
cmd build-road 1490 10 0 0 65535
cmd build-road 1489 10 0 0 65535
cmd build-road 1488 10 0 0 65535
cmd build-vehicle-post 1492 116 0 255
cmd build-vehicle-post 1492 116 0 255
cmd start-stop-vehicle-post 4 1
cmd start-stop-vehicle-post 5 1
dump-command-state $GOLD/c8_rv_overtake_0.cmdstate
dump-c4-settings $GOLD/c8_rv_overtake_0.c4settings
dump-map-checksum $GOLD/c8_rv_overtake_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_overtake_0.vehicles
dump-train-motion $GOLD/c8_rv_overtake_0.motion
dump-map $GOLD/c8_rv_overtake_0.map
dump-vehicle-cache $GOLD/c8_rv_overtake_0.cache
EOF3
prev=0
for t in 50 100 110 120 130 140 150 160 170 180 200 260 300 400; do
    delta=$((t - prev))
    prev=$t
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks $delta
dump-command-state $GOLD/c8_rv_overtake_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_overtake_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_overtake_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_overtake_${t}.vehicles
dump-train-motion $GOLD/c8_rv_overtake_${t}.motion
EOF3
    if [ "$t" = "160" ] || [ "$t" = "400" ]; then
        echo "dump-map $GOLD/c8_rv_overtake_${t}.map" >> "$SCRIPT"
    fi
    if [ "$t" = "100" ]; then
        echo "cmd start-stop-vehicle-post 4 1" >> "$SCRIPT"
    fi
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_overtake.log" 2>&1
echo "generated C8 road overtaking goldens in $GOLD"

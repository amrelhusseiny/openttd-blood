#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_station_stop2.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_station_stop2_before.cmdstate
dump-c4-settings $GOLD/c8_rv_station_stop2_before.c4settings
dump-map-checksum $GOLD/c8_rv_station_stop2_before.mapchecksum
record $GOLD/c8_rv_station_stop2.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-road 1491 10 0 0 65535
cmd build-road 1490 10 0 0 65535
cmd build-road 1489 10 0 0 65535
cmd build-road 1488 10 0 0 65535
cmd build-road-stop 1490 1 1 0 1 0 0 0 0 65535 0
cmd build-vehicle-post 1492 116 0 255
cmd build-vehicle-post 1492 116 0 255
cmd start-stop-vehicle-post 4 1
cmd start-stop-vehicle-post 5 1
dump-command-state $GOLD/c8_rv_station_stop2_0.cmdstate
dump-c4-settings $GOLD/c8_rv_station_stop2_0.c4settings
dump-map-checksum $GOLD/c8_rv_station_stop2_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_stop2_0.vehicles
dump-train-motion $GOLD/c8_rv_station_stop2_0.motion
dump-map $GOLD/c8_rv_station_stop2_0.map
dump-vehicle-cache $GOLD/c8_rv_station_stop2_0.cache
EOF3
for t in 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400; do
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks 20
dump-command-state $GOLD/c8_rv_station_stop2_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_station_stop2_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_station_stop2_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_stop2_${t}.vehicles
dump-train-motion $GOLD/c8_rv_station_stop2_${t}.motion
EOF3
    if [ "$t" = "200" ] || [ "$t" = "400" ]; then
        echo "dump-map $GOLD/c8_rv_station_stop2_${t}.map" >> "$SCRIPT"
    fi
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_station_stop2.log" 2>&1
echo "generated C8 two-bus road stop goldens in $GOLD"

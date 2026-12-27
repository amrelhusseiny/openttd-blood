#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_station_modify.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_station_modify_before.cmdstate
dump-c4-settings $GOLD/c8_rv_station_modify_before.c4settings
dump-map-checksum $GOLD/c8_rv_station_modify_before.mapchecksum
record $GOLD/c8_rv_station_modify.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1496 0 0
cmd build-road 1495 10 0 0 65535
cmd build-road 1494 10 0 0 65535
cmd build-road 1493 10 0 0 65535
cmd build-road 1492 10 0 0 65535
cmd build-road 1491 10 0 0 65535
cmd build-road-stop 1494 1 1 0 1 0 0 0 0 65535 0
cmd build-road-stop 1492 1 1 0 1 0 0 0 0 65535 0
cmd build-vehicle-post 1496 116 0 255
dump-command-state $GOLD/c8_rv_station_modify_0.cmdstate
dump-c4-settings $GOLD/c8_rv_station_modify_0.c4settings
dump-map-checksum $GOLD/c8_rv_station_modify_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_modify_0.vehicles
dump-train-motion $GOLD/c8_rv_station_modify_0.motion
dump-map $GOLD/c8_rv_station_modify_0.map
dump-vehicle-cache $GOLD/c8_rv_station_modify_0.cache
dump-roadstop-state $GOLD/c8_rv_station_modify_0.roadstops
vehicle-ticks 20
dump-command-state $GOLD/c8_rv_station_modify_20.cmdstate
dump-c4-settings $GOLD/c8_rv_station_modify_20.c4settings
dump-map-checksum $GOLD/c8_rv_station_modify_20.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_modify_20.vehicles
dump-train-motion $GOLD/c8_rv_station_modify_20.motion
dump-roadstop-state $GOLD/c8_rv_station_modify_20.roadstops
cmd road-order-station 4 0 0
cmd road-order-station 4 1 1
cmd start-stop-vehicle-post 4 1
vehicle-ticks 80
dump-command-state $GOLD/c8_rv_station_modify_100.cmdstate
dump-c4-settings $GOLD/c8_rv_station_modify_100.c4settings
dump-map-checksum $GOLD/c8_rv_station_modify_100.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_modify_100.vehicles
dump-train-motion $GOLD/c8_rv_station_modify_100.motion
dump-roadstop-state $GOLD/c8_rv_station_modify_100.roadstops
cmd modify-order 4 1 0 1
cmd skip-to-order 4 1
EOF3
for t in 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600; do
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks 20
dump-command-state $GOLD/c8_rv_station_modify_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_station_modify_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_station_modify_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_modify_${t}.vehicles
dump-train-motion $GOLD/c8_rv_station_modify_${t}.motion
dump-roadstop-state $GOLD/c8_rv_station_modify_${t}.roadstops
EOF3
    if [ "$t" = "200" ] || [ "$t" = "400" ] || [ "$t" = "600" ]; then
        echo "dump-map $GOLD/c8_rv_station_modify_${t}.map" >> "$SCRIPT"
    fi
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_station_modify.log" 2>&1
echo "generated C8 modify-order road stop goldens in $GOLD"

#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_station_accept_deliver.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_station_accept_deliver_before.cmdstate
dump-c4-settings $GOLD/c8_rv_station_accept_deliver_before.c4settings
dump-map-checksum $GOLD/c8_rv_station_accept_deliver_before.mapchecksum
record $GOLD/c8_rv_station_accept_deliver.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 2492 0 0
cmd build-road 2491 10 0 0 65535
cmd build-road 2490 10 0 0 65535
cmd build-road 2489 10 0 0 65535
cmd build-road 2488 10 0 0 65535
cmd build-road 2487 10 0 0 65535
cmd build-road-stop 2490 1 1 0 1 0 0 0 0 65535 0
cmd build-road-stop 2488 1 1 0 1 0 0 0 0 65535 0
cmd build-vehicle-post 2492 116 0 255
dump-command-state $GOLD/c8_rv_station_accept_deliver_0.cmdstate
dump-c4-settings $GOLD/c8_rv_station_accept_deliver_0.c4settings
dump-map-checksum $GOLD/c8_rv_station_accept_deliver_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_accept_deliver_0.vehicles
dump-train-motion $GOLD/c8_rv_station_accept_deliver_0.motion
dump-map $GOLD/c8_rv_station_accept_deliver_0.map
dump-vehicle-cache $GOLD/c8_rv_station_accept_deliver_0.cache
dump-roadstop-state $GOLD/c8_rv_station_accept_deliver_0.roadstops
dump-station-cargo $GOLD/c8_rv_station_accept_deliver_0.cargo
dump-station-acceptance $GOLD/c8_rv_station_accept_deliver_0.accept
vehicle-ticks 20
dump-command-state $GOLD/c8_rv_station_accept_deliver_20.cmdstate
dump-c4-settings $GOLD/c8_rv_station_accept_deliver_20.c4settings
dump-map-checksum $GOLD/c8_rv_station_accept_deliver_20.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_accept_deliver_20.vehicles
dump-train-motion $GOLD/c8_rv_station_accept_deliver_20.motion
dump-roadstop-state $GOLD/c8_rv_station_accept_deliver_20.roadstops
dump-station-cargo $GOLD/c8_rv_station_accept_deliver_20.cargo
dump-station-acceptance $GOLD/c8_rv_station_accept_deliver_20.accept
cmd road-order-station 4 0 0
cmd road-order-station 4 1 1
cmd station-add-cargo 0 0 3
cmd start-stop-vehicle-post 4 1
EOF3
for t in 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460; do
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks 20
dump-command-state $GOLD/c8_rv_station_accept_deliver_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_station_accept_deliver_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_station_accept_deliver_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_accept_deliver_${t}.vehicles
dump-train-motion $GOLD/c8_rv_station_accept_deliver_${t}.motion
dump-roadstop-state $GOLD/c8_rv_station_accept_deliver_${t}.roadstops
dump-station-cargo $GOLD/c8_rv_station_accept_deliver_${t}.cargo
dump-station-acceptance $GOLD/c8_rv_station_accept_deliver_${t}.accept
EOF3
    if [ "$t" = "200" ] || [ "$t" = "400" ] || [ "$t" = "600" ]; then
        echo "dump-map $GOLD/c8_rv_station_accept_deliver_${t}.map" >> "$SCRIPT"
    fi
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_station_accept_deliver.log" 2>&1
echo "generated C8 accepting station delivery goldens in $GOLD"

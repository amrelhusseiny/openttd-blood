#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c11_station_industry_delivery.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c11_station_industry_delivery_before.cmdstate
dump-c4-settings $GOLD/c11_station_industry_delivery_before.c4settings
dump-map-checksum $GOLD/c11_station_industry_delivery_before.mapchecksum
record $GOLD/c11_station_industry_delivery.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1880 0 0
cmd build-road 1879 10 0 0 65535
cmd build-road 1878 10 0 0 65535
cmd build-road 1877 10 0 0 65535
cmd build-road 1876 10 0 0 65535
cmd build-road 1875 10 0 0 65535
cmd build-road-stop 1879 1 1 1 1 0 0 0 0 65535 0
cmd build-road-stop 1877 1 1 1 1 0 0 0 0 65535 0
cmd build-vehicle-post 1880 132 0 255
dump-command-state $GOLD/c11_station_industry_delivery_0.cmdstate
dump-c4-settings $GOLD/c11_station_industry_delivery_0.c4settings
dump-map-checksum $GOLD/c11_station_industry_delivery_0.mapchecksum
dump-vehicle-detail $GOLD/c11_station_industry_delivery_0.vehicles
dump-train-motion $GOLD/c11_station_industry_delivery_0.motion
dump-map $GOLD/c11_station_industry_delivery_0.map
dump-vehicle-cache $GOLD/c11_station_industry_delivery_0.cache
dump-roadstop-state $GOLD/c11_station_industry_delivery_0.roadstops
dump-station-cargo $GOLD/c11_station_industry_delivery_0.cargo
dump-industry-cargo $GOLD/c11_station_industry_delivery_0.indcargo
dump-station-acceptance $GOLD/c11_station_industry_delivery_0.accept
vehicle-ticks 20
dump-command-state $GOLD/c11_station_industry_delivery_20.cmdstate
dump-c4-settings $GOLD/c11_station_industry_delivery_20.c4settings
dump-map-checksum $GOLD/c11_station_industry_delivery_20.mapchecksum
dump-vehicle-detail $GOLD/c11_station_industry_delivery_20.vehicles
dump-train-motion $GOLD/c11_station_industry_delivery_20.motion
dump-roadstop-state $GOLD/c11_station_industry_delivery_20.roadstops
dump-station-cargo $GOLD/c11_station_industry_delivery_20.cargo
dump-industry-cargo $GOLD/c11_station_industry_delivery_20.indcargo
dump-station-acceptance $GOLD/c11_station_industry_delivery_20.accept
cmd road-order-station 4 0 0
cmd road-order-station 4 1 1
cmd station-add-cargo 0 3 3
cmd start-stop-vehicle-post 4 1
EOF3
for t in 40 60 80 100 120 140 160 180 200 220 240 260 280 300; do
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks 20
dump-command-state $GOLD/c11_station_industry_delivery_${t}.cmdstate
dump-c4-settings $GOLD/c11_station_industry_delivery_${t}.c4settings
dump-map-checksum $GOLD/c11_station_industry_delivery_${t}.mapchecksum
dump-vehicle-detail $GOLD/c11_station_industry_delivery_${t}.vehicles
dump-train-motion $GOLD/c11_station_industry_delivery_${t}.motion
dump-roadstop-state $GOLD/c11_station_industry_delivery_${t}.roadstops
dump-station-cargo $GOLD/c11_station_industry_delivery_${t}.cargo
dump-industry-cargo $GOLD/c11_station_industry_delivery_${t}.indcargo
dump-station-acceptance $GOLD/c11_station_industry_delivery_${t}.accept
EOF3
    if [ "$t" = "200" ] || [ "$t" = "400" ] || [ "$t" = "600" ]; then
        echo "dump-map $GOLD/c11_station_industry_delivery_${t}.map" >> "$SCRIPT"
    fi
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c11_station_industry_delivery.log" 2>&1
echo "generated C11 industry delivery goldens in $GOLD"

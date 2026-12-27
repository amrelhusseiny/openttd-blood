#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c11_station_rating.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c11_station_rating_before.cmdstate
dump-c4-settings $GOLD/c11_station_rating_before.c4settings
dump-map-checksum $GOLD/c11_station_rating_before.mapchecksum
record $GOLD/c11_station_rating.record oracle/saves/flat.sav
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
vehicle-ticks 20
cmd road-order-station 4 0 0
cmd road-order-station 4 1 1
cmd modify-order 4 1 2 2
cmd station-add-cargo 0 0 3
cmd start-stop-vehicle-post 4 1
vehicle-ticks 320
dump-c4-settings $GOLD/c11_station_rating_340.c4settings
dump-station-ratings $GOLD/c11_station_rating_340.ratings
station-ticks 185
dump-c4-settings $GOLD/c11_station_rating_525.c4settings
dump-station-ratings $GOLD/c11_station_rating_525.ratings
station-ticks 185
dump-c4-settings $GOLD/c11_station_rating_710.c4settings
dump-station-ratings $GOLD/c11_station_rating_710.ratings
station-ticks 185
dump-c4-settings $GOLD/c11_station_rating_895.c4settings
dump-station-ratings $GOLD/c11_station_rating_895.ratings
station-ticks 185
dump-command-state $GOLD/c11_station_rating_1080.cmdstate
dump-c4-settings $GOLD/c11_station_rating_1080.c4settings
dump-map-checksum $GOLD/c11_station_rating_1080.mapchecksum
dump-station-ratings $GOLD/c11_station_rating_1080.ratings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c11_station_rating.log" 2>&1
echo "generated C11 station rating goldens in $GOLD"

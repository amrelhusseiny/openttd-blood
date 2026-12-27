#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_station_order_flags.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_station_order_flags_before.cmdstate
dump-c4-settings $GOLD/c8_rv_station_order_flags_before.c4settings
dump-map-checksum $GOLD/c8_rv_station_order_flags_before.mapchecksum
record $GOLD/c8_rv_station_order_flags.record oracle/saves/flat.sav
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
cmd road-order-station 4 0 0
cmd road-order-station 4 1 1
dump-order-state $GOLD/c8_rv_station_order_flags_11.orders
cmd modify-order 4 1 0 1
dump-order-state $GOLD/c8_rv_station_order_flags_12.orders
cmd modify-order 4 1 0 2
dump-order-state $GOLD/c8_rv_station_order_flags_13.orders
cmd modify-order 4 1 2 2
cmd modify-order 4 1 3 4
cmd modify-order 4 1 0 0
dump-order-state $GOLD/c8_rv_station_order_flags_16.orders
cmd modify-order 4 1 0 0
cmd modify-order 4 1 2 4
dump-order-state $GOLD/c8_rv_station_order_flags_18.orders
cmd modify-order 4 1 2 2
dump-order-state $GOLD/c8_rv_station_order_flags_19.orders
cmd modify-order 4 1 2 1
dump-order-state $GOLD/c8_rv_station_order_flags_20.orders
cmd modify-order 4 1 2 0
dump-order-state $GOLD/c8_rv_station_order_flags_21.orders
cmd modify-order 4 1 2 3
cmd modify-order 4 1 3 4
dump-order-state $GOLD/c8_rv_station_order_flags_23.orders
cmd modify-order 4 1 3 2
dump-order-state $GOLD/c8_rv_station_order_flags_24.orders
cmd modify-order 4 1 3 3
dump-order-state $GOLD/c8_rv_station_order_flags_25.orders
cmd modify-order 4 1 3 0
dump-order-state $GOLD/c8_rv_station_order_flags_26.orders
cmd modify-order 4 1 3 1
cmd modify-order 4 1 3 0
cmd modify-order 4 0 3 2
dump-order-state $GOLD/c8_rv_station_order_flags_29.orders
cmd modify-order 4 0 0 2
dump-order-state $GOLD/c8_rv_station_order_flags_30.orders
cmd modify-order 4 0 2 1
cmd modify-order 4 0 0 3
dump-order-state $GOLD/c8_rv_station_order_flags_32.orders
cmd modify-order 4 0 1 0
cmd modify-order 4 0 9 0
cmd modify-order 4 2 0 0
cmd modify-order 4 1 0 4
cmd modify-order 4 1 3 2
dump-order-state $GOLD/c8_rv_station_order_flags_37.orders
cmd modify-order 4 1 2 4
dump-order-state $GOLD/c8_rv_station_order_flags_38.orders
dump-command-state $GOLD/c8_rv_station_order_flags_end.cmdstate
dump-c4-settings $GOLD/c8_rv_station_order_flags_end.c4settings
dump-map-checksum $GOLD/c8_rv_station_order_flags_end.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_station_order_flags_end.vehicles
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_station_order_flags.log" 2>&1
echo "generated C8 order flags goldens in $GOLD"

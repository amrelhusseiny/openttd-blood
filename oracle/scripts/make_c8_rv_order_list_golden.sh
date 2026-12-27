#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_order_list.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_order_list_before.cmdstate
dump-c4-settings $GOLD/c8_rv_order_list_before.c4settings
dump-map-checksum $GOLD/c8_rv_order_list_before.mapchecksum
record $GOLD/c8_rv_order_list.record oracle/saves/flat.sav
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
dump-order-state $GOLD/c8_rv_order_list_10.orders
cmd road-order-station 4 1 1
dump-order-state $GOLD/c8_rv_order_list_11.orders
cmd road-order-station 4 0 2
cmd road-order-station 4 1 3
cmd road-order-station 4 0 1
dump-order-state $GOLD/c8_rv_order_list_14.orders
cmd modify-order 4 2 2 4
dump-order-state $GOLD/c8_rv_order_list_15.orders
cmd modify-order 4 3 0 2
dump-order-state $GOLD/c8_rv_order_list_16.orders
cmd skip-to-order 4 2
dump-order-state $GOLD/c8_rv_order_list_17.orders
cmd delete-order 4 1
dump-order-state $GOLD/c8_rv_order_list_18.orders
cmd delete-order 4 0
dump-order-state $GOLD/c8_rv_order_list_19.orders
cmd delete-order 4 99
dump-order-state $GOLD/c8_rv_order_list_20.orders
dump-command-state $GOLD/c8_rv_order_list_end.cmdstate
dump-c4-settings $GOLD/c8_rv_order_list_end.c4settings
dump-map-checksum $GOLD/c8_rv_order_list_end.mapchecksum
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_order_list.log" 2>&1
echo "generated C8 full order list goldens in $GOLD"

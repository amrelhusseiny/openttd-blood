#!/bin/sh
# Generate C7 chained consist sale golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_consist_sell.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_consist_sell_before.cmdstate
dump-c4-settings $GOLD/c7_consist_sell_before.c4settings
dump-map-checksum $GOLD/c7_consist_sell_before.mapchecksum
dump-vehicle-detail $GOLD/c7_consist_sell_before.vehicles
record $GOLD/c7_consist_sell.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 28 0 255
cmd build-vehicle-post 1492 0 1 255
cmd sell-vehicle-post 9 0 0
dump-vehicle-detail $GOLD/c7_consist_sell_mid_engine.vehicles
cmd sell-vehicle-post 5 0 0
dump-vehicle-detail $GOLD/c7_consist_sell_mid_wagon.vehicles
cmd sell-vehicle-post 8 1 0
dump-c4-settings $GOLD/c7_consist_sell_after.c4settings
dump-map-checksum $GOLD/c7_consist_sell_after.mapchecksum
dump-command-state $GOLD/c7_consist_sell_after.cmdstate
dump-vehicle-detail $GOLD/c7_consist_sell_after.vehicles
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_consist_sell.log" 2>&1
echo "generated C7 consist sell goldens in $GOLD"

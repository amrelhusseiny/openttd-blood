#!/bin/sh
# C9 ship destination pathfinding golden (same water region patch, open water).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_dest.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_dest_before.cmdstate
dump-c4-settings $GOLD/c9_ship_dest_before.c4settings
dump-map-checksum $GOLD/c9_ship_dest_before.mapchecksum
record $GOLD/c9_ship_dest.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-ship-depot 280 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 276 5 1
cmd ship-dest 4 280
dump-vehicle-detail $GOLD/c9_ship_dest_0.vehicles
dump-command-state $GOLD/c9_ship_dest_0.cmdstate
dump-map-checksum $GOLD/c9_ship_dest_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_dest_0.c4settings
vehicle-ticks 100
dump-vehicle-detail $GOLD/c9_ship_dest_100.vehicles
dump-command-state $GOLD/c9_ship_dest_100.cmdstate
dump-map-checksum $GOLD/c9_ship_dest_100.mapchecksum
dump-c4-settings $GOLD/c9_ship_dest_100.c4settings
vehicle-ticks 100
dump-vehicle-detail $GOLD/c9_ship_dest_200.vehicles
dump-command-state $GOLD/c9_ship_dest_200.cmdstate
dump-map-checksum $GOLD/c9_ship_dest_200.mapchecksum
dump-c4-settings $GOLD/c9_ship_dest_200.c4settings
vehicle-ticks 100
dump-vehicle-detail $GOLD/c9_ship_dest_300.vehicles
dump-command-state $GOLD/c9_ship_dest_300.cmdstate
dump-map-checksum $GOLD/c9_ship_dest_300.mapchecksum
dump-c4-settings $GOLD/c9_ship_dest_300.c4settings
vehicle-ticks 100
dump-vehicle-detail $GOLD/c9_ship_dest_400.vehicles
dump-command-state $GOLD/c9_ship_dest_400.cmdstate
dump-map-checksum $GOLD/c9_ship_dest_400.mapchecksum
dump-c4-settings $GOLD/c9_ship_dest_400.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_dest.log" 2>&1
echo "generated C9 ship destination goldens in $GOLD"

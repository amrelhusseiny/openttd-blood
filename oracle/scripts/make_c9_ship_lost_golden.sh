#!/bin/sh
# C9 unreachable ship destination / lost-path random-walk golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_lost.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_lost_before.cmdstate
dump-c4-settings $GOLD/c9_ship_lost_before.c4settings
dump-map-checksum $GOLD/c9_ship_lost_before.mapchecksum
record $GOLD/c9_ship_lost.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-ship-depot 4131 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 276 5 1
cmd ship-dest 4 4131
dump-vehicle-detail $GOLD/c9_ship_lost_0.vehicles
dump-command-state $GOLD/c9_ship_lost_0.cmdstate
dump-map-checksum $GOLD/c9_ship_lost_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_lost_0.c4settings
vehicle-ticks 100
dump-vehicle-detail $GOLD/c9_ship_lost_100.vehicles
dump-command-state $GOLD/c9_ship_lost_100.cmdstate
dump-map-checksum $GOLD/c9_ship_lost_100.mapchecksum
dump-c4-settings $GOLD/c9_ship_lost_100.c4settings
vehicle-ticks 100
dump-vehicle-detail $GOLD/c9_ship_lost_200.vehicles
dump-command-state $GOLD/c9_ship_lost_200.cmdstate
dump-map-checksum $GOLD/c9_ship_lost_200.mapchecksum
dump-c4-settings $GOLD/c9_ship_lost_200.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_lost.log" 2>&1
echo "generated C9 ship lost goldens in $GOLD"

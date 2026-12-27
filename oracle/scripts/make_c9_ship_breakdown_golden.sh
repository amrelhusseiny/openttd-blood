#!/bin/sh
# C9 ship breakdown movement golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_breakdown.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_breakdown_before.cmdstate
dump-c4-settings $GOLD/c9_ship_breakdown_before.c4settings
dump-map-checksum $GOLD/c9_ship_breakdown_before.mapchecksum
record $GOLD/c9_ship_breakdown.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 276 5 1
cmd ship-set-breakdown 4 2 10
dump-vehicle-detail $GOLD/c9_ship_breakdown_0.vehicles
dump-command-state $GOLD/c9_ship_breakdown_0.cmdstate
dump-map-checksum $GOLD/c9_ship_breakdown_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_breakdown_0.c4settings
vehicle-ticks 10
dump-vehicle-detail $GOLD/c9_ship_breakdown_10.vehicles
dump-command-state $GOLD/c9_ship_breakdown_10.cmdstate
dump-map-checksum $GOLD/c9_ship_breakdown_10.mapchecksum
dump-c4-settings $GOLD/c9_ship_breakdown_10.c4settings
vehicle-ticks 20
dump-vehicle-detail $GOLD/c9_ship_breakdown_30.vehicles
dump-command-state $GOLD/c9_ship_breakdown_30.cmdstate
dump-map-checksum $GOLD/c9_ship_breakdown_30.mapchecksum
dump-c4-settings $GOLD/c9_ship_breakdown_30.c4settings
vehicle-ticks 20
dump-vehicle-detail $GOLD/c9_ship_breakdown_50.vehicles
dump-command-state $GOLD/c9_ship_breakdown_50.cmdstate
dump-map-checksum $GOLD/c9_ship_breakdown_50.mapchecksum
dump-c4-settings $GOLD/c9_ship_breakdown_50.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_breakdown.log" 2>&1
echo "generated C9 ship breakdown goldens in $GOLD"

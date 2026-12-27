#!/bin/sh
# C9 ship running cost / economy-day aging golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_econ.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_econ_before.cmdstate
dump-c4-settings $GOLD/c9_ship_econ_before.c4settings
dump-map-checksum $GOLD/c9_ship_econ_before.mapchecksum
record $GOLD/c9_ship_econ.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
cmd ship-set-running-ticks 4 100
dump-vehicle-detail $GOLD/c9_ship_econ_0.vehicles
dump-command-state $GOLD/c9_ship_econ_0.cmdstate
dump-map-checksum $GOLD/c9_ship_econ_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_econ_0.c4settings
cmd ship-economy-day 4 1
dump-vehicle-detail $GOLD/c9_ship_econ_1.vehicles
dump-command-state $GOLD/c9_ship_econ_1.cmdstate
dump-map-checksum $GOLD/c9_ship_econ_1.mapchecksum
dump-c4-settings $GOLD/c9_ship_econ_1.c4settings
cmd ship-economy-day 4 7
dump-vehicle-detail $GOLD/c9_ship_econ_8.vehicles
dump-command-state $GOLD/c9_ship_econ_8.cmdstate
dump-map-checksum $GOLD/c9_ship_econ_8.mapchecksum
dump-c4-settings $GOLD/c9_ship_econ_8.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_econ.log" 2>&1
echo "generated C9 ship economy goldens in $GOLD"

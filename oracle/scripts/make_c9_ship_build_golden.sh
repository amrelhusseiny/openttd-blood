#!/bin/sh
# C9 ship depot + ship vehicle build golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_build.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_build_before.cmdstate
dump-c4-settings $GOLD/c9_ship_build_before.c4settings
dump-map-checksum $GOLD/c9_ship_build_before.mapchecksum
record $GOLD/c9_ship_build.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
dump-map $GOLD/c9_ship_build_after.map
dump-c4-settings $GOLD/c9_ship_build_after.c4settings
dump-map-checksum $GOLD/c9_ship_build_after.mapchecksum
dump-command-state $GOLD/c9_ship_build_after.cmdstate
dump-vehicle-detail $GOLD/c9_ship_build_after.vehicles
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_build.log" 2>&1
echo "generated C9 ship build goldens in $GOLD"

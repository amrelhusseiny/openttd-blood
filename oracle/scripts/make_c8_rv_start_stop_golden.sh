#!/bin/sh
# Generate C8 road vehicle start/stop golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_start_stop.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_start_stop_before.cmdstate
dump-c4-settings $GOLD/c8_rv_start_stop_before.c4settings
dump-map-checksum $GOLD/c8_rv_start_stop_before.mapchecksum
record $GOLD/c8_rv_start_stop.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-vehicle-post 1492 116 0 255
cmd start-stop-vehicle-post 4 1
cmd start-stop-vehicle-post 4 1
dump-map $GOLD/c8_rv_start_stop_after.map
dump-c4-settings $GOLD/c8_rv_start_stop_after.c4settings
dump-map-checksum $GOLD/c8_rv_start_stop_after.mapchecksum
dump-command-state $GOLD/c8_rv_start_stop_after.cmdstate
dump-vehicle-detail $GOLD/c8_rv_start_stop_after.vehicles
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_start_stop.log" 2>&1
echo "generated C8 road vehicle start/stop goldens in $GOLD"

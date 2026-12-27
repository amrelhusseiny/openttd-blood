#!/bin/sh
# Generate C8 road vehicle build validation error golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_build_errors.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_build_errors_before.cmdstate
dump-c4-settings $GOLD/c8_rv_build_errors_before.c4settings
dump-map-checksum $GOLD/c8_rv_build_errors_before.mapchecksum
record $GOLD/c8_rv_build_errors.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 204 0 255
cmd build-vehicle-post 1493 116 0 255
dump-map $GOLD/c8_rv_build_errors_after.map
dump-c4-settings $GOLD/c8_rv_build_errors_after.c4settings
dump-map-checksum $GOLD/c8_rv_build_errors_after.mapchecksum
dump-command-state $GOLD/c8_rv_build_errors_after.cmdstate
dump-vehicle-detail $GOLD/c8_rv_build_errors_after.vehicles
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_build_errors.log" 2>&1
echo "generated C8 road vehicle build error goldens in $GOLD"

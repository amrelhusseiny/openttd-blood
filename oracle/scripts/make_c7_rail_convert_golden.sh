#!/bin/sh
# Generate C7 rail conversion and build-time conversion goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_convert.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
cmd set-company-avail-railtypes 0 15
dump-command-state $GOLD/c7_rail_convert_before.cmdstate
dump-c4-settings $GOLD/c7_rail_convert_before.c4settings
dump-map-checksum $GOLD/c7_rail_convert_before.mapchecksum
record $GOLD/c7_rail_convert.record oracle/saves/flat.sav
cmd build-rail 1492 0 0 0
cmd build-rail 1492 0 1 0
cmd convert-rail 1492 1492 1 0
cmd convert-rail 1492 1492 1 0
cmd convert-rail 1492 1492 2 0
cmd convert-rail 1492 1492 3 0
cmd convert-rail 1492 1492 0 0
cmd build-rail-depot 1493 0 0
cmd convert-rail 1493 1493 1 0
cmd convert-rail 1493 1493 99 0
cmd convert-rail 1493 1493 2 1
cmd convert-rail 1498 1498 1 0
cmd build-rail-long 1495 1494 0 0 0 0
cmd convert-rail 1495 1494 1 0
cmd convert-rail 1495 1494 1 0
cmd build-rail 1496 0 0 0
cmd build-rail 1496 1 1 0
cmd build-rail 1497 1 0 0
cmd build-rail 1497 0 1 0
cmd build-rail 1497 2 2 0
cmd convert-rail 1495 65535 1 0
dump-c4-settings $GOLD/c7_rail_convert_after.c4settings
dump-map-checksum $GOLD/c7_rail_convert_after.mapchecksum
dump-command-state $GOLD/c7_rail_convert_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_convert.log" 2>&1
echo "generated C7 rail convert goldens in $GOLD"

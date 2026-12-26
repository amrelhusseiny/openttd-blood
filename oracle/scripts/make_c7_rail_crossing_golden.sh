#!/bin/sh
# Generate C7 rail/road level crossing build/remove/convert/clear goldens.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_crossing.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
cmd set-company-avail-railtypes 0 15
dump-command-state $GOLD/c7_rail_crossing_before.cmdstate
dump-c4-settings $GOLD/c7_rail_crossing_before.c4settings
dump-map-checksum $GOLD/c7_rail_crossing_before.mapchecksum
record $GOLD/c7_rail_crossing.record oracle/saves/flat.sav
cmd build-road 1492 10 0 0 65535
cmd build-rail 1492 0 1 0
cmd build-rail 1492 0 1 0
cmd build-rail 1492 0 0 0
cmd remove-rail 1492 1
cmd build-rail 1492 0 1 0
cmd convert-rail 1492 1492 1 0
cmd clear 1492
cmd build-rail 1493 0 0 0
cmd build-road 1493 5 0 0 65535
cmd build-road 1493 5 0 0 65535
cmd build-road 1493 10 0 0 65535
cmd remove-rail 1493 0
cmd clear 1493
cmd build-road 1494 1 0 0 65535
cmd build-rail 1494 0 0 0
cmd build-road 1495 5 0 0 65535
cmd build-rail 1495 0 1 0
cmd build-road 1496 10 0 0 65535
cmd build-rail 1496 0 0 0
cmd build-road 1497 5 0 0 65535
cmd build-rail 1497 0 0 0
cmd clear 1497
dump-c4-settings $GOLD/c7_rail_crossing_after.c4settings
dump-map-checksum $GOLD/c7_rail_crossing_after.mapchecksum
dump-command-state $GOLD/c7_rail_crossing_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_crossing.log" 2>&1
echo "generated C7 rail crossing goldens in $GOLD"

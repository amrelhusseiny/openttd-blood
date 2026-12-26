#!/bin/sh
# Generate C7 signal build/convert/copy/remove and rail-signal interaction goldens.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_signal.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
dump-command-state $GOLD/c7_rail_signal_before.cmdstate
dump-c4-settings $GOLD/c7_rail_signal_before.c4settings
dump-map-checksum $GOLD/c7_rail_signal_before.mapchecksum
record $GOLD/c7_rail_signal.record oracle/saves/flat.sav
cmd build-rail 1492 0 0 0
cmd build-signal 1492 0 0 0 0 0 0 0 0 0 0 0
cmd build-signal 1492 0 0 0 0 0 0 0 0 0 0 0
cmd build-signal 1492 0 1 0 0 0 1 1 3 0 0
cmd build-signal 1492 0 0 1 1 0 0 0 0 0 0
cmd build-signal 1492 0 5 1 0 1 0 0 0 0 0
cmd build-signal 1492 0 0 1 1 0 0 0 0 0 0
cmd build-signal 1492 0 0 1 0 0 0 0 0 0 4
cmd build-signal 1492 0 0 0 0 0 0 0 0 0 3
cmd build-signal 1492 0 6 0 0 0 0 0 0 0 0 0
cmd build-signal 1492 0 0 2 0 0 0 0 0 0 0 0
cmd build-signal 1492 0 0 0 0 0 0 2 1 0 0
cmd build-signal 1492 0 0 0 0 0 0 0 6 0 0
cmd build-rail 1493 0 0 0
cmd build-signal 1493 0 4 0 0 0 0 0 0 0 0 0
cmd build-signal 1493 0 5 0 1 0 0 0 0 0 0 0
cmd remove-signal 1493 0
cmd remove-signal 1493 0
cmd build-rail 1494 0 0 0
cmd build-rail 1494 0 1 0
cmd build-signal 1494 0 0 0 0 0 0 0 0 0 0 0
cmd build-rail 1495 0 0 0
cmd build-signal 1495 0 0 0 0 0 0 0 0 0 0 0
cmd build-rail 1495 0 1 0
cmd build-rail 1495 0 1 1
cmd build-rail 1496 0 0 0
cmd build-signal 1496 0 0 0 0 0 0 0 0 0 0 0
cmd remove-rail 1496 0
cmd build-rail 1497 0 0 0
cmd build-signal 1497 0 0 0 0 0 0 0 0 0 0 0
cmd clear 1497
cmd build-rail 1498 0 0 0
cmd build-signal 1498 1 0 0 0 0 0 0 0 0 0 0
cmd build-signal 1491 0 0 0 0 0 0 0 0 0 0 0
dump-c4-settings $GOLD/c7_rail_signal_after.c4settings
dump-map-checksum $GOLD/c7_rail_signal_after.mapchecksum
dump-command-state $GOLD/c7_rail_signal_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_signal.log" 2>&1
echo "generated C7 rail signal goldens in $GOLD"

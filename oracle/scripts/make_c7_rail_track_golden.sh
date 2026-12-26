#!/bin/sh
# Generate C7 long-track build/remove and single-track removal goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_track.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
dump-command-state $GOLD/c7_rail_track_before.cmdstate
dump-c4-settings $GOLD/c7_rail_track_before.c4settings
dump-map-checksum $GOLD/c7_rail_track_before.mapchecksum
record $GOLD/c7_rail_track.record oracle/saves/flat.sav
cmd build-rail-long 1489 1491 0 0 0 0
cmd build-rail-long 1489 1491 0 0 0 0
cmd build-rail-long 1747 1491 0 1 0 0
cmd build-rail-long 1618 1491 0 2 0 0
cmd build-rail-long 65535 1491 0 0 0 0
cmd build-rail-long 1489 1491 99 0 0 0
cmd build-rail-long 1489 1491 0 9 0 0
cmd build-rail-long 1489 1491 0 0 0 1
cmd remove-rail 1491 0
cmd remove-rail 1491 1
cmd remove-rail 1491 4
cmd remove-rail-long 1489 1491 0
cmd remove-rail-long 1618 1491 2
cmd remove-rail 1747 1
cmd remove-rail 1491 2
cmd remove-rail-long 1489 1491 9
cmd remove-rail 1491 9
dump-c4-settings $GOLD/c7_rail_track_after.c4settings
dump-map-checksum $GOLD/c7_rail_track_after.mapchecksum
dump-command-state $GOLD/c7_rail_track_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_track.log" 2>&1
echo "generated C7 rail track goldens in $GOLD"

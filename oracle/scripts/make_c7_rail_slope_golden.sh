#!/bin/sh
# Generate C7 rail/depot slope-foundation goldens on flat.sav slope 3/12 tiles.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_slope.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
dump-command-state $GOLD/c7_rail_slope_before.cmdstate
dump-c4-settings $GOLD/c7_rail_slope_before.c4settings
dump-map-checksum $GOLD/c7_rail_slope_before.mapchecksum
record $GOLD/c7_rail_slope.record oracle/saves/flat.sav
cmd build-rail 1589 0 0 0
cmd build-rail 1591 0 1 0
cmd build-rail 1703 0 2 0
cmd build-rail 1712 0 3 0
cmd build-rail 1819 0 4 0
cmd build-rail 1830 0 5 0
cmd build-rail 1590 0 0 0
cmd build-rail 1592 0 1 0
cmd build-rail 1721 0 2 0
cmd build-rail 1820 0 3 0
cmd build-rail 1833 0 4 0
cmd build-rail 1852 0 5 0
cmd build-rail-depot 1834 0 0
cmd build-rail-depot 1944 0 1
cmd build-rail-depot 1957 0 2
cmd build-rail-depot 2081 0 3
cmd build-rail-depot 1945 0 0
cmd build-rail-depot 1949 0 1
cmd build-rail-depot 1981 0 2
cmd build-rail-depot 2078 0 3
cmd build-rail 1703 0 0 0
cmd build-rail 1703 0 1 0
dump-c4-settings $GOLD/c7_rail_slope_after.c4settings
dump-map-checksum $GOLD/c7_rail_slope_after.mapchecksum
dump-command-state $GOLD/c7_rail_slope_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_slope.log" 2>&1
echo "generated C7 rail slope goldens in $GOLD"

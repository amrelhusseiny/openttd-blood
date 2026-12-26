#!/bin/sh
# Generate C7 CmdBuildRail (single tile) goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_build.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
dump-command-state $GOLD/c7_rail_build_before.cmdstate
dump-c4-settings $GOLD/c7_rail_build_before.c4settings
dump-map-checksum $GOLD/c7_rail_build_before.mapchecksum
record $GOLD/c7_rail_build.record oracle/saves/flat.sav
cmd build-rail 1491 0 0 0
cmd build-rail 1491 0 1 0
cmd build-rail 1491 0 0 0
cmd build-rail 1491 99 0 0
cmd build-rail 1491 0 9 0
dump-c4-settings $GOLD/c7_rail_build_after.c4settings
dump-map-checksum $GOLD/c7_rail_build_after.mapchecksum
dump-command-state $GOLD/c7_rail_build_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_build.log" 2>&1
echo "generated C7 rail build goldens in $GOLD"

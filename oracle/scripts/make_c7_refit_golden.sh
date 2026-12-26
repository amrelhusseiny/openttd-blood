#!/bin/sh
# Generate C7 base train refit validation golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_refit.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_refit_before.cmdstate
dump-c4-settings $GOLD/c7_refit_before.c4settings
dump-map-checksum $GOLD/c7_refit_before.mapchecksum
dump-vehicle-detail $GOLD/c7_refit_before.vehicles
record $GOLD/c7_refit.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 28 0 255
cmd refit-vehicle-post 5 1 0 0 1 1
cmd refit-vehicle-post 6 0 0 0 1 1
cmd refit-vehicle-post 4 1 0 0 1 1
cmd refit-vehicle-post 5 0 0 0 1 0
cmd refit-vehicle-post 5 64 0 0 1 1
cmd refit-vehicle-post 9999 1 0 0 1 1
cmd refit-vehicle-post 0 1 0 0 1 1
cmd refit-vehicle-post 6 0 0 1 1 1
dump-c4-settings $GOLD/c7_refit_after.c4settings
dump-map-checksum $GOLD/c7_refit_after.mapchecksum
dump-command-state $GOLD/c7_refit_after.cmdstate
dump-vehicle-detail $GOLD/c7_refit_after.vehicles
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_refit.log" 2>&1
echo "generated C7 refit goldens in $GOLD"

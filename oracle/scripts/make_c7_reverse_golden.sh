#!/bin/sh
# Generate C7 train reverse-direction golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_reverse.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_reverse_before.cmdstate
dump-c4-settings $GOLD/c7_reverse_before.c4settings
dump-map-checksum $GOLD/c7_reverse_before.mapchecksum
dump-vehicle-detail $GOLD/c7_reverse_before.vehicles
record $GOLD/c7_reverse.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 0 1 255
cmd reverse-train-post 7 1
cmd reverse-train-post 5 1
cmd reverse-train-post 6 1
cmd reverse-train-post 7 1
cmd reverse-train-post 7 0
cmd reverse-train-post 9999 1
cmd reverse-train-post 0 1
dump-c4-settings $GOLD/c7_reverse_after.c4settings
dump-map-checksum $GOLD/c7_reverse_after.mapchecksum
dump-command-state $GOLD/c7_reverse_after.cmdstate
dump-vehicle-detail $GOLD/c7_reverse_after.vehicles
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_reverse.log" 2>&1
echo "generated C7 reverse goldens in $GOLD"

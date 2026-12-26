#!/bin/sh
# Generate C7 train ConsistChanged cache golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_cache.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_cache_before.cmdstate
dump-c4-settings $GOLD/c7_cache_before.c4settings
dump-map-checksum $GOLD/c7_cache_before.mapchecksum
dump-vehicle-cache $GOLD/c7_cache_before.cache
record $GOLD/c7_cache.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 27 0 255
cmd build-vehicle-post 1492 28 0 255
cmd build-vehicle-post 1492 0 1 255
cmd build-vehicle-post 1492 29 0 255
dump-c4-settings $GOLD/c7_cache_after.c4settings
dump-map-checksum $GOLD/c7_cache_after.mapchecksum
dump-command-state $GOLD/c7_cache_after.cmdstate
dump-vehicle-cache $GOLD/c7_cache_after.cache
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_cache.log" 2>&1
echo "generated C7 cache goldens in $GOLD"

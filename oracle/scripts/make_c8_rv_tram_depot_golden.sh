#!/bin/sh
# Generate C8 tram depot construction/rotation/clear golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_tram_depot.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_tram_depot_before.cmdstate
dump-c4-settings $GOLD/c8_rv_tram_depot_before.c4settings
dump-map-checksum $GOLD/c8_rv_tram_depot_before.mapchecksum
record $GOLD/c8_rv_tram_depot.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 1 0
cmd build-road-depot 1492 1 1
cmd clear 1492
dump-map $GOLD/c8_rv_tram_depot_after.map
dump-c4-settings $GOLD/c8_rv_tram_depot_after.c4settings
dump-map-checksum $GOLD/c8_rv_tram_depot_after.mapchecksum
dump-command-state $GOLD/c8_rv_tram_depot_after.cmdstate
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_tram_depot.log" 2>&1
echo "generated C8 tram depot goldens in $GOLD"

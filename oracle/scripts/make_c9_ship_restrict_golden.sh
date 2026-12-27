#!/bin/sh
# C9 cross-water-region ship destination pathfinding/path-cache golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_restrict.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_restrict_before.cmdstate
dump-c4-settings $GOLD/c9_ship_restrict_before.c4settings
dump-map-checksum $GOLD/c9_ship_restrict_before.mapchecksum
record $GOLD/c9_ship_restrict.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd ship-pf-max-nodes 20
cmd build-ship-depot 9033 0
cmd build-ship-depot 292 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 276 5 1
cmd ship-dest 4 292
dump-vehicle-detail $GOLD/c9_ship_restrict_0.vehicles
dump-command-state $GOLD/c9_ship_restrict_0.cmdstate
dump-map-checksum $GOLD/c9_ship_restrict_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_restrict_0.c4settings
EOF3
for t in 300 600 900 1200 1500; do
  cat >> "$SCRIPT" <<EOF3
vehicle-ticks 300
dump-vehicle-detail $GOLD/c9_ship_restrict_${t}.vehicles
dump-command-state $GOLD/c9_ship_restrict_${t}.cmdstate
dump-map-checksum $GOLD/c9_ship_restrict_${t}.mapchecksum
dump-c4-settings $GOLD/c9_ship_restrict_${t}.c4settings
EOF3
done
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_restrict.log" 2>&1
echo "generated C9 ship far destination goldens in $GOLD"

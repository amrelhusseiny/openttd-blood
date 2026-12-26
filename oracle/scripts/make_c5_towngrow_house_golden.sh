#!/bin/sh
# Generate C5 GrowTown house-placement map-changing golden on flat.sav (three ticks).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c5_towngrow_house.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c5_towngrow_house_before.c4settings
dump-town-state $GOLD/c5_towngrow_house_before.townstate
dump-map $GOLD/c5_towngrow_house_before.map
record $GOLD/c5_towngrow_house.record oracle/saves/flat.sav
cmd town-growth-rate-post 0 1 0
town-ticks 10000
dump-map $GOLD/c5_towngrow_house_after.map
dump-town-state $GOLD/c5_towngrow_house_after.townstate
dump-c4-settings $GOLD/c5_towngrow_house_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c5_towngrow_house.log" 2>&1
echo "generated C5 towngrow_house golden in $GOLD"

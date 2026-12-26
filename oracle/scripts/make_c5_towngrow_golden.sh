#!/bin/sh
# Generate C5 GrowTown road map-changing golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c5_towngrow.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c5_towngrow_before.c4settings
dump-town-state $GOLD/c5_towngrow_before.townstate
dump-map $GOLD/c5_towngrow_before.map
record $GOLD/c5_towngrow.record oracle/saves/flat.sav
cmd town-growth-rate-post 0 1 0
town-ticks 1
dump-map $GOLD/c5_towngrow_after.map
dump-town-state $GOLD/c5_towngrow_after.townstate
dump-c4-settings $GOLD/c5_towngrow_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c5_towngrow.log" 2>&1
echo "generated C5 towngrow golden in $GOLD"

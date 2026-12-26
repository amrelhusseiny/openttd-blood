#!/bin/sh
# Generate C5 TownTickHandler decrement golden on flat.sav (grow_counter > 0 path).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c5_towntick.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c5_towntick_before.c4settings
dump-town-state $GOLD/c5_towntick_before.townstate
record $GOLD/c5_towntick.record oracle/saves/flat.sav
cmd town-growth-rate-post 3 8000 0
town-ticks 1
dump-map $GOLD/c5_towntick_after.map
dump-town-state $GOLD/c5_towntick_after.townstate
dump-c4-settings $GOLD/c5_towntick_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" \
    > "$TMP/c5_towntick.log" 2>&1
echo "generated C5 town tick golden in $GOLD"

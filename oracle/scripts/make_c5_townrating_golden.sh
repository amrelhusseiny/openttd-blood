#!/bin/sh
# Generate C5 CmdTownRating golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c5_townrating.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c5_townrating_before.c4settings
dump-town-state $GOLD/c5_townrating_before.townstate
record $GOLD/c5_townrating.record oracle/saves/flat.sav
cmd town-rating-post 0 0 200 0
cmd town-rating-post 0 0 5000 0
cmd town-rating-post 0 0 -5000 0
cmd town-rating-post 999 0 100 0
cmd town-rating-post 0 14 100 0
cmd town-rating-post 0 0 300 0
dump-map $GOLD/c5_townrating_after.map
dump-town-state $GOLD/c5_townrating_after.townstate
dump-c4-settings $GOLD/c5_townrating_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" \
    > "$TMP/c5_townrating.log" 2>&1
echo "generated C5 town rating golden in $GOLD"

#!/bin/sh
# Generate C5 house-clear command golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c5_house.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c5_house_before.c4settings
dump-map $GOLD/c5_house_before.map
dump-town-state $GOLD/c5_house_before.townstate
record $GOLD/c5_house.record oracle/saves/flat.sav
cmd clear 13601
cmd clear 13731
cmd clear 5999
cmd clear 13727
dump-map $GOLD/c5_house_after.map
dump-town-state $GOLD/c5_house_after.townstate
dump-c4-settings $GOLD/c5_house_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" \
    > "$TMP/c5_house.log" 2>&1
echo "generated C5 house-clear golden in $GOLD"

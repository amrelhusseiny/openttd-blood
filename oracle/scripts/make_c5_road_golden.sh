#!/bin/sh
# Generate C5 BuildRoad flat Clear/Normal Road golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c5_road.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c5_road_before.c4settings
record $GOLD/c5_road.record oracle/saves/flat.sav
cmd build-road 13598 10 0 0 65535
cmd build-road 13598 4 0 0 65535
cmd build-road 13598 10 0 0 65535
cmd build-road 13856 4 0 0 65535
cmd build-road 13598 0 0 0 65535
dump-map $GOLD/c5_road_after.map
dump-c4-settings $GOLD/c5_road_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" \
    > "$TMP/c5_road.log" 2>&1
echo "generated C5 road golden in $GOLD"

#!/bin/sh
# Generate C7 rail-depot train sell vehicle golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_train_sell.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_train_sell_before.cmdstate
dump-c4-settings $GOLD/c7_train_sell_before.c4settings
dump-map-checksum $GOLD/c7_train_sell_before.mapchecksum
dump-state $GOLD/c7_train_sell_before.state
record $GOLD/c7_train_sell.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 0 0 255
cmd sell-vehicle-post 4 0 0
cmd sell-vehicle-post 4 0 0
cmd build-vehicle-post 1492 0 0 255
cmd sell-vehicle-post 5 1 0
cmd sell-vehicle-post 5 0 0
cmd sell-vehicle-post 9999 0 0
cmd sell-vehicle-post 0 0 0
cmd build-vehicle-post 1492 0 0 255
cmd sell-vehicle-post 4 0 1
dump-c4-settings $GOLD/c7_train_sell_after.c4settings
dump-map-checksum $GOLD/c7_train_sell_after.mapchecksum
dump-command-state $GOLD/c7_train_sell_after.cmdstate
dump-state $GOLD/c7_train_sell_after.state
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_train_sell.log" 2>&1
echo "generated C7 train sell goldens in $GOLD"

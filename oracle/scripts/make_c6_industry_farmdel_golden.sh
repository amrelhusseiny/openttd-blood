#!/bin/sh
# Generate C6 farm closure/destructor cleanup goldens (PlantFields field ownership
# cleared by ClearTile_Industry in editor mode) on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_farmdel.txt"
step() {
    tag=$1
    echo "dump-c4-settings $GOLD/c6_ind_farmdel_${tag}.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_farmdel_${tag}.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_farmdel_${tag}.txt"
}
{
    echo "load-raw oracle/saves/flat.sav"
    step before
    echo "record $GOLD/c6_ind_farmdel.record oracle/saves/flat.sav"
    echo "cmd build-industry-post 1491 9 0 1 12345 0"
    step built
    echo "set-game-mode 2"
    echo "cmd clear 1491"
    step cleared
    echo "record-end"
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_farmdel.log" 2>&1
echo "generated C6 industry farmdel goldens in $GOLD"

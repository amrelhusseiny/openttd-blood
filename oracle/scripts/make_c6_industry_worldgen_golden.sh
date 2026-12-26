#!/bin/sh
# Generate C6 map-generation (_generating_world) industry construction goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_worldgen.txt"
step() {
    tag=$1
    echo "dump-c4-settings $GOLD/c6_ind_worldgen_${tag}.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_worldgen_${tag}.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_worldgen_${tag}.txt"
}
{
    echo "load-raw oracle/saves/flat.sav"
    step before
    echo "record $GOLD/c6_ind_worldgen.record oracle/saves/flat.sav"
    echo "set-generating-world 1"
    echo "cmd build-industry-post 2193 0 0 1 12345 0"
    step built
    for t in 2193 2194 2195 2322 2450 2451; do
        echo "tile-loop $t"
    done
    step comp
    echo "record-end"
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_worldgen.log" 2>&1
echo "generated C6 industry worldgen goldens in $GOLD"

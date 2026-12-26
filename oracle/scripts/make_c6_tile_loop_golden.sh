#!/bin/sh
# Generate C6 industry tile-loop goldens on representative completed tiles.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
gen() {
    name=$1; shift
    script="$TMP/c6_tile_loop_${name}.txt"
    : > "$GOLD/c6_tile_loop_${name}.tiles"
    {
        echo "load-raw oracle/saves/${name}.sav"
        echo "dump-map $GOLD/c6_tile_loop_${name}_before.map"
        echo "dump-c4-settings $GOLD/c6_tile_loop_${name}_before.c4settings"
        for t in "$@"; do
            echo "$t" >> "$GOLD/c6_tile_loop_${name}.tiles"
            echo "tile-loop $t"
        done
        echo "dump-map $GOLD/c6_tile_loop_${name}.map"
        echo "dump-c4-settings $GOLD/c6_tile_loop_${name}.c4settings"
    } > "$script"
    env OTTD_ORACLE_SCRIPT="$script" OTTD_ORACLE_RES=640x480 timeout 180 \
        "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/${name}.sav" > "$TMP/c6_tile_loop_${name}.log" 2>&1
}
gen town_industry 14186 11295 11168 11168 11168 6479 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10395 10394
gen toyland 12846 9950 10889 10889 8148 8148 8148 8148 8148 8149 11563 11563 12655 12655 12655 12655 12655 12655
gen tropic 4559 4432 4560 4560
gen flat 10397 10397
echo "generated C6 tile-loop goldens in $GOLD"

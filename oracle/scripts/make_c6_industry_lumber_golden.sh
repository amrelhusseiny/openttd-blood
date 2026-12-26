#!/bin/sh
# Generate C6 lumber-mill construction and ChopLumberMillTrees goldens on tropic.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_lumber.txt"
step() {
    tag=$1
    echo "dump-c4-settings $GOLD/c6_ind_lumber_${tag}.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_lumber_${tag}.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_lumber_${tag}.txt"
}
{
    echo "load-raw oracle/saves/tropic.sav"
    step before
    echo "record $GOLD/c6_ind_lumber.record oracle/saves/tropic.sav"
    echo "cmd build-industry-post 7465 25 0 1 12345 0"
    step built
    for t in 7465 7466 7593 7594; do
        n=0
        while [ "$n" -lt 16 ]; do
            echo "tile-loop $t"
            n=$((n + 1))
        done
    done
    step comp
    echo "industry-ticks 1024"
    step t1024
    echo "record-end"
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/tropic.sav" > "$TMP/c6_ind_lumber.log" 2>&1
echo "generated C6 industry lumber goldens in $GOLD"

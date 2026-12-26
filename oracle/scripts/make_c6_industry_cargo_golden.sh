#!/bin/sh
# Generate C6 TransportIndustryGoods cargo-movement goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_cargo.txt"
step() {
    tag=$1
    echo "dump-c4-settings $GOLD/c6_ind_cargo_${tag}.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_cargo_${tag}.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_cargo_${tag}.txt"
}
{
    echo "load-raw oracle/saves/flat.sav"
    echo "dump-builder-state $GOLD/c6_ind_cargo_initial.builder"
    step before
    echo "industry-ticks 10000"
    step ticks
    echo "tile-loop 10268"
    step drain1
    echo "tile-loop 10268"
    echo "tile-loop 10268"
    echo "tile-loop 10268"
    step drain4
    echo "set-economy-fluct -5"
    echo "dump-builder-state $GOLD/c6_ind_cargo_recess.builder"
    echo "tile-loop 8597"
    step recess1
    echo "tile-loop 8597"
    step recess2
    echo "set-economy-fluct 100"
    echo "dump-builder-state $GOLD/c6_ind_cargo_normal.builder"
    echo "tile-loop 10020"
    step normal
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_cargo.log" 2>&1
echo "generated C6 industry cargo goldens in $GOLD"

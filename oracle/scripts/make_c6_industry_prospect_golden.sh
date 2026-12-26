#!/bin/sh
# Generate C6 deity-prospect CmdBuildIndustry (fund=false) goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_prospect.txt"
step() {
    tag=$1
    echo "dump-c4-settings $GOLD/c6_ind_prospect_${tag}.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_prospect_${tag}.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_prospect_${tag}.txt"
}
{
    echo "load-raw oracle/saves/flat.sav"
    step before
    echo "record $GOLD/c6_ind_prospect.record oracle/saves/flat.sav"
    echo "cmd build-industry-post 0 0 0 0 12345 0"
    step p1
    echo "cmd build-industry-post 0 0 0 0 54321 0"
    step p2
    echo "cmd build-industry-post 0 1 1 0 777 0"
    step p3
    echo "record-end"
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_prospect.log" 2>&1
echo "generated C6 industry prospect goldens in $GOLD"

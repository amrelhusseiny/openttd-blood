#!/bin/sh
# Generate C6 non-deity CmdBuildIndustry goldens (normal build, prospect/raw
# setting transitions and raw-disabled rejection) on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_nondeity.txt"
step() {
    tag=$1
    echo "dump-c4-settings $GOLD/c6_ind_nondeity_${tag}.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_nondeity_${tag}.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_nondeity_${tag}.txt"
}
{
    echo "load-raw oracle/saves/flat.sav"
    echo "cmd money-cheat 10000000"
    echo "dump-command-state $GOLD/c6_ind_nondeity_before.cmdstate"
    step before
    echo "record $GOLD/c6_ind_nondeity.record oracle/saves/flat.sav"
    echo "set-raw-industry-construction 1"
    echo "cmd build-industry-company-post 2193 0 0 0 12345 0 0"
    step n1
    echo "set-raw-industry-construction 2"
    echo "cmd build-industry-company-post 0 0 0 0 100 0 0"
    step n2
    echo "cmd build-industry-company-post 0 0 0 0 101 0 0"
    step n3
    echo "cmd build-industry-company-post 0 0 0 0 102 0 0"
    step n4
    echo "cmd build-industry-company-post 0 0 0 0 103 0 0"
    step n5
    echo "cmd build-industry-company-post 0 0 0 0 104 0 0"
    step n6
    echo "set-raw-industry-construction 0"
    echo "cmd build-industry-company-post 2193 0 0 0 12345 0 0"
    step n7
    echo "dump-command-state $GOLD/c6_ind_nondeity_after.cmdstate"
    echo "record-end"
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_nondeity.log" 2>&1
echo "generated C6 industry non-deity goldens in $GOLD"

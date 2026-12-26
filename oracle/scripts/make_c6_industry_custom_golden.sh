#!/bin/sh
# Generate C6 GenerateIndustries custom-count goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_custom.txt"
{
    echo "load-raw oracle/saves/flat.sav"
    echo "set-custom-industry-number 5"
    echo "set-industry-settings 1 6"
    echo "dump-c4-settings $GOLD/c6_ind_custom_before.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_custom_before.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_custom_before.txt"
    echo "dump-builder-state $GOLD/c6_ind_custom_before.builder"
    echo "generate-industries"
    echo "dump-c4-settings $GOLD/c6_ind_custom_after.c4settings"
    echo "dump-map-checksum $GOLD/c6_ind_custom_after.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_custom_after.txt"
    echo "dump-builder-state $GOLD/c6_ind_custom_after.builder"
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_custom.log" 2>&1
echo "generated C6 industry custom goldens in $GOLD"

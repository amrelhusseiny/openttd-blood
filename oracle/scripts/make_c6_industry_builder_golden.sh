#!/bin/sh
# Generate C6 normal-density IndustryBuildData/TryBuildNewIndustry goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_builder.txt"
{
    cat <<EOF2
load-raw oracle/saves/flat.sav
set-industry-settings 1 4
dump-c4-settings $GOLD/c6_ind_builder_initial.c4settings
dump-economy-state $GOLD/c6_ind_builder_initial.ecstate
dump-builder-state $GOLD/c6_ind_builder_initial.builder
dump-map-checksum $GOLD/c6_ind_builder_initial.mapchecksum
dump-industry-state $GOLD/c6_ind_builder_initial.txt
EOF2
    i=1
    while [ "$i" -le 550 ]; do
        echo "industry-month"
        i=$((i + 1))
    done
    echo "dump-c4-settings $GOLD/c6_ind_builder_m550.c4settings"
    echo "dump-economy-state $GOLD/c6_ind_builder_m550.ecstate"
    echo "dump-builder-state $GOLD/c6_ind_builder_m550.builder"
    echo "dump-map-checksum $GOLD/c6_ind_builder_m550.mapchecksum"
    echo "dump-industry-state $GOLD/c6_ind_builder_m550.txt"
    for spec in "20000:d20000" "30000:d50000" "50000:d100000"; do
        n=${spec%%:*}; tag=${spec##*:}
        echo "industry-day $n"
        echo "dump-c4-settings $GOLD/c6_ind_builder_${tag}.c4settings"
        echo "dump-economy-state $GOLD/c6_ind_builder_${tag}.ecstate"
        echo "dump-builder-state $GOLD/c6_ind_builder_${tag}.builder"
        echo "dump-map-checksum $GOLD/c6_ind_builder_${tag}.mapchecksum"
        echo "dump-industry-state $GOLD/c6_ind_builder_${tag}.txt"
    done
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_builder.log" 2>&1
echo "generated C6 industry builder goldens in $GOLD"

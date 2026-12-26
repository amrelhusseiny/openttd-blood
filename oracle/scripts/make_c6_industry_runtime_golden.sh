#!/bin/sh
# Generate C6 industry tick-production/history/monthly-change goldens.
# Covers toyland, tropic, flat and arctic saves (tick production, farm-field
# special effect where applicable, map checksum and 84 monthly updates).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"

days_in_month() {
    y=$1; m=$2
    case "$m" in
        2) if [ $((y % 4)) -eq 0 ] && { [ $((y % 100)) -ne 0 ] || [ $((y % 400)) -eq 0 ]; }; then
               echo 29
           else
               echo 28
           fi ;;
        4|6|9|11) echo 30 ;;
        *) echo 31 ;;
    esac
}

for name in toyland tropic flat arctic; do
    SCRIPT="$TMP/c6_ind_runtime_${name}.txt"
    {
        cat <<EOF2
load-raw oracle/saves/${name}.sav
dump-c4-settings $GOLD/c6_ind_runtime_${name}_before.c4settings
dump-map-checksum $GOLD/c6_ind_runtime_${name}_initial.mapchecksum
dump-industry-state $GOLD/c6_ind_runtime_${name}_initial.txt
industry-ticks 10000
dump-c4-settings $GOLD/c6_ind_runtime_${name}_ticks.c4settings
dump-map-checksum $GOLD/c6_ind_runtime_${name}_ticks.mapchecksum
dump-industry-state $GOLD/c6_ind_runtime_${name}_ticks.txt
EOF2
        year=1950; month=1; date=712223
        i=1
        while [ "$i" -le 84 ]; do
            days=$(days_in_month "$year" "$month")
            date=$((date + days))
            month=$((month + 1))
            if [ "$month" -gt 12 ]; then month=1; year=$((year + 1)); fi
            echo "set-economy-date $date 0 $days"
            echo "industry-month"
            echo "dump-c4-settings $GOLD/c6_ind_runtime_${name}_g${i}.c4settings"
            case "$i" in
                1|3|12|24|36|48|84)
                    echo "dump-industry-state $GOLD/c6_ind_runtime_${name}_g${i}.txt" ;;
            esac
            i=$((i + 1))
        done
    } > "$SCRIPT"
    env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
        "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/${name}.sav" > "$TMP/c6_ind_runtime_${name}.log" 2>&1
done
echo "generated C6 industry runtime goldens in $GOLD"

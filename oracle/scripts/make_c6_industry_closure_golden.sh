#!/bin/sh
# Generate C6 temperate industry closure golden (first smooth-economy closure
# occurs at month 186 in this corpus save).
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

name=temperate
prefix="$GOLD/c6_ind_closure_${name}"
SCRIPT="$TMP/c6_ind_closure_${name}.txt"
{
    cat <<EOF2
load-raw oracle/saves/${name}.sav
dump-c4-settings ${prefix}_before.c4settings
dump-map-checksum ${prefix}_initial.mapchecksum
dump-industry-state ${prefix}_initial.txt
EOF2
    year=1950; month=1; date=712223
    i=1
    while [ "$i" -le 360 ]; do
        days=$(days_in_month "$year" "$month")
        date=$((date + days))
        month=$((month + 1))
        if [ "$month" -gt 12 ]; then month=1; year=$((year + 1)); fi
        echo "set-economy-date $date 0 $days"
        echo "industry-month"
        case "$i" in
            1|3|12|24|36|48|84|120|180|185|186|187|192|240|300|360)
                echo "dump-c4-settings ${prefix}_g${i}.c4settings"
                echo "dump-map-checksum ${prefix}_g${i}.mapchecksum"
                echo "dump-industry-state ${prefix}_g${i}.txt" ;;
        esac
        i=$((i + 1))
    done
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/${name}.sav" > "$TMP/c6_ind_closure_${name}.log" 2>&1
echo "generated C6 industry closure goldens in $GOLD"

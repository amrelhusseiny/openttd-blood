#!/bin/sh
# Generate C6 original-economy daily industry change goldens on toyland.sav.
# Sets economy Original and industry_density FundedOnly so the daily callback
# exercises ChangeIndustryProduction(false) without requiring industry placement.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_daily.txt"
{
    cat <<EOF2
load-raw oracle/saves/toyland.sav
set-industry-settings 0 0
dump-c4-settings $GOLD/c6_ind_daily_before.c4settings
dump-economy-state $GOLD/c6_ind_daily_initial.ecstate
dump-industry-state $GOLD/c6_ind_daily_initial.txt
EOF2
    for spec in "50:d50" "150:d200" "800:d1000" "1500:d2500" "2500:d5000"; do
        n=${spec%%:*}; tag=${spec##*:}
        echo "industry-day $n"
        echo "dump-c4-settings $GOLD/c6_ind_daily_${tag}.c4settings"
        echo "dump-economy-state $GOLD/c6_ind_daily_${tag}.ecstate"
        echo "dump-industry-state $GOLD/c6_ind_daily_${tag}.txt"
    done
} > "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/toyland.sav" > "$TMP/c6_ind_daily.log" 2>&1
echo "generated C6 industry daily goldens in $GOLD"

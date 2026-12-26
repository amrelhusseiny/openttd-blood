#!/bin/sh
# Generate C6 industry detailed-state goldens for all corpus saves.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
for name in temperate arctic tropic toyland steep town_industry flat rail road ship aircraft; do
    SCRIPT="$TMP/c6_ind_${name}.txt"
    cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/${name}.sav
dump-industry-state $GOLD/c6_industries_${name}.txt
EOF2
    env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
        "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/${name}.sav" > "$TMP/c6_ind_${name}.log" 2>&1
done
echo "generated C6 industry goldens in $GOLD"

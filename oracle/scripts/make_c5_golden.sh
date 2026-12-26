#!/bin/sh
# Generate OTTD-TOWNSTATE 1 goldens for every corpus save (C5 load parity).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"
for name in temperate arctic tropic toyland steep town_industry flat rail road ship aircraft; do
    SCRIPT="$TMP/c5_towns_${name}.txt"
    cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/${name}.sav
dump-town-state $GOLD/c5_towns_${name}.txt
EOF2
    env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
        timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/${name}.sav" \
        > "$TMP/c5_towns_${name}.log" 2>&1
done
echo "generated C5 town state goldens in $GOLD"

#!/bin/sh
# Generate 30-day and 1-year (365-day) state dumps + hashes for every A4 corpus save.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
SAVES="$ROOT/oracle/saves"
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"

for name in temperate arctic tropic toyland steep town_industry flat rail road ship aircraft; do
    script="$TMP/gold_${name}.txt"
    cat > "$script" <<EOF
run-days 30
dump-state $GOLD/${name}_30d.state
dump-hash $GOLD/${name}_30d.hash
run-days 335
dump-state $GOLD/${name}_1y.state
dump-hash $GOLD/${name}_1y.hash
EOF
    env OTTD_ORACLE_SCRIPT="$script" OTTD_ORACLE_RES=640x480 \
        timeout 300 "$ROOT/oracle/run.sh" -g "$SAVES/${name}.sav" \
        > "$TMP/gold_${name}.log" 2>&1
    printf '%s 30d=%s 1y=%s\n' "$name" \
        "$(cat "$GOLD/${name}_30d.hash")" "$(cat "$GOLD/${name}_1y.hash")"
done

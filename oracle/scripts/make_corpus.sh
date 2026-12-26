#!/bin/sh
# Generate the base A4 corpus saves deterministically from pinned globe configs.
# Requires oracle/build/openttd and oracle/run.sh.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
SAVES="$ROOT/oracle/saves"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$SAVES" "$TMP"
SEED=${ORACLE_SEED:-12345}

gen() {
    name=$1 cfg=$2
    script="$TMP/gen_${name}.txt"
    cat > "$script" <<EOF
dump-map $SAVES/${name}.map
dump-state $SAVES/${name}.state
save $SAVES/${name}.sav
EOF
    OTTD_ORACLE_SCRIPT="$script" OTTD_ORACLE_RES=640x480 \
        timeout 180 "$ROOT/oracle/run.sh" -c "$ROOT/oracle/configs/$cfg" -G "$SEED" -g \
        > "$TMP/gen_${name}.log" 2>&1
}

for pair in temperate:temperate.cfg arctic:arctic.cfg tropic:tropic.cfg toyland:toyland.cfg \
            steep:steep.cfg town_industry:town_industry.cfg flat:flat.cfg; do
    name=${pair%%:*}
    cfg=${pair##*:}
    gen "$name" "$cfg"
done
echo "generated base corpus in $SAVES"

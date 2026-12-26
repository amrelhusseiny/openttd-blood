#!/bin/sh
# Generate C5 town command goldens (CmdTownCargoGoal/CmdTownGrowthRate) on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c5_towncmd.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c5_towncmd_before.c4settings
dump-map $GOLD/c5_towncmd_before.map
dump-town-state $GOLD/c5_towncmd_before.townstate
record $GOLD/c5_towncmd.record oracle/saves/flat.sav
cmd town-cargo-goal-post 0 3 50 0
cmd town-cargo-goal-post 0 3 0 0
cmd town-cargo-goal-post 0 6 0 0
cmd town-cargo-goal-post 999 0 0 0
cmd town-cargo-goal-post 0 5 1 0
cmd town-growth-rate-post 0 100 0
cmd town-growth-rate-post 0 65535 0
cmd town-growth-rate-post 0 0 0
cmd town-growth-rate-post 999 10 0
dump-map $GOLD/c5_towncmd_after.map
dump-town-state $GOLD/c5_towncmd_after.townstate
dump-c4-settings $GOLD/c5_towncmd_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" \
    > "$TMP/c5_towncmd.log" 2>&1
echo "generated C5 town command golden in $GOLD"

#!/bin/sh
# Generate C6 industry deity command goldens (flags/exclusivity/production) on toyland.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_cmd.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/toyland.sav
dump-c4-settings $GOLD/c6_ind_cmd_before.c4settings
dump-industry-state $GOLD/c6_ind_cmd_before.txt
record $GOLD/c6_ind_cmd.record oracle/saves/toyland.sav
cmd industry-set-flags-post 0 0 0
cmd industry-set-flags-post 0 5 0
cmd industry-set-flags-post 0 15 0
cmd industry-set-flags-post 0 16 0
cmd industry-set-flags-post 0 255 0
cmd industry-set-flags-post 11 0 0
cmd industry-set-flags-post 999 0 0
cmd industry-set-flags-post 0 5 0
dump-industry-state $GOLD/c6_ind_cmd_flags.txt
cmd industry-set-exclusivity-post 0 0 0 0
cmd industry-set-exclusivity-post 0 0 1 0
cmd industry-set-exclusivity-post 0 16 0 0
cmd industry-set-exclusivity-post 0 16 1 0
cmd industry-set-exclusivity-post 0 18 0 0
cmd industry-set-exclusivity-post 0 18 1 0
cmd industry-set-exclusivity-post 0 255 0 0
cmd industry-set-exclusivity-post 0 255 1 0
cmd industry-set-exclusivity-post 0 1 0 0
cmd industry-set-exclusivity-post 0 14 0 0
cmd industry-set-exclusivity-post 11 0 0 0
cmd industry-set-exclusivity-post 0 0 0 0
cmd industry-set-exclusivity-post 0 16 1 0
dump-industry-state $GOLD/c6_ind_cmd_excl.txt
cmd industry-set-production-post 0 4 0 0
cmd industry-set-production-post 0 128 1 0
cmd industry-set-production-post 0 16 0 0
cmd industry-set-production-post 0 3 0 0
cmd industry-set-production-post 0 129 0 0
cmd industry-set-production-post 0 0 0 0
cmd industry-set-production-post 0 255 0 0
cmd industry-set-production-post 11 16 0 0
cmd industry-set-production-post 1 32 1 0
dump-industry-state $GOLD/c6_ind_cmd_prod.txt
dump-c4-settings $GOLD/c6_ind_cmd_after.c4settings
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/toyland.sav" > "$TMP/c6_ind_cmd.log" 2>&1
echo "generated C6 industry command goldens in $GOLD"

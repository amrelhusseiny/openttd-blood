#!/bin/sh
# Generate C6 industry construction goldens on flat.sav (deity fund path).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_build.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c6_ind_build_before.c4settings
dump-map-checksum $GOLD/c6_ind_build_before.mapchecksum
dump-industry-state $GOLD/c6_ind_build_before.txt
record $GOLD/c6_ind_build.record oracle/saves/flat.sav
cmd build-industry-post 2193 37 0 1 12345 0
cmd build-industry-post 2193 26 0 1 12345 0
cmd build-industry-post 2193 0 4 1 12345 0
cmd build-industry-post 129 0 0 1 12345 0
cmd build-industry-post 2193 0 0 1 12345 0
dump-c4-settings $GOLD/c6_ind_build_after_build.c4settings
dump-map-checksum $GOLD/c6_ind_build_after_build.mapchecksum
dump-industry-state $GOLD/c6_ind_build_after_build.txt
cmd build-industry-post 2193 0 0 1 12345 0
cmd build-industry-post 2200 0 1 1 54321 0
cmd build-industry-post 2200 0 1 1 54321 0
dump-c4-settings $GOLD/c6_ind_build_after.c4settings
dump-map-checksum $GOLD/c6_ind_build_after.mapchecksum
dump-industry-state $GOLD/c6_ind_build_after.txt
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c6_ind_build.log" 2>&1
echo "generated C6 industry build goldens in $GOLD"

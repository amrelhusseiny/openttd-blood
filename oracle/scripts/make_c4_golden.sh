#!/bin/sh
# Generate C4 landscape/terraform/tree/water golden evidence from flat.sav:
# OTTD-C4SETTINGS snapshots, before/after OTTD-MAP dumps and OTTD-RECORD log.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"

SCRIPT="$TMP/c4.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c4_before.c4settings
dump-map $GOLD/c4_before.map
record $GOLD/c4.record oracle/saves/flat.sav
cmd clear $(( 20 * 128 + 103 ))
cmd clear $(( 21 * 128 + 103 ))
cmd terraform-post $(( 20 * 128 + 104 )) 8 1
cmd terraform-post $(( 20 * 128 + 105 )) 1 0
cmd level-post $(( 21 * 128 + 105 )) $(( 19 * 128 + 103 )) 0 2
cmd level-post $(( 21 * 128 + 105 )) $(( 19 * 128 + 103 )) 0 1
cmd level-post $(( 20 * 128 + 104 )) $(( 21 * 128 + 103 )) 0 0
cmd clear-area-post $(( 21 * 128 + 105 )) $(( 20 * 128 + 103 )) 0
cmd level-post $(( 20 * 128 + 105 )) $(( 20 * 128 + 104 )) 0 99
cmd plant-tree $(( 24 * 128 + 89 )) $(( 24 * 128 + 89 )) 5 0
cmd plant-tree $(( 24 * 128 + 88 )) $(( 24 * 128 + 88 )) 255 0
cmd plant-tree $(( 24 * 128 + 89 )) $(( 24 * 128 + 89 )) 6 0
cmd clear $(( 24 * 128 + 89 ))
cmd clear 1632
cmd clear 1720
cmd clear 1576
cmd clear 7839
cmd build-canal-post $(( 25 * 128 + 90 )) $(( 25 * 128 + 90 )) 1 0
cmd build-canal-post $(( 25 * 128 + 90 )) $(( 25 * 128 + 90 )) 1 0
cmd build-canal-post $(( 29 * 128 + 91 )) $(( 29 * 128 + 90 )) 1 0
cmd clear $(( 29 * 128 + 90 ))
cmd clear 258
cmd terraform-post $(( 26 * 128 + 93 )) 8 1
cmd terraform-post $(( 26 * 128 + 94 )) 8 1
cmd terraform-post $(( 27 * 128 + 93 )) 8 1
cmd terraform-post $(( 27 * 128 + 94 )) 8 1
cmd build-lock-post $(( 26 * 128 + 92 ))
cmd clear $(( 26 * 128 + 92 ))
dump-map $GOLD/c4_after.map
dump-c4-settings $GOLD/c4_after.c4settings
record-end
EOF2

env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" \
    > "$TMP/c4.log" 2>&1
echo "generated C4 goldens in $GOLD"

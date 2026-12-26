#!/bin/sh
# Generate C6 industry text command goldens (encoded strings) on toyland.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c6_ind_text.txt"

# EncodedString raw bytes (UTF-8 form):
#   ee8081 = SCC_ENCODED_INTERNAL, ee8082 = SCC_ENCODED_NUMERIC,
#   ee8083 = SCC_ENCODED_STRING, 1e = SCC_RECORD_SEPARATOR.
RAW_HELLO="ee8081383833661eee808350696e652056616c6c657920436f2d6f70"
RAW_UTF8="ee8081383833661eee8083436166c3a920e2809420c389746f696c65"
RAW_MULTI="ee8081383833661eee808350696e652056616c6c657920436f2d6f701eee808232611eee808369676e6f726564"
RAW_NOTHING="ee8081383833631eee808233"
RAW_BIG="ee8081383834301eee80834772616e642054657874"
RAW_PLAIN="6c69746572616c2074657874"
RAW_EMPTY_DECODED="ee8081383833661eee8083"

cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/toyland.sav
dump-c4-settings $GOLD/c6_ind_text_before.c4settings
dump-map-checksum $GOLD/c6_ind_text_before.mapchecksum
dump-industry-state $GOLD/c6_ind_text_before.txt
record $GOLD/c6_ind_text.record oracle/saves/toyland.sav
cmd industry-set-text-post 0 $RAW_HELLO 0
cmd industry-set-text-post 1 $RAW_UTF8 0
cmd industry-set-text-post 2 $RAW_MULTI 0
cmd industry-set-text-post 3 $RAW_NOTHING 0
cmd industry-set-text-post 4 $RAW_BIG 0
cmd industry-set-text-post 5 $RAW_PLAIN 0
dump-industry-state $GOLD/c6_ind_text_set.txt
cmd industry-set-text-post 6 - 0
cmd industry-set-text-post 11 $RAW_HELLO 0
dump-industry-state $GOLD/c6_ind_text_invalid.txt
cmd industry-set-text-post 0 $RAW_EMPTY_DECODED 0
cmd industry-set-text-post 1 - 0
dump-industry-state $GOLD/c6_ind_text_final.txt
dump-c4-settings $GOLD/c6_ind_text_after.c4settings
dump-map-checksum $GOLD/c6_ind_text_after.mapchecksum
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/toyland.sav" > "$TMP/c6_ind_text.log" 2>&1
echo "generated C6 industry text goldens in $GOLD"

#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_build_refit.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_build_refit_before.cmdstate
dump-c4-settings $GOLD/c8_rv_build_refit_before.c4settings
dump-map-checksum $GOLD/c8_rv_build_refit_before.mapchecksum
record $GOLD/c8_rv_build_refit.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1496 0 0
cmd build-road 1495 10 0 0 65535
cmd build-vehicle-post 1496 116 2 255
dump-command-state $GOLD/c8_rv_build_refit_end.cmdstate
dump-c4-settings $GOLD/c8_rv_build_refit_end.c4settings
dump-map-checksum $GOLD/c8_rv_build_refit_end.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_build_refit_end.vehicles
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_build_refit.log" 2>&1
echo "generated C8 build refit goldens in $GOLD"

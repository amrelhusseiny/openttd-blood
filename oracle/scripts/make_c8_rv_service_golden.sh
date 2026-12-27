#!/bin/sh
# Generate C8 road vehicle service interval golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_service.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_service_before.cmdstate
dump-c4-settings $GOLD/c8_rv_service_before.c4settings
dump-map-checksum $GOLD/c8_rv_service_before.mapchecksum
record $GOLD/c8_rv_service.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-vehicle-post 1492 116 0 255
cmd change-service-interval-post 4 200 1 0
cmd change-service-interval-post 4 0 0 1
dump-map $GOLD/c8_rv_service_after.map
dump-c4-settings $GOLD/c8_rv_service_after.c4settings
dump-map-checksum $GOLD/c8_rv_service_after.mapchecksum
dump-command-state $GOLD/c8_rv_service_after.cmdstate
dump-vehicle-detail $GOLD/c8_rv_service_after.vehicles
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_service.log" 2>&1
echo "generated C8 road vehicle service interval goldens in $GOLD"

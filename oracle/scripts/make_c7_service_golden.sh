#!/bin/sh
# Generate C7 change service interval golden on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_service.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_service_before.cmdstate
dump-c4-settings $GOLD/c7_service_before.c4settings
dump-map-checksum $GOLD/c7_service_before.mapchecksum
dump-vehicle-detail $GOLD/c7_service_before.vehicles
record $GOLD/c7_service.record oracle/saves/flat.sav
cmd build-rail-depot 1492 0 0
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1492 27 0 255
cmd change-service-interval-post 4 200 1 0
cmd change-service-interval-post 4 50 1 1
cmd change-service-interval-post 4 10 1 0
cmd change-service-interval-post 4 900 1 1
cmd change-service-interval-post 4 5 1 1
cmd change-service-interval-post 4 90 1 1
cmd change-service-interval-post 4 0 0 1
cmd change-service-interval-post 5 400 1 0
cmd change-service-interval-post 6 150 1 0
cmd change-service-interval-post 9999 150 0 0
dump-c4-settings $GOLD/c7_service_after.c4settings
dump-map-checksum $GOLD/c7_service_after.mapchecksum
dump-command-state $GOLD/c7_service_after.cmdstate
dump-vehicle-detail $GOLD/c7_service_after.vehicles
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_service.log" 2>&1
echo "generated C7 service goldens in $GOLD"

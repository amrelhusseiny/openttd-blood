#!/bin/sh
# Generate C7 PBS convert-rail reservation reroute golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_pbs_convert.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
cmd set-company-avail-railtypes 0 15
dump-command-state $GOLD/c7_pbs_convert_before.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_before.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_before.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_before.vehicles
dump-vehicle-cache $GOLD/c7_pbs_convert_before.cache
dump-train-motion $GOLD/c7_pbs_convert_before.motion
record $GOLD/c7_pbs_convert.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-signal 1490 0 4 0 0 0 0 0 0 0 0 0
cmd build-signal 1488 0 4 1 0 0 0 0 0 0 0 0
dump-map $GOLD/c7_pbs_convert_build.map
dump-command-state $GOLD/c7_pbs_convert_build.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_build.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_build.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_build.vehicles
dump-vehicle-cache $GOLD/c7_pbs_convert_build.cache
dump-train-motion $GOLD/c7_pbs_convert_build.motion
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c7_pbs_convert_0.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_0.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_0.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_0.vehicles
dump-train-motion $GOLD/c7_pbs_convert_0.motion
dump-map $GOLD/c7_pbs_convert_0.map
dump-vehicle-cache $GOLD/c7_pbs_convert_0.cache
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_convert_50.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_50.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_50.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_50.vehicles
dump-train-motion $GOLD/c7_pbs_convert_50.motion
dump-map $GOLD/c7_pbs_convert_50.map
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_convert_100.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_100.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_100.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_100.vehicles
dump-train-motion $GOLD/c7_pbs_convert_100.motion
dump-map $GOLD/c7_pbs_convert_100.map
dump-vehicle-cache $GOLD/c7_pbs_convert_100.cache
cmd convert-rail 1489 1489 2 0
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_convert_150.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_150.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_150.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_150.vehicles
dump-train-motion $GOLD/c7_pbs_convert_150.motion
dump-map $GOLD/c7_pbs_convert_150.map
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_convert_200.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_200.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_200.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_200.vehicles
dump-train-motion $GOLD/c7_pbs_convert_200.motion
dump-map $GOLD/c7_pbs_convert_200.map
dump-vehicle-cache $GOLD/c7_pbs_convert_200.cache
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_convert_250.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_250.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_250.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_250.vehicles
dump-train-motion $GOLD/c7_pbs_convert_250.motion
dump-map $GOLD/c7_pbs_convert_250.map
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_convert_300.cmdstate
dump-c4-settings $GOLD/c7_pbs_convert_300.c4settings
dump-map-checksum $GOLD/c7_pbs_convert_300.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_convert_300.vehicles
dump-train-motion $GOLD/c7_pbs_convert_300.motion
dump-map $GOLD/c7_pbs_convert_300.map
dump-vehicle-cache $GOLD/c7_pbs_convert_300.cache
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_pbs_convert.log" 2>&1
echo "generated C7 PBS convert-rail goldens in $GOLD"

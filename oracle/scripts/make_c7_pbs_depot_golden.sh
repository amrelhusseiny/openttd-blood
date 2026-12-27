#!/bin/sh
# Generate C7 PBS depot edit golden (rotation and removal signal-buffer hooks).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_pbs_depot.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_pbs_depot_before.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_before.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_before.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_before.vehicles
dump-vehicle-cache $GOLD/c7_pbs_depot_before.cache
dump-train-motion $GOLD/c7_pbs_depot_before.motion
record $GOLD/c7_pbs_depot.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-rail-depot 1492 0 0
cmd build-rail-long 1472 1491 0 0 0 0
cmd build-signal 1490 0 4 0 0 0 0 0 0 0 0 0
cmd build-signal 1488 0 4 1 0 0 0 0 0 0 0 0
dump-map $GOLD/c7_pbs_depot_build.map
dump-command-state $GOLD/c7_pbs_depot_build.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_build.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_build.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_build.vehicles
dump-vehicle-cache $GOLD/c7_pbs_depot_build.cache
dump-train-motion $GOLD/c7_pbs_depot_build.motion
cmd build-vehicle-post 1492 0 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c7_pbs_depot_0.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_0.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_0.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_0.vehicles
dump-train-motion $GOLD/c7_pbs_depot_0.motion
dump-map $GOLD/c7_pbs_depot_0.map
dump-vehicle-cache $GOLD/c7_pbs_depot_0.cache
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_depot_50.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_50.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_50.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_50.vehicles
dump-train-motion $GOLD/c7_pbs_depot_50.motion
dump-map $GOLD/c7_pbs_depot_50.map
cmd build-rail-depot 1492 0 1
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_depot_100.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_100.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_100.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_100.vehicles
dump-train-motion $GOLD/c7_pbs_depot_100.motion
dump-map $GOLD/c7_pbs_depot_100.map
dump-vehicle-cache $GOLD/c7_pbs_depot_100.cache
cmd build-rail-depot 1492 0 1
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_depot_150.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_150.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_150.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_150.vehicles
dump-train-motion $GOLD/c7_pbs_depot_150.motion
dump-map $GOLD/c7_pbs_depot_150.map
cmd clear 1492
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_depot_200.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_200.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_200.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_200.vehicles
dump-train-motion $GOLD/c7_pbs_depot_200.motion
dump-map $GOLD/c7_pbs_depot_200.map
dump-vehicle-cache $GOLD/c7_pbs_depot_200.cache
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_depot_250.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_250.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_250.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_250.vehicles
dump-train-motion $GOLD/c7_pbs_depot_250.motion
dump-map $GOLD/c7_pbs_depot_250.map
vehicle-ticks 50
dump-command-state $GOLD/c7_pbs_depot_300.cmdstate
dump-c4-settings $GOLD/c7_pbs_depot_300.c4settings
dump-map-checksum $GOLD/c7_pbs_depot_300.mapchecksum
dump-vehicle-detail $GOLD/c7_pbs_depot_300.vehicles
dump-train-motion $GOLD/c7_pbs_depot_300.motion
dump-map $GOLD/c7_pbs_depot_300.map
dump-vehicle-cache $GOLD/c7_pbs_depot_300.cache
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_pbs_depot.log" 2>&1
echo "generated C7 PBS depot edit goldens in $GOLD"

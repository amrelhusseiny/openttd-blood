#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_crossing_wait.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_crossing_wait_before.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_before.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_before.mapchecksum
record $GOLD/c8_rv_crossing_wait.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-rail-depot 1492 0 2
cmd build-rail 1493 0 0 0
cmd build-rail 1494 0 0 0
cmd build-rail 1495 0 0 0
cmd build-road 1493 5 0 0 65535
cmd build-road-depot 1621 0 3
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1621 116 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c8_rv_crossing_wait_0.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_0.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_0.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_0.motion
dump-map $GOLD/c8_rv_crossing_wait_0.map
dump-vehicle-cache $GOLD/c8_rv_crossing_wait_0.cache
vehicle-ticks 80
dump-command-state $GOLD/c8_rv_crossing_wait_80.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_80.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_80.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_80.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_80.motion
dump-map $GOLD/c8_rv_crossing_wait_80.map
cmd start-stop-vehicle-post 4 1
vehicle-ticks 80
dump-command-state $GOLD/c8_rv_crossing_wait_160.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_160.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_160.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_160.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_160.motion
dump-map $GOLD/c8_rv_crossing_wait_160.map
cmd start-stop-vehicle-post 5 1
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_170.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_170.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_170.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_170.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_170.motion
dump-map $GOLD/c8_rv_crossing_wait_170.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_180.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_180.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_180.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_180.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_180.motion
dump-map $GOLD/c8_rv_crossing_wait_180.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_190.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_190.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_190.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_190.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_190.motion
dump-map $GOLD/c8_rv_crossing_wait_190.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_200.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_200.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_200.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_200.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_200.motion
dump-map $GOLD/c8_rv_crossing_wait_200.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_210.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_210.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_210.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_210.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_210.motion
dump-map $GOLD/c8_rv_crossing_wait_210.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_220.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_220.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_220.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_220.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_220.motion
dump-map $GOLD/c8_rv_crossing_wait_220.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_230.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_230.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_230.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_230.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_230.motion
dump-map $GOLD/c8_rv_crossing_wait_230.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_240.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_240.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_240.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_240.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_240.motion
dump-map $GOLD/c8_rv_crossing_wait_240.map
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_crossing_wait_250.cmdstate
dump-c4-settings $GOLD/c8_rv_crossing_wait_250.c4settings
dump-map-checksum $GOLD/c8_rv_crossing_wait_250.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crossing_wait_250.vehicles
dump-train-motion $GOLD/c8_rv_crossing_wait_250.motion
dump-map $GOLD/c8_rv_crossing_wait_250.map
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_crossing_wait.log" 2>&1
echo "generated C8 road crossing wait goldens in $GOLD"

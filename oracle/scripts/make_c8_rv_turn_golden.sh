#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_turn.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_turn_before.cmdstate
dump-c4-settings $GOLD/c8_rv_turn_before.c4settings
dump-map-checksum $GOLD/c8_rv_turn_before.mapchecksum
record $GOLD/c8_rv_turn.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-road 1491 10 0 0 65535
cmd build-road 1490 10 0 0 65535
cmd build-road 1489 10 0 0 65535
cmd build-road 1488 10 0 0 65535
cmd build-vehicle-post 1492 116 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c8_rv_turn_0.cmdstate
dump-c4-settings $GOLD/c8_rv_turn_0.c4settings
dump-map-checksum $GOLD/c8_rv_turn_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_turn_0.vehicles
dump-train-motion $GOLD/c8_rv_turn_0.motion
dump-map $GOLD/c8_rv_turn_0.map
dump-vehicle-cache $GOLD/c8_rv_turn_0.cache
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_turn_100.cmdstate
dump-c4-settings $GOLD/c8_rv_turn_100.c4settings
dump-map-checksum $GOLD/c8_rv_turn_100.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_turn_100.vehicles
dump-train-motion $GOLD/c8_rv_turn_100.motion
dump-map $GOLD/c8_rv_turn_100.map
cmd turn-road-vehicle-post 4
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_turn_150.cmdstate
dump-c4-settings $GOLD/c8_rv_turn_150.c4settings
dump-map-checksum $GOLD/c8_rv_turn_150.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_turn_150.vehicles
dump-train-motion $GOLD/c8_rv_turn_150.motion
dump-map $GOLD/c8_rv_turn_150.map
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_turn_250.cmdstate
dump-c4-settings $GOLD/c8_rv_turn_250.c4settings
dump-map-checksum $GOLD/c8_rv_turn_250.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_turn_250.vehicles
dump-train-motion $GOLD/c8_rv_turn_250.motion
dump-map $GOLD/c8_rv_turn_250.map
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_turn_350.cmdstate
dump-c4-settings $GOLD/c8_rv_turn_350.c4settings
dump-map-checksum $GOLD/c8_rv_turn_350.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_turn_350.vehicles
dump-train-motion $GOLD/c8_rv_turn_350.motion
dump-map $GOLD/c8_rv_turn_350.map
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_turn.log" 2>&1
echo "generated C8 road stop/start goldens in $GOLD"

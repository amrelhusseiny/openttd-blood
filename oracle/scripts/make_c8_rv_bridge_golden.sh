#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_bridge.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_bridge_before.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_before.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_before.mapchecksum
record $GOLD/c8_rv_bridge.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-bridge 2612 2616 1 0 0 0
cmd build-road-depot 2620 0 0
cmd build-road 2619 10 0 0 65535
cmd build-road 2618 10 0 0 65535
cmd build-road 2617 10 0 0 65535
cmd build-road 2611 10 0 0 65535
cmd build-road 2610 10 0 0 65535
cmd build-road 2609 10 0 0 65535
cmd build-road 2608 10 0 0 65535
cmd build-vehicle-post 2620 116 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c8_rv_bridge_0.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_0.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_0.vehicles
dump-train-motion $GOLD/c8_rv_bridge_0.motion
dump-map $GOLD/c8_rv_bridge_0.map
dump-vehicle-cache $GOLD/c8_rv_bridge_0.cache
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_100.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_100.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_100.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_100.vehicles
dump-train-motion $GOLD/c8_rv_bridge_100.motion
dump-map $GOLD/c8_rv_bridge_100.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_200.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_200.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_200.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_200.vehicles
dump-train-motion $GOLD/c8_rv_bridge_200.motion
dump-map $GOLD/c8_rv_bridge_200.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_300.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_300.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_300.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_300.vehicles
dump-train-motion $GOLD/c8_rv_bridge_300.motion
dump-map $GOLD/c8_rv_bridge_300.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_400.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_400.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_400.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_400.vehicles
dump-train-motion $GOLD/c8_rv_bridge_400.motion
dump-map $GOLD/c8_rv_bridge_400.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_500.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_500.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_500.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_500.vehicles
dump-train-motion $GOLD/c8_rv_bridge_500.motion
dump-map $GOLD/c8_rv_bridge_500.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_600.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_600.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_600.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_600.vehicles
dump-train-motion $GOLD/c8_rv_bridge_600.motion
dump-map $GOLD/c8_rv_bridge_600.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_700.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_700.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_700.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_700.vehicles
dump-train-motion $GOLD/c8_rv_bridge_700.motion
dump-map $GOLD/c8_rv_bridge_700.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_bridge_800.cmdstate
dump-c4-settings $GOLD/c8_rv_bridge_800.c4settings
dump-map-checksum $GOLD/c8_rv_bridge_800.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_bridge_800.vehicles
dump-train-motion $GOLD/c8_rv_bridge_800.motion
dump-map $GOLD/c8_rv_bridge_800.map
EOF3
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_bridge.log" 2>&1
echo "generated C8 road bridge goldens in $GOLD"

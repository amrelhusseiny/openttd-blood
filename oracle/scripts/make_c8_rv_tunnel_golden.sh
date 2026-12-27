#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_tunnel.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_tunnel_before.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_before.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_before.mapchecksum
record $GOLD/c8_rv_tunnel.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-tunnel 4134 1 0 0
cmd build-road-depot 4132 0 2
cmd build-road 4133 10 0 0 65535
cmd build-road 4141 10 0 0 65535
cmd build-road 4142 10 0 0 65535
cmd build-road 4143 10 0 0 65535
cmd build-vehicle-post 4132 116 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c8_rv_tunnel_0.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_0.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_0.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_0.motion
dump-map $GOLD/c8_rv_tunnel_0.map
dump-vehicle-cache $GOLD/c8_rv_tunnel_0.cache
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_50.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_50.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_50.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_50.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_50.motion
dump-map $GOLD/c8_rv_tunnel_50.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_100.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_100.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_100.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_100.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_100.motion
dump-map $GOLD/c8_rv_tunnel_100.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_150.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_150.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_150.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_150.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_150.motion
dump-map $GOLD/c8_rv_tunnel_150.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_200.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_200.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_200.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_200.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_200.motion
dump-map $GOLD/c8_rv_tunnel_200.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_250.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_250.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_250.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_250.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_250.motion
dump-map $GOLD/c8_rv_tunnel_250.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_300.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_300.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_300.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_300.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_300.motion
dump-map $GOLD/c8_rv_tunnel_300.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_350.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_350.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_350.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_350.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_350.motion
dump-map $GOLD/c8_rv_tunnel_350.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_400.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_400.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_400.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_400.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_400.motion
dump-map $GOLD/c8_rv_tunnel_400.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_450.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_450.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_450.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_450.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_450.motion
dump-map $GOLD/c8_rv_tunnel_450.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_500.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_500.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_500.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_500.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_500.motion
dump-map $GOLD/c8_rv_tunnel_500.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_550.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_550.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_550.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_550.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_550.motion
dump-map $GOLD/c8_rv_tunnel_550.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_tunnel_600.cmdstate
dump-c4-settings $GOLD/c8_rv_tunnel_600.c4settings
dump-map-checksum $GOLD/c8_rv_tunnel_600.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_tunnel_600.vehicles
dump-train-motion $GOLD/c8_rv_tunnel_600.motion
dump-map $GOLD/c8_rv_tunnel_600.map
EOF3
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_tunnel.log" 2>&1
echo "generated C8 road tunnel goldens in $GOLD"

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
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_tunnel.log" 2>&1
echo "generated C8 road tunnel goldens in $GOLD"

#!/bin/sh
# Generate C7 rail bridge/tunnel build/convert/clear goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_tunnel_bridge.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
cmd set-company-avail-railtypes 0 15
dump-command-state $GOLD/c7_rail_tunnel_bridge_before.cmdstate
dump-c4-settings $GOLD/c7_rail_tunnel_bridge_before.c4settings
dump-map-checksum $GOLD/c7_rail_tunnel_bridge_before.mapchecksum
record $GOLD/c7_rail_tunnel_bridge.record oracle/saves/flat.sav
cmd build-bridge 2408 2404 0 0 0 63
cmd convert-rail 2408 2404 1 0
cmd clear 2404
cmd build-bridge 2408 2404 0 0 0 63
cmd build-tunnel 14132 0 0 63
cmd convert-rail 14132 14132 1 0
cmd clear 14132
cmd build-tunnel 2500 0 0 63
cmd build-bridge 2408 2405 0 0 0 63
cmd build-bridge 2408 2404 0 99 0 63
cmd build-bridge 2408 2404 0 13 0 63
cmd build-tunnel 14132 0 99 63
dump-c4-settings $GOLD/c7_rail_tunnel_bridge_after.c4settings
dump-map-checksum $GOLD/c7_rail_tunnel_bridge_after.mapchecksum
dump-command-state $GOLD/c7_rail_tunnel_bridge_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_tunnel_bridge.log" 2>&1
echo "generated C7 rail tunnel/bridge goldens in $GOLD"

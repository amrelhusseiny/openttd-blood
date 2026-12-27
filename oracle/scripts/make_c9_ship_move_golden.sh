#!/bin/sh
# C9 open-water ship movement golden (no destination, ShipController subset).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_move.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_move_before.cmdstate
dump-c4-settings $GOLD/c9_ship_move_before.c4settings
dump-map-checksum $GOLD/c9_ship_move_before.mapchecksum
record $GOLD/c9_ship_move.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 276 5 1
dump-vehicle-detail $GOLD/c9_ship_move_0.vehicles
dump-command-state $GOLD/c9_ship_move_0.cmdstate
dump-map-checksum $GOLD/c9_ship_move_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_move_0.c4settings
vehicle-ticks 20
dump-vehicle-detail $GOLD/c9_ship_move_20.vehicles
dump-command-state $GOLD/c9_ship_move_20.cmdstate
dump-map-checksum $GOLD/c9_ship_move_20.mapchecksum
dump-c4-settings $GOLD/c9_ship_move_20.c4settings
vehicle-ticks 20
dump-vehicle-detail $GOLD/c9_ship_move_40.vehicles
dump-command-state $GOLD/c9_ship_move_40.cmdstate
dump-map-checksum $GOLD/c9_ship_move_40.mapchecksum
dump-c4-settings $GOLD/c9_ship_move_40.c4settings
vehicle-ticks 20
dump-vehicle-detail $GOLD/c9_ship_move_60.vehicles
dump-command-state $GOLD/c9_ship_move_60.cmdstate
dump-map-checksum $GOLD/c9_ship_move_60.mapchecksum
dump-c4-settings $GOLD/c9_ship_move_60.c4settings
vehicle-ticks 20
dump-vehicle-detail $GOLD/c9_ship_move_80.vehicles
dump-command-state $GOLD/c9_ship_move_80.cmdstate
dump-map-checksum $GOLD/c9_ship_move_80.mapchecksum
dump-c4-settings $GOLD/c9_ship_move_80.c4settings
vehicle-ticks 20
dump-vehicle-detail $GOLD/c9_ship_move_100.vehicles
dump-command-state $GOLD/c9_ship_move_100.cmdstate
dump-map-checksum $GOLD/c9_ship_move_100.mapchecksum
dump-c4-settings $GOLD/c9_ship_move_100.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_move.log" 2>&1
echo "generated C9 ship move goldens in $GOLD"

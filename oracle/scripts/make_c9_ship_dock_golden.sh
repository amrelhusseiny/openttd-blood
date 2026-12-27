#!/bin/sh
# C9 ship dock build and station order/docking golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_dock.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_dock_before.cmdstate
dump-c4-settings $GOLD/c9_ship_dock_before.c4settings
dump-map-checksum $GOLD/c9_ship_dock_before.mapchecksum
record $GOLD/c9_ship_dock.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-dock 4886 65533 0
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 4888 5 1
cmd road-order-station 4 0 0
dump-vehicle-detail $GOLD/c9_ship_dock_0.vehicles
dump-command-state $GOLD/c9_ship_dock_0.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_0.c4settings
EOF3
for t in 50 100 150 200 300 500; do
  cat >> "$SCRIPT" <<EOF3
vehicle-ticks $t
dump-vehicle-detail $GOLD/c9_ship_dock_${t}.vehicles
dump-command-state $GOLD/c9_ship_dock_${t}.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_${t}.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_${t}.c4settings
EOF3
done
# Fix cumulative ticks: rewrite script with deltas below.
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_dock_before.cmdstate
dump-c4-settings $GOLD/c9_ship_dock_before.c4settings
dump-map-checksum $GOLD/c9_ship_dock_before.mapchecksum
record $GOLD/c9_ship_dock.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-dock 4886 65533 0
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 4888 5 1
cmd road-order-station 4 0 0
dump-vehicle-detail $GOLD/c9_ship_dock_0.vehicles
dump-command-state $GOLD/c9_ship_dock_0.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_0.c4settings
vehicle-ticks 50
dump-vehicle-detail $GOLD/c9_ship_dock_50.vehicles
dump-command-state $GOLD/c9_ship_dock_50.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_50.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_50.c4settings
vehicle-ticks 50
dump-vehicle-detail $GOLD/c9_ship_dock_100.vehicles
dump-command-state $GOLD/c9_ship_dock_100.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_100.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_100.c4settings
vehicle-ticks 50
dump-vehicle-detail $GOLD/c9_ship_dock_150.vehicles
dump-command-state $GOLD/c9_ship_dock_150.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_150.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_150.c4settings
vehicle-ticks 50
dump-vehicle-detail $GOLD/c9_ship_dock_200.vehicles
dump-command-state $GOLD/c9_ship_dock_200.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_200.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_200.c4settings
vehicle-ticks 100
dump-vehicle-detail $GOLD/c9_ship_dock_300.vehicles
dump-command-state $GOLD/c9_ship_dock_300.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_300.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_300.c4settings
vehicle-ticks 200
dump-vehicle-detail $GOLD/c9_ship_dock_500.vehicles
dump-command-state $GOLD/c9_ship_dock_500.cmdstate
dump-map-checksum $GOLD/c9_ship_dock_500.mapchecksum
dump-c4-settings $GOLD/c9_ship_dock_500.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_dock.log" 2>&1
echo "generated C9 ship dock goldens in $GOLD"

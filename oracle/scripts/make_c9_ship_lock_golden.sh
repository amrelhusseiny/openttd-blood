#!/bin/sh
# C9 ship lock traversal golden (vertical lock movement + lock track entry).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_lock.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_lock_before.cmdstate
dump-c4-settings $GOLD/c9_ship_lock_before.c4settings
dump-map-checksum $GOLD/c9_ship_lock_before.mapchecksum
record $GOLD/c9_ship_lock.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd terraform-post 3421 8 1
cmd terraform-post 3422 8 1
cmd terraform-post 3549 8 1
cmd terraform-post 3550 8 1
cmd build-lock-post 3420
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
cmd place-ship 4 3420 5 1
dump-vehicle-detail $GOLD/c9_ship_lock_0.vehicles
dump-command-state $GOLD/c9_ship_lock_0.cmdstate
dump-map-checksum $GOLD/c9_ship_lock_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_lock_0.c4settings
vehicle-ticks 8
dump-vehicle-detail $GOLD/c9_ship_lock_8.vehicles
dump-command-state $GOLD/c9_ship_lock_8.cmdstate
dump-map-checksum $GOLD/c9_ship_lock_8.mapchecksum
dump-c4-settings $GOLD/c9_ship_lock_8.c4settings
vehicle-ticks 8
dump-vehicle-detail $GOLD/c9_ship_lock_16.vehicles
dump-command-state $GOLD/c9_ship_lock_16.cmdstate
dump-map-checksum $GOLD/c9_ship_lock_16.mapchecksum
dump-c4-settings $GOLD/c9_ship_lock_16.c4settings
vehicle-ticks 8
dump-vehicle-detail $GOLD/c9_ship_lock_24.vehicles
dump-command-state $GOLD/c9_ship_lock_24.cmdstate
dump-map-checksum $GOLD/c9_ship_lock_24.mapchecksum
dump-c4-settings $GOLD/c9_ship_lock_24.c4settings
vehicle-ticks 8
dump-vehicle-detail $GOLD/c9_ship_lock_32.vehicles
dump-command-state $GOLD/c9_ship_lock_32.cmdstate
dump-map-checksum $GOLD/c9_ship_lock_32.mapchecksum
dump-c4-settings $GOLD/c9_ship_lock_32.c4settings
vehicle-ticks 32
dump-vehicle-detail $GOLD/c9_ship_lock_64.vehicles
dump-command-state $GOLD/c9_ship_lock_64.cmdstate
dump-map-checksum $GOLD/c9_ship_lock_64.mapchecksum
dump-c4-settings $GOLD/c9_ship_lock_64.c4settings
vehicle-ticks 36
dump-vehicle-detail $GOLD/c9_ship_lock_100.vehicles
dump-command-state $GOLD/c9_ship_lock_100.cmdstate
dump-map-checksum $GOLD/c9_ship_lock_100.mapchecksum
dump-c4-settings $GOLD/c9_ship_lock_100.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_lock.log" 2>&1
echo "generated C9 ship lock goldens in $GOLD"

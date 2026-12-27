#!/bin/sh
# C9 ship calendar-day aging golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c9_ship_calendar.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_calendar_before.cmdstate
dump-c4-settings $GOLD/c9_ship_calendar_before.c4settings
dump-map-checksum $GOLD/c9_ship_calendar_before.mapchecksum
record $GOLD/c9_ship_calendar.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
dump-vehicle-detail $GOLD/c9_ship_calendar_0.vehicles
dump-command-state $GOLD/c9_ship_calendar_0.cmdstate
dump-map-checksum $GOLD/c9_ship_calendar_0.mapchecksum
dump-c4-settings $GOLD/c9_ship_calendar_0.c4settings
cmd ship-calendar-day 4 365
dump-vehicle-detail $GOLD/c9_ship_calendar_365.vehicles
dump-command-state $GOLD/c9_ship_calendar_365.cmdstate
dump-map-checksum $GOLD/c9_ship_calendar_365.mapchecksum
dump-c4-settings $GOLD/c9_ship_calendar_365.c4settings
cmd ship-calendar-day 4 10615
dump-vehicle-detail $GOLD/c9_ship_calendar_10980.vehicles
dump-command-state $GOLD/c9_ship_calendar_10980.cmdstate
dump-map-checksum $GOLD/c9_ship_calendar_10980.mapchecksum
dump-c4-settings $GOLD/c9_ship_calendar_10980.c4settings
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_calendar.log" 2>&1
echo "generated C9 ship calendar goldens in $GOLD"

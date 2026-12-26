#!/bin/sh
# Generate C7 signal drag/autofill build and remove goldens on flat.sav.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_rail_signal_track.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
cmd money-cheat 10000000
dump-command-state $GOLD/c7_rail_signal_track_before.cmdstate
dump-c4-settings $GOLD/c7_rail_signal_track_before.c4settings
dump-map-checksum $GOLD/c7_rail_signal_track_before.mapchecksum
record $GOLD/c7_rail_signal_track.record oracle/saves/flat.sav
cmd build-rail-long 2660 2669 0 0 0 0
cmd build-signal-long 2669 2660 0 0 0 0 0 0 2
cmd build-signal-long 2669 2660 0 0 0 0 0 0 2
cmd build-signal-long 2669 2660 0 0 0 0 0 1 2
cmd build-signal-long 2669 2660 0 1 0 0 0 0 2
cmd build-rail-long 2532 2541 0 0 0 0
cmd build-signal 2541 0 1 1 0 0 0 0 0 0 0
cmd build-signal-long 2541 2532 0 0 0 0 0 0 2
cmd remove-signal-long 2541 2532 0 0
cmd remove-signal-long 2541 2532 0 0
cmd remove-signal-long 2665 2663 0 1
cmd build-signal-long 2668 2665 0 0 0 0 0 1 2
cmd build-rail-long 3044 3053 0 0 0 0
cmd build-signal-long 3053 3048 0 0 0 0 1 0 2
cmd build-signal-long 2660 2669 0 0 0 0 0 0 0
cmd build-signal-long 2660 2669 0 0 0 0 0 0 21
cmd build-signal-long 2660 2669 0 0 0 9 0 0 2
cmd build-signal-long 2660 2669 0 0 2 0 0 0 2
cmd build-signal-long 2660 2669 0 6 0 0 0 0 2
cmd build-signal-long 2500 2500 0 0 0 0 0 0 2
cmd build-signal-long 2660 65535 0 0 0 0 0 0 2
cmd build-signal-long 2663 2660 1 0 0 0 0 0 2
cmd remove-signal-long 2541 2532 9 0
cmd remove-signal-long 2660 65535 0 0
cmd remove-signal-long 2500 2500 0 0
dump-c4-settings $GOLD/c7_rail_signal_track_after.c4settings
dump-map-checksum $GOLD/c7_rail_signal_track_after.mapchecksum
dump-command-state $GOLD/c7_rail_signal_track_after.cmdstate
record-end
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_rail_signal_track.log" 2>&1
echo "generated C7 rail signal track goldens in $GOLD"

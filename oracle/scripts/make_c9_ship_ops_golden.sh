#!/bin/sh
# C9 ship start/stop and sell goldens.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
for kind in start_stop sell; do
  SCRIPT="$TMP/c9_ship_${kind}.txt"
  if [ "$kind" = start_stop ]; then
    OPS="cmd start-stop-vehicle-post 4 1"
  else
    OPS="cmd sell-vehicle-post 4 0 0"
  fi
  cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c9_ship_${kind}_before.cmdstate
dump-c4-settings $GOLD/c9_ship_${kind}_before.c4settings
dump-map-checksum $GOLD/c9_ship_${kind}_before.mapchecksum
record $GOLD/c9_ship_${kind}.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-ship-depot 9033 0
cmd build-vehicle-post 9033 204 0 255
$OPS
dump-map $GOLD/c9_ship_${kind}_after.map
dump-c4-settings $GOLD/c9_ship_${kind}_after.c4settings
dump-map-checksum $GOLD/c9_ship_${kind}_after.mapchecksum
dump-command-state $GOLD/c9_ship_${kind}_after.cmdstate
dump-vehicle-detail $GOLD/c9_ship_${kind}_after.vehicles
record-end
EOF3
  env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
      "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c9_ship_${kind}.log" 2>&1
done
echo "generated C9 ship ops goldens in $GOLD"

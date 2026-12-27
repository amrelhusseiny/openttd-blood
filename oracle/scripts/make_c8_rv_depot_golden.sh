#!/bin/sh
# Generate C8 straight road vehicle depot-exit movement golden.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_depot.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_depot_before.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_before.c4settings
dump-map-checksum $GOLD/c8_rv_depot_before.mapchecksum
record $GOLD/c8_rv_depot.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1492 0 0
cmd build-road 1491 10 0 0 65535
cmd build-road 1490 10 0 0 65535
cmd build-vehicle-post 1492 116 0 255
cmd start-stop-vehicle-post 4 1
dump-command-state $GOLD/c8_rv_depot_0.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_0.c4settings
dump-map-checksum $GOLD/c8_rv_depot_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_0.vehicles
dump-train-motion $GOLD/c8_rv_depot_0.motion
dump-map $GOLD/c8_rv_depot_0.map
dump-vehicle-cache $GOLD/c8_rv_depot_0.cache
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_depot_100.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_100.c4settings
dump-map-checksum $GOLD/c8_rv_depot_100.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_100.vehicles
dump-train-motion $GOLD/c8_rv_depot_100.motion
dump-map $GOLD/c8_rv_depot_100.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_depot_200.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_200.c4settings
dump-map-checksum $GOLD/c8_rv_depot_200.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_200.vehicles
dump-train-motion $GOLD/c8_rv_depot_200.motion
dump-map $GOLD/c8_rv_depot_200.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 100
dump-command-state $GOLD/c8_rv_depot_300.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_300.c4settings
dump-map-checksum $GOLD/c8_rv_depot_300.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_300.vehicles
dump-train-motion $GOLD/c8_rv_depot_300.motion
dump-map $GOLD/c8_rv_depot_300.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_310.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_310.c4settings
dump-map-checksum $GOLD/c8_rv_depot_310.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_310.vehicles
dump-train-motion $GOLD/c8_rv_depot_310.motion
dump-map $GOLD/c8_rv_depot_310.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_320.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_320.c4settings
dump-map-checksum $GOLD/c8_rv_depot_320.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_320.vehicles
dump-train-motion $GOLD/c8_rv_depot_320.motion
dump-map $GOLD/c8_rv_depot_320.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_330.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_330.c4settings
dump-map-checksum $GOLD/c8_rv_depot_330.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_330.vehicles
dump-train-motion $GOLD/c8_rv_depot_330.motion
dump-map $GOLD/c8_rv_depot_330.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_340.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_340.c4settings
dump-map-checksum $GOLD/c8_rv_depot_340.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_340.vehicles
dump-train-motion $GOLD/c8_rv_depot_340.motion
dump-map $GOLD/c8_rv_depot_340.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_350.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_350.c4settings
dump-map-checksum $GOLD/c8_rv_depot_350.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_350.vehicles
dump-train-motion $GOLD/c8_rv_depot_350.motion
dump-map $GOLD/c8_rv_depot_350.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_360.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_360.c4settings
dump-map-checksum $GOLD/c8_rv_depot_360.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_360.vehicles
dump-train-motion $GOLD/c8_rv_depot_360.motion
dump-map $GOLD/c8_rv_depot_360.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_370.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_370.c4settings
dump-map-checksum $GOLD/c8_rv_depot_370.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_370.vehicles
dump-train-motion $GOLD/c8_rv_depot_370.motion
dump-map $GOLD/c8_rv_depot_370.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_380.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_380.c4settings
dump-map-checksum $GOLD/c8_rv_depot_380.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_380.vehicles
dump-train-motion $GOLD/c8_rv_depot_380.motion
dump-map $GOLD/c8_rv_depot_380.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_390.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_390.c4settings
dump-map-checksum $GOLD/c8_rv_depot_390.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_390.vehicles
dump-train-motion $GOLD/c8_rv_depot_390.motion
dump-map $GOLD/c8_rv_depot_390.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_400.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_400.c4settings
dump-map-checksum $GOLD/c8_rv_depot_400.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_400.vehicles
dump-train-motion $GOLD/c8_rv_depot_400.motion
dump-map $GOLD/c8_rv_depot_400.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_depot_450.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_450.c4settings
dump-map-checksum $GOLD/c8_rv_depot_450.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_450.vehicles
dump-train-motion $GOLD/c8_rv_depot_450.motion
dump-map $GOLD/c8_rv_depot_450.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_depot_500.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_500.c4settings
dump-map-checksum $GOLD/c8_rv_depot_500.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_500.vehicles
dump-train-motion $GOLD/c8_rv_depot_500.motion
dump-map $GOLD/c8_rv_depot_500.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 50
dump-command-state $GOLD/c8_rv_depot_550.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_550.c4settings
dump-map-checksum $GOLD/c8_rv_depot_550.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_550.vehicles
dump-train-motion $GOLD/c8_rv_depot_550.motion
dump-map $GOLD/c8_rv_depot_550.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 30
dump-command-state $GOLD/c8_rv_depot_580.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_580.c4settings
dump-map-checksum $GOLD/c8_rv_depot_580.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_580.vehicles
dump-train-motion $GOLD/c8_rv_depot_580.motion
dump-map $GOLD/c8_rv_depot_580.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_590.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_590.c4settings
dump-map-checksum $GOLD/c8_rv_depot_590.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_590.vehicles
dump-train-motion $GOLD/c8_rv_depot_590.motion
dump-map $GOLD/c8_rv_depot_590.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_600.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_600.c4settings
dump-map-checksum $GOLD/c8_rv_depot_600.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_600.vehicles
dump-train-motion $GOLD/c8_rv_depot_600.motion
dump-map $GOLD/c8_rv_depot_600.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_610.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_610.c4settings
dump-map-checksum $GOLD/c8_rv_depot_610.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_610.vehicles
dump-train-motion $GOLD/c8_rv_depot_610.motion
dump-map $GOLD/c8_rv_depot_610.map
EOF3
cat >> "$SCRIPT" <<EOF3
vehicle-ticks 10
dump-command-state $GOLD/c8_rv_depot_620.cmdstate
dump-c4-settings $GOLD/c8_rv_depot_620.c4settings
dump-map-checksum $GOLD/c8_rv_depot_620.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_depot_620.vehicles
dump-train-motion $GOLD/c8_rv_depot_620.motion
dump-map $GOLD/c8_rv_depot_620.map
EOF3
echo "record-end" >> "$SCRIPT"
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_depot.log" 2>&1
echo "generated C8 road movement goldens in $GOLD"

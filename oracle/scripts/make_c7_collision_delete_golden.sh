#!/bin/sh
# Generate C7 train collision golden (two trains force-proceeded into one block).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c7_collision_delete.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c7_collision_delete_before.cmdstate
dump-c4-settings $GOLD/c7_collision_delete_before.c4settings
dump-map-checksum $GOLD/c7_collision_delete_before.mapchecksum
dump-vehicle-detail $GOLD/c7_collision_delete_before.vehicles
dump-vehicle-cache $GOLD/c7_collision_delete_before.cache
dump-train-motion $GOLD/c7_collision_delete_before.motion
record $GOLD/c7_collision_delete.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-rail-depot 1492 0 2
cmd build-rail-depot 1495 0 0
cmd build-rail-long 1493 1494 0 0 0 0
cmd build-signal 1493 0 0 0 0 0 0 0 0 0 0 0
cmd build-signal 1494 0 0 0 0 0 0 0 0 0 0 0
dump-map $GOLD/c7_collision_delete_build.map
dump-command-state $GOLD/c7_collision_delete_build.cmdstate
dump-c4-settings $GOLD/c7_collision_delete_build.c4settings
dump-map-checksum $GOLD/c7_collision_delete_build.mapchecksum
dump-vehicle-detail $GOLD/c7_collision_delete_build.vehicles
dump-vehicle-cache $GOLD/c7_collision_delete_build.cache
dump-train-motion $GOLD/c7_collision_delete_build.motion
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1495 0 0 255
cmd start-stop-vehicle-post 4 1
cmd start-stop-vehicle-post 5 1
dump-command-state $GOLD/c7_collision_delete_0.cmdstate
dump-c4-settings $GOLD/c7_collision_delete_0.c4settings
dump-map-checksum $GOLD/c7_collision_delete_0.mapchecksum
dump-vehicle-detail $GOLD/c7_collision_delete_0.vehicles
dump-train-motion $GOLD/c7_collision_delete_0.motion
dump-map $GOLD/c7_collision_delete_0.map
dump-vehicle-cache $GOLD/c7_collision_delete_0.cache
EOF3
for spec in "30 30" "60 30" "70 10" "80 10" "90 10" "95 5" "96 1" "200 104" "4543 4343" "4544 1"; do
    t=$(echo "$spec" | cut -d' ' -f1)
    d=$(echo "$spec" | cut -d' ' -f2)
    if [ "$t" = 60 ]; then
        echo "cmd force-train-proceed 4" >> "$SCRIPT"
        echo "cmd force-train-proceed 5" >> "$SCRIPT"
    fi
    cat >> "$SCRIPT" <<EOF3
vehicle-ticks $d
dump-command-state $GOLD/c7_collision_delete_${t}.cmdstate
dump-c4-settings $GOLD/c7_collision_delete_${t}.c4settings
dump-map-checksum $GOLD/c7_collision_delete_${t}.mapchecksum
dump-vehicle-detail $GOLD/c7_collision_delete_${t}.vehicles
dump-train-motion $GOLD/c7_collision_delete_${t}.motion
dump-map $GOLD/c7_collision_delete_${t}.map
EOF3
    if [ "$t" = 60 ] || [ "$t" = 96 ] || [ "$t" = 200 ] || [ "$t" = 4544 ]; then
        echo "dump-vehicle-cache $GOLD/c7_collision_delete_${t}.cache" >> "$SCRIPT"
    fi
done
cat >> "$SCRIPT" <<'EOF3'
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c7_collision_delete.log" 2>&1
echo "generated C7 collision goldens in $GOLD"

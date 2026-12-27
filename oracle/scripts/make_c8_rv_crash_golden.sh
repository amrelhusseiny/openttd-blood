#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c8_rv_crash.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c8_rv_crash_before.cmdstate
dump-c4-settings $GOLD/c8_rv_crash_before.c4settings
dump-map-checksum $GOLD/c8_rv_crash_before.mapchecksum
record $GOLD/c8_rv_crash.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-rail-depot 1492 0 2
cmd build-rail 1493 0 0 0
cmd build-rail 1494 0 0 0
cmd build-rail 1495 0 0 0
cmd build-road 1493 5 0 0 65535
cmd build-road-depot 1621 0 3
cmd build-vehicle-post 1492 0 0 255
cmd build-vehicle-post 1621 116 0 255
cmd start-stop-vehicle-post 5 1
dump-command-state $GOLD/c8_rv_crash_0.cmdstate
dump-c4-settings $GOLD/c8_rv_crash_0.c4settings
dump-map-checksum $GOLD/c8_rv_crash_0.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crash_0.vehicles
dump-train-motion $GOLD/c8_rv_crash_0.motion
dump-map $GOLD/c8_rv_crash_0.map
dump-vehicle-cache $GOLD/c8_rv_crash_0.cache
vehicle-ticks 70
EOF3
for t in 70 80 100 120 130 134 135 136 140 145 150 155 160 170 180 190 200 2360 2368 2380; do
    prev=0
    case "$t" in
        70) prev=70; delta=0;;
        80) prev=70; delta=10;;
        100) prev=80; delta=20;;
        120) prev=100; delta=20;;
        130) prev=120; delta=10;;
        134) prev=130; delta=4;;
        135) prev=134; delta=1;;
        136) prev=135; delta=1;;
        140) prev=136; delta=4;;
        145) prev=140; delta=5;;
        150) prev=145; delta=5;;
        155) prev=150; delta=5;;
        160) prev=155; delta=5;;
        170) prev=160; delta=10;;
        180) prev=170; delta=10;;
        190) prev=180; delta=10;;
        200) prev=190; delta=10;;
        2360) prev=200; delta=2160;;
        2368) prev=2360; delta=8;;
        2380) prev=2368; delta=12;;
    esac
    if [ "$delta" -gt 0 ]; then
        echo "vehicle-ticks $delta" >> "$SCRIPT"
    fi
    cat >> "$SCRIPT" <<EOF3
dump-command-state $GOLD/c8_rv_crash_${t}.cmdstate
dump-c4-settings $GOLD/c8_rv_crash_${t}.c4settings
dump-map-checksum $GOLD/c8_rv_crash_${t}.mapchecksum
dump-vehicle-detail $GOLD/c8_rv_crash_${t}.vehicles
dump-train-motion $GOLD/c8_rv_crash_${t}.motion
EOF3
    if [ "$t" = "70" ] || [ "$t" = "135" ] || [ "$t" = "2368" ]; then
        echo "dump-map $GOLD/c8_rv_crash_${t}.map" >> "$SCRIPT"
    fi
    if [ "$t" = "70" ]; then
        cat >> "$SCRIPT" <<EOF3
cmd start-stop-vehicle-post 5 1
cmd start-stop-vehicle-post 4 1
EOF3
    fi
done
cat >> "$SCRIPT" <<EOF3
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c8_rv_crash.log" 2>&1
echo "generated C8 road crossing crash goldens in $GOLD"

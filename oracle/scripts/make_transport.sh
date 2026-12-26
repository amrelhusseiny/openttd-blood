#!/bin/sh
# Build rail/road/ship/aircraft corpus saves from temperate.sav using injected
# oracle commands (fixed tiles for seed 12345, 128x128 temperate map).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
SAVES="$ROOT/oracle/saves"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$SAVES" "$TMP"

cat > "$TMP/rail.txt" <<EOF
cmd money-cheat 10000000
cmd build-rail-depot 2599 0 0
cmd build-rail-long 2604 2600 0 0 1 1
cmd build-rail-station 2601 0 0 1 2 0 0 65535 0
cmd build-vehicle 2599 0 1 255
dump-map $SAVES/rail.map
dump-state $SAVES/rail.state
save $SAVES/rail.sav
EOF
cat > "$TMP/road.txt" <<EOF
cmd money-cheat 10000000
cmd build-road-depot 2599 0 0
cmd build-road 2600 10 0 0 65535
cmd build-road 2601 10 0 0 65535
cmd build-road 2602 10 0 0 65535
cmd build-road 2603 10 0 0 65535
cmd build-road 2604 10 0 0 65535
cmd build-vehicle 2599 116 1 255
dump-map $SAVES/road.map
dump-state $SAVES/road.state
save $SAVES/road.sav
EOF
cat > "$TMP/ship.txt" <<EOF
cmd money-cheat 10000000
cmd build-ship-depot 129 0
cmd build-vehicle 129 204 1 255
dump-map $SAVES/ship.map
dump-state $SAVES/ship.state
save $SAVES/ship.sav
EOF
cat > "$TMP/aircraft.txt" <<EOF
cmd money-cheat 10000000
cmd build-airport 1492 0 0 65535 0
cmd build-vehicle 1495 215 1 255
dump-map $SAVES/aircraft.map
dump-state $SAVES/aircraft.state
save $SAVES/aircraft.sav
EOF

for n in rail road ship aircraft; do
    env OTTD_ORACLE_SCRIPT="$TMP/$n.txt" OTTD_ORACLE_RES=640x480 \
        timeout 120 "$ROOT/oracle/run.sh" -g "$SAVES/temperate.sav" \
        > "$TMP/$n.log" 2>&1
    echo "generated $n.sav"
done

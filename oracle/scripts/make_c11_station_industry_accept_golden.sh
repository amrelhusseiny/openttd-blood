#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"; TMP="$ROOT/oracle/tmp-corpus"; mkdir -p "$GOLD" "$TMP"
SCRIPT="$TMP/c11_station_industry_accept.txt"
cat > "$SCRIPT" <<EOF3
load-raw oracle/saves/flat.sav
cmd set-interactive-random 0x12345678
dump-command-state $GOLD/c11_station_industry_accept_before.cmdstate
dump-c4-settings $GOLD/c11_station_industry_accept_before.c4settings
dump-map-checksum $GOLD/c11_station_industry_accept_before.mapchecksum
record $GOLD/c11_station_industry_accept.record oracle/saves/flat.sav
cmd money-cheat 10000000
cmd build-road-depot 1880 0 0
cmd build-road 1879 10 0 0 65535
cmd build-road 1878 10 0 0 65535
cmd build-road 1877 10 0 0 65535
cmd build-road 1876 10 0 0 65535
cmd build-road 1875 10 0 0 65535
cmd build-road-stop 1879 1 1 1 1 0 0 0 0 65535 0
cmd build-road-stop 1877 1 1 1 1 0 0 0 0 65535 0
dump-command-state $GOLD/c11_station_industry_accept_end.cmdstate
dump-c4-settings $GOLD/c11_station_industry_accept_end.c4settings
dump-map-checksum $GOLD/c11_station_industry_accept_end.mapchecksum
dump-station-acceptance $GOLD/c11_station_industry_accept_end.accept
record-end
EOF3
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 timeout 180 \
    "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" > "$TMP/c11_station_industry_accept.log" 2>&1
echo "generated C11 industry station acceptance goldens in $GOLD"

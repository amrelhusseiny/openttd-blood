#!/bin/sh
# Generate C3 command-system golden evidence from rail.sav:
# OTTD-RECORD command log plus OTTD-CMDSTATE snapshots around pause gating.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"

SCRIPT="$TMP/commands.txt"
cat > "$SCRIPT" <<EOF
dump-command-state $GOLD/commands_before.cmdstate
record $GOLD/commands.record oracle/saves/rail.sav
cmd money-cheat 1000000
cmd money-cheat -50000
cmd money-cheat 0
cmd money-cheat -999999999
cmd money-cheat -9223372036854775808
cmd decrease-loan 1 0
cmd decrease-loan 0 0
cmd increase-loan 0 0
cmd increase-loan 2 20000
cmd increase-loan 2 15000
cmd increase-loan 2 5000
cmd increase-loan 2 1000000
cmd increase-loan 1 0
cmd increase-loan 0 0
cmd decrease-loan 2 15000
cmd decrease-loan 0 0
cmd decrease-loan 2 20000
cmd decrease-loan 1 0
cmd decrease-loan 0 0
cmd set-company-max-loan 0 250000
cmd increase-loan 1 0
cmd decrease-loan 1 0
cmd set-company-max-loan 0 255555
cmd set-company-max-loan 0 -1
cmd set-company-max-loan 0 2000000001
cmd set-company-max-loan 0 2000000000
cmd set-company-max-loan 0 -9223372036854775808
cmd set-company-max-loan 14 100000
cmd change-bank-balance 0 123456 0 12
cmd change-bank-balance 0 -50000 0 7
cmd change-bank-balance 0 100 14 12
cmd change-bank-balance 0 100 0 13
cmd change-bank-balance 0 100 0 255
cmd pause 0 1
cmd pause 0 1
cmd pause 3 1
cmd pause 5 1
cmd pause 6 1
cmd pause 1 1
cmd pause 2 1
cmd pause 4 1
cmd pause 7 1
cmd pause 8 1
cmd increase-loan 0 0
cmd decrease-loan 0 0
cmd set-company-max-loan 0 100000
cmd change-bank-balance 0 100 0 12
cmd money-cheat 12345
dump-command-state $GOLD/commands_paused.cmdstate
cmd pause 0 0
dump-command-state $GOLD/commands_unsafe.cmdstate
cmd pause 3 0
cmd pause 5 0
cmd pause 6 0
cmd pause 1 0
cmd pause 0 0
cmd increase-loan 0 0
dump-command-state $GOLD/commands_after.cmdstate
record-end
EOF

env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/rail.sav" \
    > "$TMP/commands.log" 2>&1
echo "generated command goldens in $GOLD"

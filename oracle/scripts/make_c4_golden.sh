#!/bin/sh
# Generate C4 landscape/terraform/tree/water golden evidence from flat.sav:
# OTTD-C4SETTINGS snapshots, before/after OTTD-MAP dumps and OTTD-RECORD log.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
GOLD="$ROOT/oracle/golden"
TMP="$ROOT/oracle/tmp-corpus"
mkdir -p "$GOLD" "$TMP"

SCRIPT="$TMP/c4.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/flat.sav
dump-c4-settings $GOLD/c4_before.c4settings
dump-map $GOLD/c4_before.map
record $GOLD/c4.record oracle/saves/flat.sav
cmd clear $(( 20 * 128 + 103 ))
cmd clear $(( 21 * 128 + 103 ))
cmd terraform-post $(( 20 * 128 + 104 )) 8 1
cmd terraform-post $(( 20 * 128 + 105 )) 1 0
cmd level-post $(( 21 * 128 + 105 )) $(( 19 * 128 + 103 )) 0 2
cmd level-post $(( 21 * 128 + 105 )) $(( 19 * 128 + 103 )) 0 1
cmd level-post $(( 20 * 128 + 104 )) $(( 21 * 128 + 103 )) 0 0
cmd clear-area-post $(( 21 * 128 + 105 )) $(( 20 * 128 + 103 )) 0
cmd level-post $(( 20 * 128 + 105 )) $(( 20 * 128 + 104 )) 0 99
cmd plant-tree $(( 24 * 128 + 89 )) $(( 24 * 128 + 89 )) 5 0
cmd plant-tree $(( 24 * 128 + 88 )) $(( 24 * 128 + 88 )) 255 0
cmd plant-tree $(( 24 * 128 + 89 )) $(( 24 * 128 + 89 )) 6 0
cmd clear $(( 24 * 128 + 89 ))
cmd clear 1632
cmd clear 1720
cmd clear 1576
cmd clear 7839
cmd build-canal-post $(( 25 * 128 + 90 )) $(( 25 * 128 + 90 )) 1 0
cmd build-canal-post $(( 25 * 128 + 90 )) $(( 25 * 128 + 90 )) 1 0
cmd build-canal-post $(( 29 * 128 + 91 )) $(( 29 * 128 + 90 )) 1 0
cmd clear $(( 29 * 128 + 90 ))
cmd clear 258
cmd terraform-post $(( 26 * 128 + 93 )) 8 1
cmd terraform-post $(( 26 * 128 + 94 )) 8 1
cmd terraform-post $(( 27 * 128 + 93 )) 8 1
cmd terraform-post $(( 27 * 128 + 94 )) 8 1
cmd build-lock-post $(( 26 * 128 + 92 ))
cmd clear $(( 26 * 128 + 92 ))
cmd build-ship-depot 4257 2
cmd build-ship-depot 5000 0
cmd build-ship-depot 4257 0
cmd build-ship-depot 4257 0
cmd build-ship-depot 4512 1
cmd clear 4257
cmd build-ship-depot 4635 0
cmd build-ship-depot 9033 0
cmd clear 9034
cmd build-ship-depot 9033 0
dump-map $GOLD/c4_after.map
dump-c4-settings $GOLD/c4_after.c4settings
record-end
EOF2

env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/flat.sav" \
    > "$TMP/c4.log" 2>&1
echo "generated C4 goldens in $GOLD"

# Generate tile-loop goldens for the C4 clear/tree/water subset on three
# climates. Only tiles whose loops and immediate water neighbours are in the
# ported tile types are listed; remaining tile types belong to C5-C12.
for name in flat arctic tropic; do
    TILES="$GOLD/c4_loops_${name}.tiles"
    awk '
        NR == 2 { w = $2 }
        NR == 3 { h = $2 }
        NR > 4 { ty[$1] = int($2 / 16) }
        END {
            for (i = 0; i < w * h; i++) {
                t = ty[i]
                if (t == 0 || t == 4) {
                    print i
                } else if (t == 6) {
                    x = i % w
                    y = int(i / w)
                    ok = 1
                    for (dx = -1; dx <= 1; dx++) {
                        for (dy = -1; dy <= 1; dy++) {
                            if (dx == 0 && dy == 0) continue
                            nx = x + dx
                            ny = y + dy
                            if (nx < 0 || nx >= w || ny < 0 || ny >= h) continue
                            nt = ty[ny * w + nx]
                            if (nt != 0 && nt != 4 && nt != 6 && nt != 7) ok = 0
                        }
                    }
                    if (ok) print i
                }
            }
        }
    ' "$ROOT/oracle/saves/${name}.map" > "$TILES"

    SCRIPT="$TMP/c4_loops_${name}.txt"
    {
        echo "load-raw oracle/saves/${name}.sav"
        echo "dump-c4-settings $GOLD/c4_loops_${name}_before.c4settings"
        awk '{ print "tile-loop " $1 }' "$TILES"
        echo "dump-map $GOLD/c4_loops_${name}.map"
        echo "dump-c4-settings $GOLD/c4_loops_${name}.c4settings"
    } > "$SCRIPT"

    env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
        timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/${name}.sav" \
        > "$TMP/c4_loops_${name}.log" 2>&1
done
echo "generated C4 tile-loop goldens in $GOLD"

# Generate isolated OnTick_Trees goldens (4096 consecutive game ticks) on
# three climates so periodic random tree spreading is exercised.
for name in flat arctic tropic; do
    SCRIPT="$TMP/c4_tree_ticks_${name}.txt"
    cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/${name}.sav
dump-c4-settings $GOLD/c4_tree_ticks_${name}_before.c4settings
tree-ticks 4096
dump-map $GOLD/c4_tree_ticks_${name}.map
dump-c4-settings $GOLD/c4_tree_ticks_${name}.c4settings
EOF2
    env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
        timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/${name}.sav" \
        > "$TMP/c4_tree_ticks_${name}.log" 2>&1
done
echo "generated C4 periodic tree-tick goldens in $GOLD"

# Generate editor-mode river building / desert-zone clearing golden on tropic.
SCRIPT="$TMP/c4_editor_river_tropic.txt"
cat > "$SCRIPT" <<EOF2
load-raw oracle/saves/tropic.sav
dump-c4-settings $GOLD/c4_editor_river_tropic_before.c4settings
set-game-mode 2
cmd build-canal-post 13778 13778 2 0 0
dump-map $GOLD/c4_editor_river_tropic.map
dump-c4-settings $GOLD/c4_editor_river_tropic.c4settings
EOF2
env OTTD_ORACLE_SCRIPT="$SCRIPT" OTTD_ORACLE_RES=640x480 \
    timeout 180 "$ROOT/oracle/run.sh" -g "$ROOT/oracle/saves/tropic.sav" \
    > "$TMP/c4_editor_river_tropic.log" 2>&1
echo "generated C4 editor river golden in $GOLD"

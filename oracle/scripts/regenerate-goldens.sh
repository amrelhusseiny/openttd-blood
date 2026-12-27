#!/bin/sh
# Regenerate the untracked oracle/golden cache from the pinned oracle (ADR 0004).
# Requires vendor/ sources and a built oracle (sh oracle/build.sh).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$ROOT"
mkdir -p oracle/golden oracle/tmp-corpus
sh oracle/scripts/make_goldens.sh
for s in oracle/scripts/make_*_golden.sh; do
    [ "$(basename "$s")" = "make_goldens.sh" ] && continue
    echo "== regenerating $s =="
    sh "$s"
done
python3 oracle/scripts/golden_manifest.py --write

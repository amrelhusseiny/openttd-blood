#!/bin/sh
# Run the built oracle with an isolated HOME containing the pinned basesets.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
HOMEDIR="${OTTD_ORACLE_HOME:-$ROOT/oracle/home}"
export HOME="$HOMEDIR"
BASE="$HOME/.local/share/openttd/baseset"
mkdir -p "$BASE"
if [ ! -e "$BASE/opengfx-8.0" ]; then
    ln -sfn "$ROOT/vendor/assets/opengfx/opengfx-8.0" "$BASE/opengfx-8.0"
fi
LANGDIR="$HOME/.local/share/openttd/lang"
if [ ! -e "$LANGDIR" ]; then
    if [ -d "$ROOT/oracle/build/lang" ]; then
        ln -sfn "$ROOT/oracle/build/lang" "$LANGDIR"
    elif [ -d "$ROOT/vendor/openttd/build/lang" ]; then
        ln -sfn "$ROOT/vendor/openttd/build/lang" "$LANGDIR"
    fi
fi
if [ -d "$ROOT/vendor/assets/opensfx/opensfx-1.0.3" ] && [ ! -e "$BASE/opensfx-1.0.3" ]; then
    ln -sfn "$ROOT/vendor/assets/opensfx/opensfx-1.0.3" "$BASE/opensfx-1.0.3"
fi
if [ -d "$ROOT/vendor/assets/openmsx/openmsx-0.4.2" ] && [ ! -e "$BASE/openmsx-0.4.2" ]; then
    ln -sfn "$ROOT/vendor/assets/openmsx/openmsx-0.4.2" "$BASE/openmsx-0.4.2"
fi
export OTTD_ORACLE="${OTTD_ORACLE:-1}"
exec "$ROOT/oracle/build/openttd" -v oracle -s null -m null -b 8bpp-simple "$@"

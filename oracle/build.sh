#!/bin/sh
# Build the deterministic headless OpenTTD 16.0 oracle from the pristine
# pinned source in vendor/openttd plus the patches in oracle/patches/.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
SRC="$ROOT/vendor/openttd"
WORK="$ROOT/oracle/openttd"
BUILD="$ROOT/oracle/build"

if [ ! -d "$SRC/.git" ]; then
    echo "missing vendor/openttd; run scripts/fetch-sources.sh first" >&2
    exit 1
fi
got=$(git -C "$SRC" rev-parse HEAD)
want=c86acf0b05839aa7b973bef5f8591a60caa8a13a
if [ "$got" != "$want" ]; then
    echo "vendor/openttd is not at pinned 16.0 commit: $got" >&2
    exit 1
fi

rm -rf "$WORK"
mkdir -p "$WORK"
git -C "$SRC" archive HEAD | tar -x -C "$WORK"

for p in "$ROOT"/oracle/patches/*.patch; do
    [ -f "$p" ] || continue
    echo "applying $(basename "$p")"
    patch -d "$WORK" -p1 --no-backup-if-mismatch < "$p"
done

cmake -S "$WORK" -B "$BUILD" \
    -DCMAKE_BUILD_TYPE=Release \
    -DOPTION_DEDICATED=OFF \
    -DOPTION_USE_SDL2=ON > "$ROOT/oracle/cmake-configure.log" 2>&1 || {
        tail -40 "$ROOT/oracle/cmake-configure.log" >&2
        exit 1
    }
cmake --build "$BUILD" -j"$(nproc 2>/dev/null || echo 4)"

echo "built $BUILD/openttd"
"$BUILD/openttd" --version | head -2 || true

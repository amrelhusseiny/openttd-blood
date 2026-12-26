#!/bin/sh
# Fetch and verify all pinned third-party sources and assets into vendor/.
# Everything here is pinned. Vendor content is git-ignored; this script is
# committed so the tree can be rebuilt from scratch.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
V="$ROOT/vendor"

OPENTTD_TAG=16.0
OPENTTD_COMMIT=c86acf0b05839aa7b973bef5f8591a60caa8a13a
BLOOD_TAG=v0.0.23
BLOOD_COMMIT=f3fc22cb0beab5bef698feaf274a7d472deb61af
BLOOD_SHA=22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a
OPENGFX_ZIP_SHA=43a0c1dabf39cb865394f3a6cc36d4da5c10ecfaaf55652043104806810903be
OPENSFX_ZIP_SHA=e0a218b7dd9438e701503b0f84c25a97c1c11b7c2f025323fb19d6db16ef3759
OPENMSX_ZIP_SHA=5a4277a2e62d87f2952ea5020dc20fb2f6ffafdccf9913fbf35ad45ee30ec762

mkdir -p "$V"

sha_check() {
    file=$1
    want=$2
    have=$(sha256sum "$file" | awk '{print $1}')
    if [ "$have" != "$want" ]; then
        echo "SHA-256 mismatch for $file: got $have want $want" >&2
        exit 1
    fi
}

# OpenTTD 16.0
if [ ! -d "$V/openttd/.git" ]; then
    git clone --depth 1 --branch "$OPENTTD_TAG" https://github.com/OpenTTD/OpenTTD.git "$V/openttd"
fi
got=$(git -C "$V/openttd" rev-parse HEAD)
if [ "$got" != "$OPENTTD_COMMIT" ]; then
    echo "OpenTTD commit mismatch: got $got want $OPENTTD_COMMIT" >&2
    exit 1
fi

# Blood v0.0.23 toolchain + source snapshot
if [ ! -d "$V/blood" ]; then
    wget -q -O "$V/blood-$BLOOD_TAG-linux-x86_64.tar.gz" \
        "https://github.com/anomalyco/blood/releases/download/$BLOOD_TAG/blood-0.0.23-linux-x86_64.tar.gz"
    sha_check "$V/blood-$BLOOD_TAG-linux-x86_64.tar.gz" "$BLOOD_SHA"
    mkdir -p "$V/blood"
    tar xzf "$V/blood-$BLOOD_TAG-linux-x86_64.tar.gz" -C "$V/blood"
fi
if [ ! -d "$V/blood-src/.git" ]; then
    git clone --depth 1 --branch "$BLOOD_TAG" https://github.com/anomalyco/blood.git "$V/blood-src"
fi
got=$(git -C "$V/blood-src" rev-parse HEAD)
if [ "$got" != "$BLOOD_COMMIT" ]; then
    echo "Blood commit mismatch: got $got want $BLOOD_COMMIT" >&2
    exit 1
fi

# Base graphics / sounds / music (official cdn.openttd.org release archives)
fetch_asset() {
    name=$1 url=$2 sha=$3
    zip="$V/$name.zip"
    if [ ! -f "$zip" ]; then
        wget -q -O "$zip" "$url"
    fi
    sha_check "$zip" "$sha"
    dir="$V/assets/$name"
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        unzip -qo "$zip" -d "$dir"
        for t in "$dir"/*.tar; do tar xf "$t" -C "$dir"; done
    fi
}

fetch_asset opengfx "https://cdn.openttd.org/opengfx-releases/8.0/opengfx-8.0-all.zip" "$OPENGFX_ZIP_SHA"
fetch_asset opensfx "https://cdn.openttd.org/opensfx-releases/1.0.3/opensfx-1.0.3-all.zip" "$OPENSFX_ZIP_SHA"
fetch_asset openmsx "https://cdn.openttd.org/openmsx-releases/0.4.2/openmsx-0.4.2-all.zip" "$OPENMSX_ZIP_SHA"

echo "vendor sources verified"

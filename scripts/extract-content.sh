#!/bin/sh
# Regenerate vanilla content/base files from the pinned OpenTTD 16.0 C++ tables.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
export PATH="$ROOT/vendor/blood:$PATH"
cd "$ROOT"
blood build content_extract.main -o /tmp/content_extract
/tmp/content_extract "$ROOT/vendor/openttd/src" "$ROOT/content/base"

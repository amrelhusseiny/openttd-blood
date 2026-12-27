# Runbook

All commands run from the repository root.

## Setup
```sh
# Fetch pinned OpenTTD 16.0, Blood toolchain and base assets into vendor/
sh scripts/fetch-sources.sh
# Use the pinned Blood toolchain
export PATH="$PWD/vendor/blood:$PATH"
# Enable the project git hooks
git config core.hooksPath .githooks
```

## Oracle
```sh
# Build the headless oracle (OpenTTD 16.0 + oracle/patches)
sh oracle/build.sh
# Incremental rebuild after instrumentation changes (never run two builds in parallel)
cmake --build oracle/build -j8 --target openttd
# Regenerate the base corpus and 30d/1y goldens
sh oracle/scripts/make_corpus.sh
sh oracle/scripts/make_goldens.sh
# Regenerate all untracked oracle/golden cache files and MANIFEST.sha256 (ADR 0004)
sh oracle/scripts/regenerate-goldens.sh
```

## Checks
```sh
# Everything (required before status/milestone commits)
sh tools/check-all
# Workspace unit/property tests only
blood test
# V2 full-state savegame diff (oracle vs Blood, state + all chunks)
python3 tools/game-run/verify_save.py
# First divergence (writes docs/NEXT.md once implemented)
python3 tools/bisect <save> <days>
# Function differential tests
python3 tools/fndiff/run.py
# Golden guard
python3 tools/golden-guard
```

## Generated docs
```sh
# Regenerate AST, skeletons and port map
python3 tools/cpp-ast/extract.py
python3 tools/skelgen/skelgen.py
python3 tools/port-map
# Update PROGRESS.md summary (STATE-VERIFIED %)
python3 tools/progress
# Count C++ LOC (src/ excluding 3rdparty)
python3 tools/loc-count
```
Verify exact script names/arguments against tools/ when you change them, and keep this file current.

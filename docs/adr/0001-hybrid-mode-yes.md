# ADR 0001: S0 hybrid mode is feasible (YES)

- Status: accepted
- Milestone: M0

## Context
TARGET section 5 asks whether Blood can call C and be called from C, natively and in WASM, so the C++ engine can host Blood-ported files.

## Decision
Hybrid mode is the migration target: the C++ oracle engine is the host and ported Blood files replace C++ counterparts file by file behind explicit ABI boundaries. The pure-Blood engine remains the long-term target, verified against the same oracle.

## Evidence (from docs/ARCHITECTURE.md, tools/s0-spike, Blood 0.0.23, clang 22)
- native `blood build s0_spike.main` -> `5 20` (Blood calls C `c_add`, C calls exported Blood `blood_mul`)
- wasm `blood build s0_spike.main --target wasm32-unknown-unknown --emit cdylib` -> Node: `spike_add(2,3) == 5`, `blood_mul(4,5) == 20`

## Consequences
- Open item: the hybrid build itself is not implemented yet. A playable hybrid browser build is the earliest way for the user to test (TARGET section 10). Schedule it explicitly in a later ADR.

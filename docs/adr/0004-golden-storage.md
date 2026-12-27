# ADR 0004: Golden file storage

- Status: proposed
- Milestone: M3

## Context
oracle/golden is ~190 MB in ~7,900 files; the repository is ~207 MB. Every golden is reproducible from the oracle with oracle/scripts/*.

## Options
1. Git LFS for large binary goldens (> 1 MB).
2. Do not commit large goldens; store SHA-256 manifests and regenerate with scripts in CI (cached artifact).
3. Keep as is.

## Recommendation
Option 2 for regenerable goldens, with oracle/golden/MANIFEST.sha256 committed; Option 1 only for goldens that are expensive to regenerate. Target repo size < 50 MB.

## Decision
<agent to decide and record>

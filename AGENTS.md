# AGENTS.md – OpenTTD-Blood project rules (always apply)

Container-specific instructions (sandbox, `expose`) live in the workspace-level AGENTS.md.
This file is the project's permanent rule set and is versioned with the code.

## Start of every session and after every compaction
0. Read docs/AGENT_COORDINATION.md for role split. Agent1 owns milestone implementation; Agent2 owns tools/saveload/check-all only and must not duplicate Agent1 verification/work.

1. Read TARGET.md (PRIORITY RULE, sections 3, 12, 13).
2. Read docs/MILESTONE_LOCK (the only allowed milestone), docs/NEXT.md (the only next task),
   then docs/CURRENT_TASK.md (handoff notes).
3. If memory, a compaction summary or CURRENT_TASK.md disagrees with TARGET.md, TARGET.md wins.
   Fix CURRENT_TASK.md first.
4. Run once per session: `git config core.hooksPath .githooks`.

## Language and communication
- English only: chat, docs, code comments, commit messages.
- Chat = one-line status updates in the TARGET.md section 8 format. No narration of commands.
- Never claim a result you did not run. Quote 1–3 lines of real output as evidence.
- On work-unit completion, blocker, or §13 step done: update docs/CURRENT_TASK*.md (and commit if code changed). If blocked/drifting or a §13 step completes, also notify orchestrator session `ses_d4acd2539ffdugNVJBNpyTTxqW` with one line via `execute`/`tools.opencode.session.prompt` (no spam, no timers/polling).

## Git
- Commit locally, small and often. Commit messages start with a tag: `[M3d] ...`, `[WIP] ...`,
  `[DOCS] ...`, `[TOOLS] ...` (enforced by .githooks/commit-msg).
- Push ONLY when the user explicitly says so.
- Never print, log, store or commit tokens, PATs or credentials.
- No uncommitted work across a compaction (commit on wip/<name>).
- Do not stop at a completed step when the next §13/TARGET step is clear; proceed immediately. Only stop on real blocker or when user sign-off is required.

## Verification discipline
- `tools/check-all` green before any commit that changes a status, PORT_MAP entry or milestone.
- Status definitions: docs/DEFINITION_OF_DONE.md. Progress numbers only from tools/progress.
- Never modify oracle sources, goldens or tolerances to make a check pass. Fix the port.
- New files under oracle/golden/ need "GOLDEN-APPROVED: <reason>" in the commit message.
- Do not modify paths in docs/FROZEN_PATHS while their milestone is locked (pre-commit enforces).
- Record every non-trivial decision as an ADR in docs/adr/ (template: 0000-template.md).
- Long evidence goes to docs/evidence/<ID>.md, never into PROGRESS.md table cells.

## Blood notes (learned in this project)
- Toolchain: `export PATH="$PWD/vendor/blood:$PATH"` (Blood 0.0.23 pinned in SOURCES.md).
- Blood rejects /* */ comments: use // only.
- `let` locals are mutable; `mut` marks mutable params/fields.
- Read skills/blood/SKILL.md or run `blood guide` when unsure. Do not guess syntax.

## Oracle notes
- Oracle = OpenTTD 16.0 + oracle/patches/*.patch. Rebuild: `cmake --build oracle/build -j8 --target openttd`.
- Never run two builds against the same build directory at the same time.
- Instrumentation changes stay in sync in vendor/openttd/src, oracle/openttd/src and the patch file.

## Efficiency
- Batch independent shell commands. Read narrowly (grep + line ranges); never cat huge files.
- Prefer docs/ast/*.json and docs/port-notes/ over re-reading C++ source.
- No subagents unless the user explicitly allows them in the current session.
- Never wait with a timer/sleep/poll loop. Run commands and continue on completion/output; do not use elapsed time as a signal.

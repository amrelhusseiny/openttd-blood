# Agent Coordination (persistent)

## Roles (non-overlapping)
- **Agent 1 (canonical):** session `ses_d50617744ffecW0Og6DobAigs5` "Agent1-Sandbox (main/M5)", repo `/workspace/openttd-blood` (`main`). Owns milestone implementation (engine/sim/UI per TARGET). Runs V2/bisect as needed for its own debugging/closure.
- **Agent 2 (canonical):** session `ses_d43c8d138ffe3ABX2TSw3BnZnu` "Agent2-Sandbox2 (tools)", repo `/workspace/openttd-blood-sandbox2` (`wip/sandbox2-savedump`). Owns **tools/saveload/check-all support only**. No engine/sim/UI code. No duplicate milestone verification runs unless Agent 1 requests a specific tool check.

## Session rule
- Use ONLY these two sessions. Never create replacement sessions unless the user explicitly asks.

## Rules
1. Before starting, read this file + main `docs/CURRENT_TASK.md` + latest main commits (`git -C /workspace/openttd-blood log --oneline -3`).
2. Do not work on the same concrete task as the other agent. If Agent 1 is closing a milestone, Agent 2 does not rerun the same bisect/verify_save unless asked.
3. Agent 2 picks only tooling gaps: savedump/bisect/check-all/progress/fndiff/diffstate plumbing, isolation, manifests, perf, CI scripts. Commit on its branch.
4. If a task is ambiguous, Agent 2 stands by (no duplicate work).
5. Notify orchestrator (`ses_d4acd2539ffdugNVJBNpyTTxqW`) on completion/blocker with one line.

## Current split (update when changed)
- Agent 1: M5 implementation (D1-D3/E1-E4) on main.
- Agent 2: M5 tooling support only (d1-verify/diffimage/check-all/savedump plumbing) when a concrete gap exists; otherwise stand by.

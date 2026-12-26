# Port gaps

Each entry names the exact C++ location, what is missing and why. Gaps are
never faked; they block only the checkpoints that depend on them.

| Date | C++ location | Subsystem | What is missing | Why / status |
|---|---|---|---|---|
| 2026-12-25 | (whole tree) | tooling | `git`, `curl`, C/C++ toolchain absent in the base Alpine image | Installed via `apk add`; documented in README. |
| 2026-12-25 | (whole tree) | tooling | Blood prebuilt binary needs glibc; sandbox is musl | Runs through Alpine `gcompat`; native builds use `clang`/`lld`. |
| 2026-12-25 | (whole tree) | port | All subsystems beyond A1 skeleton | Work in progress, tracked per checkpoint in PROGRESS.md. |

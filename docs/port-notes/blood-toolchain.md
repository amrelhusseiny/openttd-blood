# Blood toolchain notes (A1)

Read before writing Blood code:
- `vendor/blood-src/skills/blood/SKILL.md`
- `vendor/blood-src/docs/style.md`
- `blood guide`, `blood guide packages`, `blood guide std`

Pinned version: `0.0.23`, commit `f3fc22cb0beab5bef698feaf274a7d472deb61af`,
binary archive SHA-256 `22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a`.

Key rules for this project:
- `pub`/`priv` on all items and fields; `@derive(Copy)`; no `let mut`.
- `test` blocks live in sibling `*_tests.blood` or inline; `blood test` is the
  inner loop; `blood check` + `blood lint` are the finish gate.
- `workspace.blood` pins `toolchain: "0.0.23"` and lists members.
- Failures use `fails { E }`; `?` propagates; `Option` uses `.Some`/`.None`.
- Host effects require `provide { std.sys.Host } { ... }` and `needs { ... }`.
- No `/* */` comments; only `//` and `///`.

Environment note: the sandbox is Alpine (musl). Blood's prebuilt Linux x86-64
archive targets glibc >= 2.27 and runs through Alpine's `gcompat`. Building
native Blood executables additionally needs `clang` (16+) and `lld`.

## Hello verification (A1)

Package `engine` contains `greet()` and a test; `tools` and `tests` are
workspace members with placeholder tests. `blood test` at the repository root
runs all workspace members.

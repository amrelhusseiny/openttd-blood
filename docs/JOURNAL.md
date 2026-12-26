# Journal

## 2026-12-25

- **A1**: Created `/workspace/openttd-blood` git repository skeleton and
  installed the build/test toolchain (Alpine packages `git curl build-base
  cmake pkgconf zlib-dev libpng-dev xz-dev freetype-dev fontconfig-dev
  icu-dev gcompat libstdc++ clang lld`).
- Fetched OpenTTD tag `16.0` (commit `c86acf0b05839aa7b973bef5f8591a60caa8a13a`)
  and Blood `v0.0.23` (commit `f3fc22cb0beab5bef698feaf274a7d472deb61af`,
  archive SHA-256 `22bc7b...ec9a`), plus OpenGFX 8.0, OpenSFX 1.0.3 and
  OpenMSX 0.4.2 archives. Pins recorded in `SOURCES.md`.
- Read `vendor/blood-src/skills/blood/SKILL.md`, `AGENTS.md` and ran
  `blood guide`; see `docs/port-notes/blood-toolchain.md`.
- Started the headless OpenTTD 16.0 oracle build (`OPTION_DEDICATED=ON`).

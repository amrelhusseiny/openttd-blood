# Pinned sources

All third-party sources and assets are fetched into git-ignored `vendor/` by
`scripts/fetch-sources.sh`. Versions below are pinned and verified by the
fetch script. Nothing here is an unofficial mirror.

| Component | Upstream | Pin | Commit / SHA-256 | License |
|---|---|---|---|---|
| OpenTTD (specification / oracle) | https://github.com/OpenTTD/OpenTTD | tag `16.0` | commit `c86acf0b05839aa7b973bef5f8591a60caa8a13a` | GPL-2.0 |
| Blood language + toolchain + skill | https://github.com/anomalyco/blood | release `v0.0.23` (commit `f3fc22cb0beab5bef698feaf274a7d472deb61af`) | `blood-0.0.23-linux-x86_64.tar.gz` SHA-256 `22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a` | see `vendor/blood/LICENSE` |
| OpenGFX (base graphics) | https://github.com/OpenTTD/OpenGFX | tag `8.0` (commit `e68bd9b7cb60305aa98c687b6836e0e0b08e2847`), archive from `https://cdn.openttd.org/opengfx-releases/8.0/opengfx-8.0-all.zip` | SHA-256 `43a0c1dabf39cb865394f3a6cc36d4da5c10ecfaaf55652043104806810903be` | GPL-2.0 |
| OpenSFX (base sounds) | https://github.com/OpenTTD/OpenSFX | tag `1.0.3` (commit `4332d7f216eece2e6417f284b00afb832126433d`), archive from `https://cdn.openttd.org/opensfx-releases/1.0.3/opensfx-1.0.3-all.zip` | SHA-256 `e0a218b7dd9438e701503b0f84c25a97c1c11b7c2f025323fb19d6db16ef3759` | see `vendor/assets/opensfx` |
| OpenMSX (base music) | https://github.com/OpenTTD/OpenMSX | tag `0.4.2` (commit `8510c8d687ce61fd601b05cbcd9292986cc26ed8`), archive from `https://cdn.openttd.org/openmsx-releases/0.4.2/openmsx-0.4.2-all.zip` | SHA-256 `5a4277a2e62d87f2952ea5020dc20fb2f6ffafdccf9913fbf35ad45ee30ec762` | GPL-2.0 |
| NML (NewGRF reference) | https://github.com/OpenTTD/nml | HEAD observed 2026-12-25 `34376acb69a946e8974dd2ad8a07098f5afdb451` | reference only, not built | GPL-2.0 |
| grfcodec (NewGRF reference) | https://github.com/OpenTTD/grfcodec | HEAD observed 2026-12-25 `d3a0d94e00096699f578d6c37656424608577395` | reference only, not built | GPL-2.0 |

Reference documentation (read-only, not vendored):
- https://docs.openttd.org/source/
- https://wiki.openttd.org/en/Development/
- https://blood-lang.org/

## Toolchain notes

- Blood `v0.0.23` is pinned in `workspace.blood` (`toolchain: "0.0.23"`).
- The prebuilt Linux x86-64 Blood archive requires glibc >= 2.27. On Alpine
  (musl) it runs through Alpine's `gcompat` package; native programs it builds
  require `clang` and `lld`, which are installed alongside `gcompat`.
- All dates/commit observations in this file are from the fetch on 2026-12-25.

## Verification

`scripts/fetch-sources.sh` checks the archive SHA-256 sums and the OpenTTD,
Blood, OpenGFX, OpenSFX and OpenMSX tags/commits. Run it from the repository
root.

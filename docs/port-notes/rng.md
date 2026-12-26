# Subsystem: RNG (`src/core/random_func.*`)

Verified present in OpenTTD 16.0 (`vendor/openttd`, commit
`c86acf0b05839aa7b973bef5f8591a60caa8a13a`):

| C++ item | File | Port |
|---|---|---|
| `ScaleToLimit(uint32_t, uint32_t)` | `src/core/random_func.hpp` | `engine/rng.blood::scale_to_limit` |
| `struct Randomizer` (`state[2]`, `Next()`, `Next(limit)`, `SetSeed`) | `random_func.hpp/.cpp` | `engine::Randomizer` with `state0/state1`, `next`, `next_limit`, `set_seed` |
| `SetRandomSeed(uint32_t)` | `src/core/random_func.cpp` | `engine::RandomPair.set_random_seed` (also seeds interactive with `seed * 0x1234567`) |

Parity notes:
- `Next()` uses 32-bit wrapping add/sub and rotate-right exactly:
  `state[0] = s + rotr(t ^ 0x1234567F, 7) + 1`,
  return `state[1] = rotr(s, 3) - 1`.
- `ScaleToLimit` widens to 64-bit, multiplies, shifts right 32.
- `LinearCongruential`/`RandomBytesWithFallback` etc. are separate and not yet ported.
- C1 oracle golden: `docs/JOURNAL.md` / `oracle/golden/rng_1m.txt` (pending A3).

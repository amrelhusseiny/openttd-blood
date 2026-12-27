# Current task

## Active milestone
- M0 tooling committed (initial 244-file root AST/skeleton corpus); subdirectory AST extraction is still running to complete `docs/ast` and `port/` for all runtime C++ files.
- M1 real-structure migration substantially done: `Order`/`OrderList`, `GoodsEntry`, `StationCargoList`, `VehicleCargoList`, `CargoPacket`/`Source`, `RoadStop::Entry/Entries`, station acceptance status bits, `CargoPayment`; see `docs/AUDIT.md`.
- M2 foundation: uncompressed OTTN savegame writer + raw chunk walker; all 11 corpus saves rewrite and oracle load with identical maps (`save-rewrite verified: 11/11`). Full chunk state decode/dump still pending.
- M3 start: `src/core/math_func.cpp` ported (`engine/math.blood`) and FUNCTION-VERIFIED via `tools/fndiff`; RNG/date fndiff cases also green.

## Blood files touched recently
- `engine/vehicle.blood`: real `Order`, `OrderList`, `CargoPayment` structs; `Vehicle.current_order`, `orders`, `cur_real_order_index`, `cur_implicit_order_index`, `cargo_list`, `cargo_payment`.
- `engine/station.blood`: `Source`, `CargoPacket`, `StationCargoList`, `VehicleCargoList`, `GoodsEntry`, `RoadStopEntry/Entries`, acceptance in `GoodsEntry.status`, order commands use `Order`/`OrderList`.
- `engine/command.blood`: `order_lists`, `vehicle_cargo_lists`, `cargo_payments` arenas.
- `engine/road.blood`, `engine/train.blood`, `engine/rail.blood`: migrated to real order/cargo/payment structures.
- `engine/math.blood`: `divide_approx`, `int_sqrt`.
- `saveload/savegame.blood`: `write_savegame_none`, `read_raw_chunks`.
- `tools/cpp-ast/ast_extract.cpp` + `extract.py`, `tools/skelgen/skelgen.py`, `tools/port-map`, `tools/progress`, `tools/check-all`, `tools/fndiff/*`, `tools/save-rewrite/*`, `tools/s0-spike/*`.

## DONE and verified
- Latest commits: `a7f8ff7` M0 tooling, `c953cdf` CargoPayment, `e103575` math_func fndiff; `tools/check-all` -> `CHECK-ALL OK`; `/tmp/c7_verify` exit=0; `blood test` passed=64 failed=0; `save-rewrite verified: 11/11`; `FNDIFF OK case=rng/date/math`.

## IN PROGRESS
- Subdirectory AST extraction (`/tmp/all_missing.txt`, xargs -P 2) -> regenerate `port/`, `docs/PORT_MAP.md`, `PROGRESS.md`, rerun `tools/check-all`.
- Next: finish M0 all-file AST/skeleton corpus; continue M2 full chunk reader/dump; M3 core files; C9-C14 and D-G per `/workspace/TARGET.md`.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && python3 tools/skelgen/skelgen.py && (cd port && blood check) && python3 tools/port-map && python3 tools/progress && tools/check-all`

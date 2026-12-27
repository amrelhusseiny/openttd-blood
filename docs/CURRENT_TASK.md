# Current task

## Active milestone
- M0 COMPLETE: all 482 runtime C++ files extracted (`docs/ast`), 483 compiling skeletons in `port/`, `docs/PORT_MAP.md` and `PROGRESS.md` generated, `tools/check-all` -> `CHECK-ALL OK`.
- M1 real-structure migration substantially done: `Order`/`OrderList`, `GoodsEntry`, `StationCargoList`, `VehicleCargoList`, `CargoPacket`/`Source`, `RoadStop::Entry/Entries`, station acceptance status bits, `CargoPayment`; see `docs/AUDIT.md`.
- M2 progress: OTTN writer + raw chunk walker (`save-rewrite verified: 11/11`); DATE/VIEW/PLYR/STNN/ORDL decoded into canonical `tools/savedump` and matched against 21 oracle state fields/lines for all 11 saves (`savedump verified: 11/11`), plus non-empty ORDL `orders.sav` (`SAVEDUMP ORDERS OK count=3`). Remaining chunks: BKOR/STNN goods/cargo, PLYR nested economy, ORDR legacy, VEHS nested cargo/current-order fields, etc. DEPT and VEHS order refs done.
- M3 start: `src/core/math_func.cpp` ported (`engine/math.blood`) and FUNCTION-VERIFIED via `tools/fndiff`; RNG/date fndiff cases also green.
- C9: ship build/start-stop/sell/open-water movement/destination pathfinding + depot entry + cross-region path cache goldens pass (`C9 SHIP BUILD`, `C9 SHIP START STOP`, `C9 SHIP SELL`, `C9 SHIP MOVE`, `C9 SHIP DEST`, `C9 SHIP DEST FAR`); M2 PASS: all 62 chunk containers/table fields walked and canonical savedump chunk metadata/hashes verified 744/744 across 12 corpus saves; OTTN rewrite verified 11/11. C3 CLOSED PASS (`CMD OK table=146 record=51 gates=4 snapshots=4 bounds=1`); first full-game pass temperate 30d matches oracle. Next: close C4 as real PASS checkpoint.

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
- M0 complete; M2 chunk decode continues (next: STNN goods/cargo, BKOR, PLYR nested economy, VEHS nested cargo/current-order fields), C9 ship movement next, then M3/C10-C14/D-G.
- Next: finish M0 all-file AST/skeleton corpus; continue M2 full chunk reader/dump; M3 core files; C9-C14 and D-G per `/workspace/TARGET.md`.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && tools/check-all`

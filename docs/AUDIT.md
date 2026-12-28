# M1 structure audit (C3-C11 draft vs real OpenTTD structures)

The v2 rule is to keep OpenTTD's real data structures, not simplified scalar
stand-ins. This table records the replacements made under M1 and the remaining
known gaps. Every replacement keeps the existing oracle verifiers green.

| Area | Before (draft stand-in) | Now | Status |
|---|---|---|---|
| Orders | `OrderEntry { dest, nonstop, flags }`; `CommandState.vehicle_orders: Vec<Vec<OrderEntry>>`; scalar `Vehicle.order_type/order_dest/order_count/order_index/order_dest0..` | `Order` with real `type, flags, dest, refit_cargo, wait_time, travel_time, max_speed`; `OrderList` pool (`num_manual_orders, num_vehicles, first_shared, orders, old_order_index, timetable_duration, total_duration`) in `CommandState.order_lists`; `Vehicle.current_order`, `Vehicle.orders` (OrderListID), `cur_real_order_index`, `cur_implicit_order_index` | PORTED / verified by C7/C8/C11 goldens |
| Station cargo | parallel `goods_waiting`, `goods_meta`, `goods_packets`, rating/pickup/speed/age/max_waiting vectors | `Vec<GoodsEntry>` with `status`, `time_since_pickup`, `rating`, `last_speed`, `last_age`, `max_waiting_cargo`, `amount_fract`, `StationCargoList`; acceptance stored in `GoodsEntry.status` Acceptance bit | PORTED / verified |
| Cargo packets | `CargoPacket` with `periods`/`travelled_x: i32` and separate `CargoMeta` | `Source`, `CargoPacket { count: u16, periods_in_transit, feeder_share, source_xy, travelled_x/y: i16, source, first_station, next_hop }`; removed `CargoMeta` | PORTED / verified |
| Vehicle cargo | `CommandState.vehicle_cargo_packets: Vec<Vec<CargoPacket>>`; `Vehicle.cargo_count` scalar | `VehicleCargoList` arena (`CommandState.vehicle_cargo_lists`) referenced by `Vehicle.cargo_list`; counts derived from list; capacity truncation and save-load reconstruction use packet lists | PORTED / verified |
| Road stops | flat `east_len/east_occ/west_len/west_occ` | `RoadStopEntry { length, occupied }` and `RoadStopEntries { east, west }`; `RoadStop.next` | PORTED / verified |
| Vehicle derived fields | flattened train/road/ship/aircraft fields on `Vehicle` | exact OpenTTD field names/widths retained (Blood has no C++ class inheritance); verified by 1-day/1-year V2 and vehicle goldens | PORTED / verified |
| Remaining stand-ins | none for implemented structures; unported station `FlowStat`/linkgraph and full CargoList action caches are absent features, not stand-in replacements | tracked in `docs/PORT_GAPS.md` (owned by C11/M6) | M4 audit clean per ADR 0007 |

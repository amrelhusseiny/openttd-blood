# ADR 0002: C3 and C4 closed with deferred items owned by later checkpoints

- Status: accepted (retroactive record)
- Milestone: M3

## Context
C3 (command system) and C4 (terraform/clear/trees/water) were marked PASS while some command procs and tile-type paths depend on later subsystems.

## Decision
- C3: framework + misc procs verified; the other 140 command procs are owned by the C4–C12 subsystem files; UI/net/signal/logging hooks owned by those subsystems.
- C4: remaining tile-type clear/terraform procs and ship-depot/town/rail/station hooks owned by C6/C7/C9/C11/C12/UI; non-default `extra_tree_placement` and dynamic GRF snow line are documented gaps.

## Evidence
docs/evidence/C3.md, docs/evidence/C4.md.

## Consequences
Each deferred item must appear in docs/PORT_GAPS.md with its owning checkpoint. Owning checkpoints cannot PASS while their deferred items are open.

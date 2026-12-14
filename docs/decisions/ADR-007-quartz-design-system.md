# ADR-007: Quartz is the design system, in three layers

- **Status:** Accepted (founder confirmed Quartz, 2026-12-14; the three-layer setup is the
  founder's brief)
- **Deciders:** Founder
- **Requirements:** NFR-010, REQ-074, every UI requirement

## Context

Quartz (MIT, Arlan Marat, `arla6ka/design.how`, read at `1ce5304466db2ba47a7a7524603e86df77c702bd`)
ships the list-and-detail page shell, Table, Filter bar, Status, Badge, Chart, Empty state,
Skeleton and Toast that Murmur's screens need, plus an ESLint config that enforces tokens-only.
The pitch's earlier design system and colours are superseded.

## Decision

- Install Quartz in Phase 1 (T-001) with the shadcn commands in
  [design-system.md](../design-system.md#install-phase-1-t-001-not-before). Not before.
- Three layers: Quartz untouched (layer 1); one theme file for role-token overrides (layer 2,
  empty until needed, method `[OPEN] OD-12`); Murmur components and the one meaning map in
  `components/murmur/` (layer 3). Screens hold layout and data only.
- The Quartz lint runs in `verify` and CI as the no-raw-values check.
- Don't fork. Fixes go upstream; local patches are a listed last resort.

## Consequences

The founder restyles in one file and changes product meanings in one file. Quartz updates follow
one procedure. Gaps (Sidebar, `OD-18`) are composed in layer 3 and recorded in handoff.md.

## Alternatives considered

Fixed by the founder.

## Links

[design-system.md](../design-system.md)

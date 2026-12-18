# ADR-022: Create `murmur-prod` at Phase 4 entry, not in T-005

- **Status:** Accepted
- **Date:** 2026-12-18
- **Deciders:** Founder (T-005)
- **Requirements:** NFR-011

## Context

T-005 planned two Supabase Free projects at once: `murmur-dev` and `murmur-prod`
([ADR-008](ADR-008-supabase-platform.md)). Nothing uses a production database until real users
arrive at the Phase 4 beta. A Free project pauses after a week with no activity (CONFIRMED,
[integrations.md](../integrations.md#supabase)), so an unused `murmur-prod` would sit paused and
need restoring, and its keys would exist months before anything needs them.

## Decision

- T-005 creates only `murmur-dev`. Vercel's **Preview** variables point at it.
- Vercel **Production** gets no Supabase variables yet, so a production deploy of `main` answers
  `/api/health` with `503 misconfigured`. That is expected until Phase 4.
- `murmur-prod` is created at Phase 4 entry, together with the move to Supabase Pro
  ([OD-11](../handoff.md#open-decisions)), so it never pauses once users rely on it.

## Consequences

- Easier: one project to look after; no production keys exist yet, so none can leak.
- Harder: the first real production setup happens in Phase 4. T-011's `deploy-db` workflow is
  dry-run against `murmur-dev` only until then.
- Test: at Phase 4 entry, a production deploy's `/api/health` must show the `murmur-prod` ref.

## Alternatives considered

- Create both now (the old plan): a paused project and early keys for no gain.

## Cost and upgrade trigger

No cost now. Creating `murmur-prod` follows OD-11's trigger (Phase 4 entry).

## Links

[ADR-008](ADR-008-supabase-platform.md), [operations.md](../operations.md),
[roadmap.md](../roadmap.md#phase-1-tasks)

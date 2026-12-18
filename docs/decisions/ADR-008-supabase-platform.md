# ADR-008: Supabase for Postgres, Auth, scheduled jobs and Edge Functions

- **Status:** Proposed (stack from the pitch; no blocker found)
- **Deciders:** Founder to accept
- **Requirements:** NFR-001, NFR-002, NFR-004, REQ-001

## Context

The pitch proposes Supabase. Verified on 2026-12-14 ([integrations.md](../integrations.md#supabase)):
Free gives 2 projects, a 500 MB database, 500,000 Edge Function invocations, pg_cron schedules
down to one second, **no backups**, and **pauses after 1 week of inactivity** (what counts as
activity is UNVERIFIED). Pro from $25 a month gives daily backups kept 7 days and never pauses.
Edge Functions on Free: 150 s wall clock, 2 s CPU.

## Decision

- Supabase per environment: `murmur-dev` and `murmur-prod` (the 2 Free projects) plus the local
  CLI stack. `murmur-prod` is created at Phase 4 entry ([ADR-022](ADR-022-prod-project-later.md)).
- Postgres holds all state with RLS; Supabase Auth for sign-in; pg_cron triggers Edge Functions
  for every scheduled job ([ADR-012](ADR-012-job-runner.md)).

## Consequences

- R1 holds on Free. R2 doesn't (no backups); R4 and R7 can't be promised while a pause is possible.
- Jobs must fit bounded batches within Edge Function limits (RISK-09).

## Alternatives considered

- Self-hosted Postgres plus a separate auth service and job runner: more to run, no free tier
  advantage.
- Another managed Postgres: Supabase's Auth, cron and functions in one place outweigh it.

## Cost and upgrade trigger

Supabase Pro, from $25 a month (CONFIRMED). **Trigger (`[OPEN] OD-11`):** Phase 4 entry, when
beta users rely on R2 (backups) and R4 (no pause); earlier if the prod database passes 70% of
500 MB or Edge Function invocations pass 70% of 500,000 in a month (measured by `watchdog` and
the Supabase usage page), or if prod is paused for inactivity once while users depend on it.

## Links

[architecture.md](../architecture.md), [operations.md](../operations.md#free-tier-cost-table)

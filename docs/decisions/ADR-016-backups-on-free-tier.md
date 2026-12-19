# ADR-016: Backups on the free tier, and when R2 starts to hold

- **Status:** Proposed (the dump tool it relies on exists since T-014; accepting it is the founder's call)
- **Deciders:** Founder to accept
- **Requirements:** NFR-002

## Context

Supabase Free has no automatic backups; Pro has daily backups kept 7 days; PITR is a $100-a-month
add-on per 7 days of retention (CONFIRMED, https://supabase.com/docs/guides/platform/backups,
2026-12-14). Phases 1–3 have no real user data in production.

## Decision

- Phases 1–3: **R2 is not promised.** Before any risky production migration, take a manual
  encrypted `supabase db dump` outside the repo (T-014).
- Phase 4 onward (if `OD-11` is accepted): Supabase Pro daily backups; R2 target RPO ≤ 24 h,
  RTO ≤ 4 h; restore drill DRILL-01 before the beta, then quarterly.
- PITR: `[LATER]`, trigger: a customer needs RPO under 24 h.

## Consequences

The beta can't start until Pro and DRILL-01 are in place. The privacy notice states that backups
hold deleted data for up to 7 days.

## Cost and upgrade trigger

Covered by ADR-008's Supabase Pro trigger. PITR $100 a month only on its own trigger.

## Links

[operations.md](../operations.md#backups-and-restore-drills)

# ADR-021: Free tiers first; every paid service needs an ADR with a measured trigger

- **Status:** Accepted (the founder's brief, 2026-12-14)
- **Deciders:** Founder
- **Requirements:** NFR-016

## Context

Phases 0–4 should run on free tiers wherever one exists. The only planned spend is Claude Pro for
building and pay-per-use Claude API calls capped by R8.

## Decision

- Use the free stack: Vercel Hobby, Supabase Free, Resend Free, Slack webhooks, GitHub Actions
  free usage, and the free sources (HN, RSS, Bluesky, YouTube default quota).
- Any paid service or plan upgrade needs an ADR naming its **measured** trigger (for example
  "Supabase Free pauses after a week idle, which breaks R4 once beta users rely on it").
- Never claim a promise the current tier can't keep: each of R1–R9 states whether it holds on the
  free stack ([prd.md](../prd.md#reliability-promises-r1r9)).

## Consequences

Some promises (R2, R4, R7) start only with upgrades. Triggers are tracked in the cost table.

## Cost and upgrade trigger

GitHub Actions: $12 of compute a month on a private Free repo (about 2,000 Linux minutes,
estimated). **Trigger:** monthly use above 70% → trim CI first, then pay with an ADR.

## Links

[operations.md](../operations.md#free-tier-cost-table)

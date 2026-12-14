# ADR-012: Jobs run on pg_cron + Edge Functions with Postgres leases

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** NFR-003, NFR-004, REQ-025, REQ-112

## Context

Vercel Hobby cron runs once a day at most (CONFIRMED), too slow for a 3-hour freshness target.
Supabase Cron schedules down to one second; Supabase recommends at most 8 concurrent jobs, each
under 10 minutes (CONFIRMED). pgmq exists but its Free availability is UNVERIFIED.

## Decision

- pg_cron triggers one Edge Function per job (table in
  [architecture.md](../architecture.md#jobs-and-schedules-proposed)); the trigger uses `pg_net`
  (UNVERIFIED, confirmed in T-004).
- Work queues are ordinary tables: item leases with `FOR UPDATE SKIP LOCKED`, job-level advisory
  locks, exponential backoff with jitter, max attempts, `dead` status with a replay path.
- Every run writes `job_runs`.

## Consequences

No extra product to run; everything is inspectable in SQL. Polling costs some DB load.

## Alternatives considered

- Vercel cron: too infrequent on Hobby.
- pgmq: fine, but unverified on Free and adds a second queue model. `[LATER]`, trigger in
  [architecture.md](../architecture.md#later-out-of-scope-until-traffic-justifies-it).
- An external queue or worker host: costs money and another system.

## Links

[architecture.md](../architecture.md#one-run-at-a-time-leases-and-retries)

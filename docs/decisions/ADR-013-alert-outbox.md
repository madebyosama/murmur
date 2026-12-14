# ADR-013: Transactional outbox for alerts

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** NFR-005, REQ-050–053

## Context

R5: Act now alerts are never duplicated, never for the wrong Topic, never lost. Resend honours an
`Idempotency-Key` for 24 hours; Slack webhooks have no idempotency (CONFIRMED,
[integrations.md](../integrations.md)).

## Decision

- The `score` stage writes the outbox row in the same transaction as the bucket decision, keyed
  `alert:{topic_id}:{post_id}:{channel_id}` (unique). Re-scores never add a second row.
- The `send` job claims rows with `SKIP LOCKED`, sends with the idempotency key, and records
  status and provider ID.
- Permanent errors disconnect the channel and show it to the user.
- Alerts never wait for AI; they link to the post in Murmur.

## Consequences

Lost alerts are impossible while the DB is up; duplicates are limited to the Slack crash window
(counted by the SLI). Digests and insights reuse the pattern.

## Alternatives considered

Sending directly from the scoring job (can lose or duplicate on crash).

## Links

[architecture.md](../architecture.md#delivery-and-the-outbox)

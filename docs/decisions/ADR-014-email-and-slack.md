# ADR-014: Email via Resend; Slack via incoming webhooks

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** REQ-050, REQ-051, REQ-052, REQ-053

## Context

Resend Free: 100 emails a day, 3,000 a month, 10 requests a second, idempotency keys, signed
webhooks, a verified domain required (CONFIRMED). Slack incoming webhooks: one fixed channel each,
1 message a second per channel, documented error codes (CONFIRMED).

## Decision

Resend for alert, digest and invite emails (and possibly as Auth SMTP, `OD-14`), with Resend
webhooks for bounces and complaints. Slack incoming webhooks pasted by the user (no Slack app
OAuth before it's needed).

## Consequences

Verify a sending domain early (up to 72 hours). The 100-a-day cap limits beta email volume.

## Cost and upgrade trigger

Resend paid plan (price UNVERIFIED). **Trigger:** the maximum daily sends over 7 days exceed 70, or
monthly sends exceed 2,100 (measured from `outbox`). Slack: free.

## Links

[integrations.md](../integrations.md#resend), [operations.md](../operations.md#free-tier-cost-table)

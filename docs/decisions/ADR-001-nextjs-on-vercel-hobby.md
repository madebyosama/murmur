# ADR-001: Next.js App Router on Vercel Hobby (D1)

- **Status:** Accepted (founder decision D1, 2026-12-14)
- **Deciders:** Founder
- **Requirements:** all UI requirements; NFR-007, NFR-011

## Context

Murmur needs a web app with server-side code for auth and private keys, and Quartz needs React,
Tailwind v4, the `@/` alias, the shadcn CLI, Base UI and Font Awesome Free
([design-system.md](../design-system.md)). Vercel Hobby is free. CONFIRMED on 2026-12-14
([integrations.md](../integrations.md#vercel-d1)): Hobby is "for your personal or non-commercial
use" (Vercel Terms §4); Hobby cron runs at most once a day with ±59 min precision; Hobby can be
paused when over its included usage and can't buy more.

## Decision

- Next.js App Router on Vercel Hobby serves the app: screens, server actions and route handlers
  (health, webhooks). Server code holds auth checks and private keys.
- **Scheduled work does not run on Vercel**; it runs in Supabase ([ADR-012](ADR-012-job-runner.md)).
- Previews per PR use Preview-scoped env vars pointing at `murmur-dev`.

## Consequences

- One framework for UI and server logic; Quartz fits without adaptation.
- Shared `core/` code must run in Node (Vercel) and Deno (Edge Functions): proven in T-015.
- Hobby's non-commercial clause sets a deadline for Pro.

## Alternatives considered

Fixed by the founder (D1). Not reopened without the founder.

## Cost and upgrade trigger

Vercel Pro: $20 a month per developer seat (CONFIRMED, https://vercel.com/pricing, 2026-12-14).
**Trigger `[OPEN] OD-04`:** recommended before the first external beta workspace (Phase 4 entry),
because the terms restrict Hobby to non-commercial use; at the latest, the first paying customer
or public launch. Also upgrade if any included usage exceeds 70% in a month (measured from the
Vercel usage page).

## Links

[architecture.md](../architecture.md), [operations.md](../operations.md#free-tier-cost-table)

# ADR-005: X, Instagram, TikTok and LinkedIn listening are Phase 6 paid add-ons (D5)

- **Status:** Accepted (founder decision D5, 2026-12-14)
- **Deciders:** Founder
- **Requirements:** REQ-090

## Context

These networks are paid or closed for search (CONFIRMED facts in
[integrations.md](../integrations.md#later-sources-phase-6-paid-add-ons-d5)): X is pay-per-use;
Instagram hashtag search allows 30 hashtags a week; TikTok's Research API is non-commercial; no
official LinkedIn post search was found.

## Decision

Nothing for these networks before Phase 6. They're out of scope for Phases 0–5. The adapter
interface ([ADR-011](ADR-011-source-adapter-interface.md)) must still allow them (pay-per-use
budgets, per-Topic pricing).

## Consequences

Launch relies on HN, RSS, YouTube, Bluesky and Reddit (if approved). Each Phase 6 source needs
validation evidence and its own ADR covering terms and cost.

## Alternatives considered

Fixed by the founder (D5).

## Links

[roadmap.md](../roadmap.md#phase-6-expansion), [risks.md](../risks.md) (RISK-08)

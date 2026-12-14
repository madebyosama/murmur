# ADR-004: Sonnet "why" lines for Act now posts only (D4)

- **Status:** Accepted (founder decision D4, 2026-12-14)
- **Deciders:** Founder
- **Requirements:** REQ-033, NFR-008, NFR-016

## Context

The pitch's first version explained Act now and Review posts; its cost model assumed Act now only
(≈ $550 vs ≈ $1,600 a month at 1,000 users, PROPOSED). The rebuilt estimate shows explanations
dominate AI cost ([operations.md](../operations.md#cost-model-estimated)).

## Decision

Only Act now posts get a `claude-sonnet-5-5` why line and next step. Review and FYI posts show the
rules breakdown and the intent label, with no AI explanation. Tests assert that Review and FYI
never trigger an explanation call.

## Consequences

The cost model uses this. Re-scored posts that move into Act now get an explanation then.

## Alternatives considered

Fixed by the founder (D4).

## Links

[architecture.md](../architecture.md#ai-stage), [ADR-009](ADR-009-claude-api.md)

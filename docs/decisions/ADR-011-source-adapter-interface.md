# ADR-011: One adapter interface per source

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** REQ-020–024, REQ-090, NFR-006, NFR-013

## Context

Sources differ in auth, quotas, pagination and engagement fields, and they fail independently.
D5 requires the interface to allow Phase 6 paid sources.

## Decision

Each source implements `SourceAdapter` (`search`, `refreshEngagement`, `checkDeleted`, pure
`normalise`) as specified in [architecture.md](../architecture.md#source-adapters), with its own
timeout, rate budget and circuit breaker (`source_state`). Each has a contract test suite on
recorded fixtures (TST-100) and a feature flag `source.<id>`.

## Consequences

Adding a source is one folder plus fixtures. One failing source never blocks the others (R6).

## Cost and upgrade trigger

HN, RSS and Bluesky are free; YouTube's default quota allows about 100 searches a day. **Trigger:**
planned YouTube searches exceed 70 a day → file the quota audit (free, needs compliance). A paid
source (Reddit contract, Phase 6 add-ons) needs its own ADR with price and terms.

## Links

[integrations.md](../integrations.md)

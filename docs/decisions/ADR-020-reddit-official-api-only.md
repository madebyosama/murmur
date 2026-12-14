# ADR-020: Reddit only through the official Data API, after approval

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** REQ-024

## Context

The pitch reports that business use needs Reddit's written approval and a contract, taking 2–4
weeks, at about $0.24 per 1,000 calls (PROPOSED). Reddit's pages couldn't be fetched on
2026-12-14, so all of it is UNVERIFIED.

## Decision

Apply in Phase 0. Build the Reddit adapter only after written approval and terms are in hand, and
after recording the terms (rate limits, storage, deletion duties, price) in integrations.md. No
scraping, no third-party Reddit data.

## Consequences

Client hunting launches without Reddit if approval doesn't arrive.

## Cost and upgrade trigger

Price per the contract. **Trigger:** approval granted and beta Client hunting users ask for Reddit
(measured in beta check-ins); then this ADR is superseded by one with the real price.

## Links

[integrations.md](../integrations.md#reddit-data-api-phase-4-only-if-approved)

# ADR-009: Claude API with pinned models, Batch for labels, validated JSON

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** REQ-032, REQ-033, NFR-008, NFR-009

## Context

Verified on 2026-12-14 ([integrations.md](../integrations.md#claude-api)): `claude-haiku-5-5`
($0.10 / $0.50 per million input / output tokens), `claude-sonnet-5-5` ($2 / $10); Batch API 50%
off with results within 24 h (most within 1 h); structured outputs (`output_config.format`,
`json_schema`) and strict tool use; Console spend limits; 429 and 529 behaviours.

## Decision

- Labels: `claude-haiku-5-5` via the Message Batches API, schema-validated, only for gated posts.
- Explanations: `claude-sonnet-5-5`, synchronous, Act now only (D4).
- Weekly insights: `claude-sonnet-5-5` via Batch.
- Model IDs and prompt versions pinned in config; changes gated by the evaluation set and a flag.
- Every result stored with model, prompt version, status, confidence, tokens and estimated cost.
- Failures and spend caps → `rules_only`, visible in the UI. Batch vs sync split: `[OPEN] OD-10`.

## Consequences

Labels can arrive up to 24 h late: the 60-minute deadline and the 24-hour re-score handle it
([prd.md](../prd.md#rules-only-scores)).

## Alternatives considered

All-synchronous labels (about 2× cost); a single model for everything (Sonnet labels cost 20× more
than Haiku).

## Cost and upgrade trigger

Always paid, per use. Bounded by R8 caps ($0.10 per Topic per day, $1 per workspace per day, and a
Console spend limit of $50 a month during the beta: PROPOSED). Raising any cap needs a measured
reason recorded in this ADR's successor.

## Links

[architecture.md](../architecture.md#ai-stage), [operations.md](../operations.md#cost-caps)

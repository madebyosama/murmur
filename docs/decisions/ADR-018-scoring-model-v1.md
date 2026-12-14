# ADR-018: Scoring model v1

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** REQ-029–031, REQ-035, NFR-009

## Context

The pitch proposes six signals with weights 25/20/20/20/10/5 and buckets at 75 and 50, but not how
signals are normalised across sources whose engagement scales differ, or what happens when a
source has no engagement data (RSS).

## Decision

The specification in [prd.md](../prd.md#scoring-specification) is v1: percentile-based Reach and
Speed against each source's own 14-day baseline; freshness for Client hunting; intent values per
Topic kind; missing signals excluded and weights renormalised; append-only score rows with inputs
and version.

## Consequences

Scores are explainable and recomputable (R9). The renormalisation choice may favour news items
(RISK-05): the evaluation set decides.

## Alternatives considered

Missing signals as a neutral 0.5 (hides that data is missing); as 0 (buries RSS entirely);
log-scaled raw engagement (not comparable across sources).

## Links

[testing.md](../testing.md#evaluation-set)

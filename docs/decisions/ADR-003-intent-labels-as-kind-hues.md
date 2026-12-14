# ADR-003: Quartz's five kind hues are the five intent labels (D3)

- **Status:** Accepted (founder decision D3, 2026-12-14)
- **Deciders:** Founder
- **Requirements:** REQ-032, REQ-042, NFR-010

## Context

Quartz has exactly five kinds (`agent`, `key`, `run`, `deploy`, `model`), each with one hue, shown
only as a word (CONFIRMED, `SKILL.md` at `1ce5304`). Murmur has five intent labels.

## Decision

- complaint → `agent`, churn risk → `key`, buying → `run`, hiring → `deploy`, praise → `model`,
  rendered as `<Badge kind="…" label="…"/>` with Murmur's word.
- A post with no intent label gets no kind.
- Topic kinds (Brand, Niche/Market, Client hunting) are text, never a hue.
- Complaint and churn risk are not failures: never warn or fail colours.

## Consequences

The mapping lives once in `components/murmur/meaning.ts`. A sixth label (`[OPEN] OD-13`) could
only be a plain word without a hue.

## Alternatives considered

Fixed by the founder (D3).

## Links

[design-system.md](../design-system.md#meaning-map-layer-3)

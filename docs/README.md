# Murmur docs

Murmur is a social listening SaaS. It reads public posts for a Topic, scores each one from 0 to
100 and puts the few that need a person at the top of a ranked inbox. **No code exists yet**
(checked 2026-12-14: the repo holds only the pitch, a prompt, `.gitignore` and these docs).
Every stack choice is therefore an ADR, not a discovered fact.

## Reading order

Every session: [../AGENTS.md](../AGENTS.md), then this file, then [handoff.md](handoff.md). Then
read the docs for your task type:

| Task type | Read, in order |
|---|---|
| Any UI screen or component | [design-system.md](design-system.md), [features.md](features.md), [user-flows.md](user-flows.md), [structure.md](structure.md) |
| Database, migration, RLS | [data-model.md](data-model.md), [security.md](security.md), [releases.md](releases.md#migrations-expand-migrate-contract), [testing.md](testing.md) |
| Pipeline stage, job, source adapter | [architecture.md](architecture.md), [integrations.md](integrations.md), [data-model.md](data-model.md), [testing.md](testing.md) |
| Scoring or AI prompt | [prd.md](prd.md#scoring-specification), [architecture.md](architecture.md#ai-stage), [testing.md](testing.md#evaluation-set), [metrics.md](metrics.md) |
| Alerts and delivery | [architecture.md](architecture.md#delivery-and-the-outbox), [data-model.md](data-model.md), [integrations.md](integrations.md) |
| Ops, deploy, incident | [operations.md](operations.md), [releases.md](releases.md), [security.md](security.md#incident-steps) |
| Tooling, CI, setup | [development.md](development.md), [ai-workflow.md](ai-workflow.md) |
| Planning, scope, priorities | [product-brief.md](product-brief.md), [prd.md](prd.md), [roadmap.md](roadmap.md), [validation.md](validation.md), [risks.md](risks.md) |

## Source of truth per topic

Each fact lives in one place. Other docs link to it.

| Topic | Source of truth |
|---|---|
| Requirements, priorities, R1–R9 targets, **scoring weights and bucket thresholds** | [prd.md](prd.md) |
| Feature states, edge cases, permissions | [features.md](features.md) |
| Phases, exit gates, the T-### task list | [roadmap.md](roadmap.md) |
| Current state, open decisions (OD-##), the next task | [handoff.md](handoff.md) |
| Pipeline, jobs, failure modes | [architecture.md](architecture.md) |
| Tables, keys, RLS, retention | [data-model.md](data-model.md) |
| External APIs, quotas, prices, terms (with URLs and checked dates) | [integrations.md](integrations.md) |
| Visual rules, Quartz install, the meaning map | [design-system.md](design-system.md) |
| SLOs, error budget, runbooks, cost caps, free-tier cost table | [operations.md](operations.md) |
| Event names and metric formulas | [metrics.md](metrics.md) |
| Hypotheses and the beta plan | [validation.md](validation.md) |
| Decisions | [decisions/README.md](decisions/README.md) |

All docs: [product-brief](product-brief.md) · [prd](prd.md) · [features](features.md) ·
[user-flows](user-flows.md) · [roadmap](roadmap.md) · [validation](validation.md) ·
[metrics](metrics.md) · [architecture](architecture.md) · [structure](structure.md) ·
[data-model](data-model.md) · [integrations](integrations.md) · [design-system](design-system.md) ·
[development](development.md) · [testing](testing.md) · [security](security.md) ·
[privacy](privacy.md) · [operations](operations.md) · [risks](risks.md) ·
[releases](releases.md) · [handoff](handoff.md) · [ai-workflow](ai-workflow.md) ·
[decisions](decisions/README.md)

## Labels used in every doc

| Label | Meaning |
|---|---|
| CONFIRMED | From a verified source (URL and date given) or a founder decision (D1–D6, accepted ADRs). |
| PROPOSED | From the pitch (`pitches/pitch.html`). A product vision, not verified fact. |
| ASSUMED | A working assumption stated here. Replace it with a measurement when one exists. |
| UNVERIFIED | Could not be checked. Don't rely on it without checking. |
| `[OPEN] OD-##` | The founder must decide. Every OD is listed in [handoff.md](handoff.md#open-decisions). |
| `[LATER]` | Out of scope until its named trigger is met. |

Numbers are marked **measured** or **estimated**. As of 2026-12-14, **none are measured.**

The pitch's sample data (Fieldnote, the Shopify leads, the audience-match chart) is invented.
Never cite it as evidence.

## ID scheme

`REQ-###` and `NFR-###` (prd) → `FEAT-###` (features) → phase (roadmap) → `TST-###` (testing).
`T-###` is a build task. `H-###` is a hypothesis. `OD-##` is an open decision. `RB-##` is a
runbook. `RISK-##` is a risk.

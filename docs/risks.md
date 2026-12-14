# Risk register

Likelihood and impact: Low, Medium, High (judged, not measured). Owner today: the founder for all.
Review at every phase gate.

| ID | Risk | Likelihood | Impact | Mitigation | Owner | Status |
|---|---|---|---|---|---|---|
| RISK-01 | Not enough people want a ranked inbox, or won't pay (H-001, H-007) | Medium | High | Phase 0 interviews and concierge test before heavy building; gates, not dates | Founder | Open |
| RISK-02 | Access approvals (Reddit, Meta, LinkedIn, TikTok) slow or refused | High | Medium | File in Phase 0; launch on HN and RSS, which need none ([validation.md](validation.md#phase-0-access-applications)) | Founder | Open |
| RISK-03 | A source closes, changes terms or format (Google News RSS is undocumented) | Medium | Medium | Adapter interface, breakers, contract tests, flags per source; never depend on one source | Founder | Open |
| RISK-04 | Privacy or platform-terms breach (personal data in public posts; YouTube 30-day rule) | Medium | High | Minimise, expire, delete on request; legal review before the beta ([privacy.md](privacy.md)) | Founder | Open |
| RISK-05 | The inbox fills with noise; scoring weights wrong (incl. renormalised RSS items reaching Act now) | Medium | High | Relevance gate, excludes, stories, evaluation set gate (TST-120), per-Topic learning | Founder | Open |
| RISK-06 | Quartz lacks something Murmur needs (e.g. Sidebar source unclear: OD-18) or changes upstream | Medium | Low | Layer-3 composition, coverage-gap stand-ins, pinned SHA, update procedure | Founder | Open |
| RISK-07 | Free-tier limits bite: Supabase pause after 1 week idle, 500 MB DB, no backups; Vercel Hobby non-commercial and pause on overuse; Resend 100 emails a day | High | Medium | Measured triggers and ADRs ([operations.md](operations.md#free-tier-cost-table)); Pro upgrades at Phase 4 entry | Founder | Open |
| RISK-08 | Pressure to use scrapers for closed networks breaks their terms | Medium | High | Official APIs only before Phase 6; any provider needs an ADR and legal review ([integrations.md](integrations.md#third-party-data-providers-risk-only)) | Founder | Open |
| RISK-09 | Edge Function limits (2 s CPU, 150 s wall clock on Free) too tight for a stage | Medium | Medium | Bounded batches; near-duplicate work in SQL; measure per-item CPU in Phase 2 | Founder | Open |
| RISK-10 | AI cost above $1 per user (estimates show it depends on Act now volume) | Medium | Medium | Spend caps, Batch API, caching, Act now share tuned down ([operations.md](operations.md#cost-model-estimated)) | Founder | Open |
| RISK-11 | Prompt injection or bad model output reaches users | Medium | Medium | Schema-only outputs, plain-text rendering, TST-160 | Founder | Open |
| RISK-12 | Coding agents drift from the docs or fake results | Medium | High | AGENTS.md rules, `verify` in CI, one task per PR, founder preview review, handoff discipline | Founder | Open |
| RISK-13 | Client hunting looks like spam and harms users' reputations | Low | High | Never posts; shows community rules; ranks places that welcome offers higher | Founder | Open |
| RISK-14 | Claude Pro usage limits slow the build (pitch: limits unpublished) | Medium | Low | Gates instead of dates; measure after week 1 (pitch suggests `npx ccusage`, UNVERIFIED); small tasks | Founder | Open |
| RISK-15 | One-person operation: no one answers alerts when the founder is away | High | Medium | Symptom alerts only; runbooks; beta terms state support hours; R7 target 99.5% | Founder | Open |

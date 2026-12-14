# MURMUR — DOCUMENTATION BOOTSTRAP PROMPT

Mode: **DOCUMENTATION_ONLY.** Write documents only. Do not write application code, install dependencies (the design system included: it installs in Phase 1, §9a), create migrations or commit.

## 1. Goal

You are Murmur's founding CTO, with product, security, reliability and QA in your remit. Murmur is a social listening SaaS that has no code yet.

Write the documentation that lets any capable AI coding agent read **CLAUDE.md → AGENTS.md → docs/README.md → docs/handoff.md** and then build the next feature correctly. It must do that without guessing, inventing requirements, or breaking what already works.

The bar is a **super reliable SaaS**. For Murmur, reliable means the promises in §4 hold, can be measured and are tested. It does not mean enterprise infrastructure. Choose the simplest design that keeps those promises. Every sentence you write must help someone build, test, operate or decide.

**Aim: start small, on free options.** Phases 0–4 run on free tiers wherever one exists. The PROPOSED free stack:
- A **Vercel Hobby** account for the web app.
- A **Supabase Free** project for Postgres, Auth, pg_cron and Edge Functions.
- **Resend free** for email.
- Slack incoming webhooks.
- GitHub Actions free minutes for CI.
- The free sources: HN, RSS, Bluesky and YouTube.

The only spend is Claude Pro for building plus pay-per-use Claude API calls, capped by R8.

Design around the free-tier limits, and verify each one (§5):
- **Run scheduled work in Supabase, not Vercel.** Collection, scoring, the alert sender and retention jobs run in pg_cron and Edge Functions, because Vercel Hobby cron is too limited for a 3-hour cycle. Vercel only serves the app.
- **Confirm Vercel Hobby allows commercial use.** Vercel's terms may restrict Hobby to non-commercial use. Record what they say and the point at which Murmur must move to Pro (for example the first paying customer or a public launch) as an `[OPEN]` ADR trigger.
- **Supabase Free:** auto-pause after inactivity, project limits, database and storage size, Edge Function invocations and timeouts, and backup availability. These set which R1–R9 promises can hold during the beta. Write a cost table in `operations.md` with three columns: what is free, its limit, and the measured trigger to upgrade.
- **Paid services need an ADR.** Any paid service or plan upgrade needs an ADR that names the trigger, for example "Supabase Free pauses after a week idle, which breaks R4 once beta users rely on it".
- **Some promises can't hold on free tiers.** Free tiers limit some of R1–R9, for example backups (R2) and availability (R7). For each R, state whether it holds on the free stack. If it doesn't, state from which phase or which upgrade it applies. Never claim a promise the current tier can't keep.

## 2. Inputs (read before writing anything)

1. `pitches/pitch.html` holds the whole product vision in one file. Read all of it, including the closing section **"Where the original pitches differ"**.
2. The seven originals that `pitch.html` was merged from are in git commit `0b19e74`. List them with `git ls-tree 0b19e74 pitches/` and read one with `git show 0b19e74:"pitches/murmur pitch.html"`. Use them only when `pitch.html` is unclear.
3. **Quartz, the design system: the public design.how version.** Use these sources, in this order:
   - **The site:** https://design.how/systems/quartz. Read the system page and the component page of every component Murmur will use, at https://design.how/systems/quartz/components/<name>: table, filter-bar, data-list, item, badge, chip, status, stat, chart, empty-state, skeleton, alert, toast, sheet, tabs, segmented-control, command, field, switch, select, pagination.
   - **The source:** the public repo https://github.com/arla6ka/design.how (MIT, Arlan Marat), at `systems/quartz/`. Read `SKILL.md`, `README.md`, `tokens.css` and `base.css` from it. No login is needed: use `https://raw.githubusercontent.com/arla6ka/design.how/<sha>/systems/quartz/SKILL.md`. Record the commit SHA you read (`git ls-remote https://github.com/arla6ka/design.how HEAD`).
   - **The registry Phase 1 installs from:** https://design.how/r/quartz/theme.json, which is public.
   - The site's "Copy prompt" sits behind an email form. Don't use it: the repo's `SKILL.md` carries the same rules.
   - Never use a private fork or a copy from another repository.
4. The repository itself. Run `git ls-files` and `ls -a`. When this prompt was written there was no application code, no dependencies, no schema and no docs: only `pitches/pitch.html`, this prompt in `prompts/`, `.gitignore` and an empty `docs/`. If that is still true, the project is greenfield. Every stack choice is then an ADR, not a discovered fact.

The pitch is a **product vision, not verified technical truth.** All of its sample data (Fieldnote, the Shopify leads, the audience-match chart) is invented. Never cite it as evidence.

## 3. Truth rules

**Precedence when sources disagree:** founder decisions (§6 D1–D6, and any ADR the founder accepts) → verified repository code → current official docs and API terms → the pitch → your recommendation.

**Label every non-obvious claim** with one of these:
- CONFIRMED: from a verified source or a founder decision.
- PROPOSED: from the pitch.
- ASSUMED: a working assumption you state.
- UNVERIFIED: you could not check it.
- OPEN DECISION: the founder must decide.

Put `[OPEN]` inline on each unresolved item, and list every `[OPEN]` item in `docs/handoff.md`.

**Never invent** user validation, API approvals, benchmarks, test results, uptime, legal compliance or costs. Mark every number as **measured** or **estimated**. Today, none are measured.

## 4. Reliability promises (the product's contract)

Write these into `docs/prd.md` as NFRs. Give each one an SLI (how it is measured) and a PROPOSED target, and test each one. Targets are hypotheses until real traffic measures them.

| # | Promise | Example SLI | PROPOSED target |
|---|---|---|---|
| R1 | **No cross-tenant access.** A user never sees another tenant's data. | RLS test suite passes; zero leaks found | 0, ever; blocks release |
| R2 | **No lost user data.** Topics, feedback and settings survive any failure. | Restore drill succeeds; RPO measured | RPO ≤ 24 h (verify what the Supabase plan allows) [OPEN] |
| R3 | **No silent failure.** A failed source, job, AI call or delivery is visible to operators and, where it affects them, to users. | % of failed runs that raise an alert or a status | 100% |
| R4 | **Fresh inbox.** Time from a post being published to it appearing in the inbox. | p95 freshness per source | < 3 h |
| R5 | **Correct, single alerts.** Act now alerts are never duplicated, are never sent for the wrong Topic, and are not lost. | Duplicate rate, missed-alert rate, scoring-to-send p95 | 0 duplicates; p95 < 15 min after scoring |
| R6 | **Degrade, don't break.** If one source or the AI fails, the rest keeps working, and the inbox says what is missing. | Inbox available while a dependency is down | Inbox up whenever the database is up |
| R7 | **Available inbox.** | Monthly successful-request ratio | 99.5% (single region; justify any higher target) |
| R8 | **Bounded cost.** A Topic, a tenant or a bug cannot run up an unbounded AI or API bill. | Spend per Topic per day vs cap | Hard cap; alert at 80% |
| R9 | **Reproducible scores.** Any score can be explained and recomputed. | Re-score from stored inputs gives the same result | 100% for rules; AI results pinned by stored output |

Define an **error-budget policy** in `docs/operations.md`: when a promise is breached, feature work stops until it is fixed.

## 5. Research: verify before you document

Check each item below against **official** sources, using web access. Next to each fact, record the URL and the date you checked it, in `docs/integrations.md` or the relevant doc. If a page fails or doesn't answer the question, mark the fact UNVERIFIED and move on. Never fill a gap from memory.

**Listening sources.** For each source, also record what an outage or rate-limit response looks like.
- Hacker News (Algolia API).
- Google News RSS and generic RSS: terms, polling etiquette, ETag / If-Modified-Since.
- YouTube Data API v3: quota units, search cost, audit, data-storage terms.
- Bluesky / AT Protocol: search endpoints, auth, rate limits.
- Reddit Data API: commercial approval, contract, price, storage and deletion obligations.

**Later sources:**
- X API: tiers, pay-per-use pricing.
- Instagram Graph API hashtag search: limits.
- TikTok and LinkedIn: whether any official search exists.
- Third-party data providers: list them, and flag the terms-of-service risk.

**Publishing (Phase 7 only):** Facebook Pages, Instagram content publishing, the LinkedIn Posts API, X, Bluesky, the TikTok Content Posting API and YouTube upload quota. For each, record the app review needed, the scopes, the token lifetime and how refresh works.

**Platform:**
- Claude API: current Haiku and Sonnet model IDs and prices, the Batch API (discount, turnaround, failure semantics), structured outputs or tool use for validated JSON, prompt caching, rate limits and the overload / 529 behaviour.
- Supabase:
  - Auth and RLS.
  - Job options: pg_cron, Queues (pgmq), Edge Functions, and their timeouts and limits.
  - Plans: Free vs Pro limits and auto-pause.
  - Recovery: backups, PITR availability and cost, read replicas, status page.
  - Free tier specifically: what counts as activity for auto-pause, whether pg_cron keeps the project awake, the backups available on Free (if any), the project limit, size limits, and Edge Function quotas.
- Vercel Hobby: whether commercial use is allowed, cron limits (frequency and count), function duration and invocation limits, bandwidth, and what happens when a limit is hit.
- GitHub Actions: free minutes for a private repository.
- Vercel Hobby preview deployments: is there one per branch or pull request, and can a preview point at a non-production Supabase project?
- Supabase CLI local development: what Docker requires, `supabase start`, seeding, running migrations locally, and generating types.
- Claude Code (https://code.claude.com/docs):
  - Where project skills live (`.claude/skills/<name>/SKILL.md`), and whether a symlinked skill folder is picked up.
  - Hooks, such as PostToolUse running lint or a type check after an edit.
  - The permission allowlist in `.claude/settings.json`.
  - CLAUDE.md `@` imports.
- Resend: limits, idempotency keys, webhooks, domain verification.
- Slack: incoming webhooks vs app OAuth, and rate limits.

**Privacy:** what GDPR and each platform's terms require for storing public posts and author handles. Describe the obligations, and **never claim compliance.**

## 6. Decisions

**Founder decisions: CONFIRMED.** These were decided on 2026-12-14. Write one ADR for each, with status Accepted, and don't reopen any of them without the founder.

| ID | Decision | Consequence for the docs |
|---|---|---|
| D1 | **Next.js on Vercel Hobby** | The App Router. Its server code handles auth and the private keys. Scheduled work still runs in Supabase (§1). Quartz's needs (React, Tailwind v4, the `@/` alias, the shadcn CLI, Base UI, Font Awesome Free) are met. |
| D2 | **Team workspaces from day one** | A `workspaces` table with `owner` and `member` roles. A solo user is a workspace of one. Every tenant table carries `workspace_id`, and RLS checks membership. R1's tests cover cross-workspace access. |
| D3 | **Quartz's five kind hues are the five intent labels:** complaint, churn risk, buying, hiring, praise | These are shown only as `<Badge kind>` words. A post with no intent label gets no kind. The Topic kind (Brand, Niche, Client hunting) is shown as text, not a hue. |
| D4 | **Sonnet "why" lines for Act now posts only** | Review and FYI posts show the rules breakdown and the intent label, with no AI explanation. The cost model uses this. |
| D5 | **X, Instagram, TikTok and LinkedIn listening are Phase 6 paid add-ons**, with nothing before Phase 6 | They are out of scope for Phases 0–5. The adapter interface must still allow them. |
| D6 | **Dark mode follows the system setting** | Set `data-theme` from `prefers-color-scheme` before the first paint, plus a manual override in settings. Both themes are tested. |

**Known conflicts and gaps: record each as an OPEN DECISION.** Don't resolve these silently. For each one, give a recommendation, the reason and the alternatives.
- **Timeline:** 8 weeks vs 16 weeks vs ~40 days. Recommend gated phases with no dates (see §10).
- **Running cost:** $870 vs $880 vs $550 a month at 1,000 users. Rebuild the cost model from verified prices and mark it estimated.
- **Table count:** 6, 7 or 10. Let `docs/data-model.md` derive the real number.
- **Missing from the pitch:**
  - Hosting beyond Vercel Hobby: the trigger to move to Pro (D1, §1).
  - Customer pricing: no gross-margin metric is possible without it. Leave it open until the Phase 0 interviews.
  - Billing provider.
  - Who labels the evaluation set.
  - Retention of author handles.
  - Support channel.

## 7. Product in brief (engineering facts only)

- **Topics.** Three kinds: Brand, Niche/Market, Client hunting. Each has keywords, exclude words, competitors and alert settings.
- **Pipeline.**
  - Collect → Normalise → Deduplicate (link plus near-duplicate) → Group into stories → Relevance gate → Score → Classify → Explain → Deliver.
  - Re-score each post during its first 24 hours.
  - Store each raw source payload so any stage can be replayed.
- **Score.**
  - A score from 0 to 100, built from six signals with PROPOSED weights: Relevance 25, Reach 20, Speed 20, Intent 20, Sentiment 10, Source 5.
  - Client hunting shifts weight toward intent and freshness.
  - Specify how each signal is normalised. Reach is measured against each source's own baseline, because HN points, Reddit upvotes and RSS don't share a scale.
  - Specify how sources with no engagement data (such as RSS) are handled.
- **Buckets.** Act now ≥75 (instant alert), Review 50–74 (daily digest), FYI <50 (out of the inbox, counted in trends). These thresholds are hypotheses, to be tuned against the evaluation set.
- **AI.**
  - Deterministic rules run on every post.
  - A small model labels intent and sentiment, in batches, but only for posts that pass the relevance gate.
  - A larger model writes the "why" and the next step only where that earns its cost.
  - Outputs are schema-validated. For each, store the model, the prompt version, the status and the confidence.
  - **Post text is untrusted data, never instructions.**
- **Learning.** Useful / Not useful feedback retunes weights per Topic. The weights are versioned so changes can be reversed, need a minimum sample before they move, and change by a capped step each time.
- **Delivery.**
  - A ranked inbox with search and filters.
  - A post detail view: signal breakdown, why and next step.
  - Email via Resend, Slack, a daily Review digest.
  - Weekly insights: themes, blind spots, fix list, pivot signals, and niche trends labelled Rising, Hot or Cooling.
- **Client hunting.** Murmur drafts an opening line but **never posts replies to strangers.** It shows each community's rules on self-promotion.
- **Data rules.**
  - Public posts only: no DMs or private profiles.
  - Never sold. Only post text goes to the AI.
  - Users can export or delete at any time. A deletion at the source propagates to Murmur.
  - PROPOSED retention: posts 90 days, totals 2 years.
- **Publishing.** A separate phase after the beta. Every post needs explicit approval. Official APIs only. Never promise reach.
- **Proposed stack.** Supabase (Postgres, Auth, jobs), Claude API, Resend, Slack, and Claude Code for building. Keep these unless your research finds a blocker. Record each as an ADR.

## 8. Reliability engineering to specify (in the docs, not code)

For each topic, say **where it is specified** (architecture, data-model, operations, testing) and **how it is tested.**

**Jobs and pipeline**
- **Idempotent writes.** Upsert posts on `(source, external_id)` or a canonical URL. Every stage can be re-run safely.
- **One run at a time.** Use leases or `SELECT … FOR UPDATE SKIP LOCKED` / advisory locks, so overlapping cron runs never double-process.
- **Per-stage status.** Each post records its stage, attempts, last error and timestamps. No stage is fire-and-forget.
- **Retries.** Use exponential backoff with jitter and a max attempt count. Once exhausted, mark the item dead-lettered with its reason, and give operators a replay path.
- **Source isolation.** Each adapter sits behind one interface and has its own timeout, rate budget and circuit breaker. One failing source shows up in source health and never blocks the others.
- **Backfill and replay.** Re-run normalise, score or explain over a time range from stored raw payloads, for example after a scoring fix.
- **Timeouts everywhere.** No network call is unbounded.

**AI**
- **Validate output.** On a timeout, a malformed response or an overload, the post gets a `rules_only` score, clearly marked as unexplained in the UI. Never use a silent default.
- **Pin versions.** Pin the model ID and the prompt version, and test every prompt change against the evaluation set before release.
- **Cap spend.** A spend cap applies per Topic and per tenant per day. The Batch API is the default, and synchronous calls are only for latency-critical work [OPEN].

**Delivery**
- **Send via an outbox.** Each alert is written to an outbox in the same transaction as the scoring decision. A sender delivers it using an idempotency key (`alert:{topic_id}:{post_id}`), so an alert is never lost and never duplicated.
- **Track every send.** Delivery status is stored. Bounces and webhook failures are surfaced to the user, for example "Slack disconnected".

**Data safety**
- **Migrations.** Migrations only, using the expand → migrate → contract pattern so a deploy never needs downtime or breaks the running version. Every migration is tested on a copy of the schema.
- **RLS.** Every tenant table has RLS, and tests prove cross-tenant reads and writes fail. The service-role key is server-only.
- **Backups.** Backups have a documented RPO and RTO, and a restore drill runs before beta and then every quarter. Record the result of each drill in `operations.md`.
- **Deletion.** Deletion covers user requests, source deletions and retention expiry. It runs as a job, can be verified, and leaves an audit trail.

**Observability**
- **Logs.** Structured logs, with one correlation ID per pipeline run and per post.
- **Metrics per stage.** In, out, failed, latency and cost.
- **Symptom alerts.** Alert on what users feel: freshness breached, source down, AI failure rate, alert backlog, spend cap reached. Don't alert on noise.
- **Canary.** A synthetic canary Topic runs end-to-end, from collection to inbox, on every cycle.
- **Health.** A health endpoint, plus a source-health view for operators and a "sources" status for users.

**Change safety**
- **Flags.** Feature flags gate new sources, new scoring versions and new prompts. Each can be rolled back without a deploy.
- **Release gates.** No release while any R1–R9 test is red. The rollback steps are written down before release.

**Security, for reliability's sake**
- **Limits.** Least-privilege keys. OAuth tokens encrypted at rest, with token refresh that survives concurrent use. Validated input. Per-tenant rate limits and quotas.
- **Audit and supply chain.** An audit log for account and data actions. Dependency scanning in CI.

**Code**
- Strong types and small modules.
- No dead code, fake functionality or silent fallbacks.
- No business rule duplicated.
- No dependency added for a few lines.

**Explicitly out of scope until real traffic justifies it** (record as `[LATER]`, each with its trigger): multi-region, Kubernetes, microservices, a separate queue product, chaos engineering, 99.9%+ SLOs.

## 9. Deliverables

```text
/
├── CLAUDE.md                 # one line: @AGENTS.md  (Claude Code auto-loads CLAUDE.md, not AGENTS.md)
├── AGENTS.md                 # ≤ 60 lines; rules every agent loads each session
├── (no app code yet)         # Quartz installs in Phase 1 (T-001): components/quartz/**, lib/quartz/**, its styles and lint config. Never edited there (§9a).
└── docs/
    ├── README.md             # index, reading order per task type, source of truth per topic
    ├── product-brief.md      # problem, ICP per Topic kind, JTBD, positioning vs Sprout/Brand24/Talkwalker, non-goals
    ├── prd.md                # REQ-### functional, NFR-### non-functional (incl. R1–R9), priority P0–P2, phase, acceptance criteria
    ├── features.md           # FEAT-### → REQ IDs; states (loading/empty/error/degraded/success), edge cases, permissions, status
    ├── user-flows.md         # onboarding, Topic CRUD, inbox, detail, feedback, alerts, settings, export/delete, publishing (Phase 7); happy, failure, empty and degraded paths
    ├── roadmap.md            # phases 0–7 with the fields in §10; no dates without evidence; numbered task list (T-###) for the current and next phase
    ├── validation.md         # hypotheses H-###, interview script, concierge test, usability test, beta plan, validating/invalidating signals
    ├── metrics.md            # north star, product metrics, SLIs; formulas, snake_case event names, where each is computed
    ├── architecture.md       # context + container Mermaid diagrams, module boundaries, pipeline states, failure-mode table (§8), trade-offs
    ├── structure.md          # target repo layout (PROPOSED until code exists), naming conventions
    ├── data-model.md         # Mermaid ER, every table and why it exists, keys, uniques, indexes by query, RLS per table, retention, outbox, dead letters
    ├── integrations.md       # per source/service: API, auth, scopes, quotas, price, terms, approval status, mapping, failure modes, verified date
    ├── design-system.md      # Quartz rules + the three-layer setup in §9a, Quartz source SHA + install/update procedure, Murmur component catalogue and meaning map, all UI states incl. degraded, WCAG 2.2 AA, light + dark
    ├── development.md        # prerequisites, env var names (never values), the `verify` command, local sandbox + seed data, git/PR/preview flow, Claude Code setup (§11a), conventions; commands [OPEN] until the stack exists
    ├── testing.md            # pyramid, evaluation set + precision/recall method, adapter contract tests on recorded fixtures, fault-injection tests, RLS tests, migration tests, load test, quality gates per phase
    ├── security.md           # threat model (STRIDE-lite), auth, RLS, secrets, token encryption, rate limits, prompt injection, audit log, incident steps
    ├── privacy.md            # data inventory (data, purpose, source, retention, processor), consent, export, deletion, AI processing
    ├── operations.md         # environments, deploy, SLOs + error-budget policy, monitoring and alerts, runbooks per alert, backups + restore drill log, cost caps
    ├── risks.md              # register: id, risk, likelihood, impact, mitigation, owner, status
    ├── releases.md           # versioning, checklist, expand/contract migrations, feature flags, rollback, breaking-change policy
    ├── handoff.md            # current state, open decisions, blockers, the next T-### with the exact prompt to start it, verification commands
    ├── ai-workflow.md        # the loop in §11, context-loading order per task type, prompt templates, review + handoff procedure
    └── decisions/
        ├── README.md         # ADR index with status
        ├── ADR-000-template.md
        └── ADR-001…          # one per decision: D1–D6 first, then Supabase, Claude API, Quartz, modular monolith, adapter interface, job runner, outbox, …
```

**Rules for every document**
- One source of truth per fact. Link to it, don't repeat it.
- If a document has nothing verified yet, write a short **stub**: its purpose, the decisions it waits on, and its `[OPEN]` items. Never write generic filler.
- IDs must trace end to end: REQ/NFR → FEAT → phase → test.
- Use examples, schemas and diagrams wherever they remove ambiguity, and nowhere else.

**`architecture.md` must include a failure-mode table.** Rows are the stages: collect, normalise, dedupe, score, AI, deliver, auth and database. Columns are: failure, detection, user impact, automatic recovery, manual runbook.

**AGENTS.md must say, in order:**
1. Read this file, then docs/README.md, then docs/handoff.md, then the docs relevant to the task.
2. Follow the documented architecture.
3. Work on one task (T-###) from `handoff.md` at a time, on its own branch, with one pull request per task. Make the smallest complete change.
4. Run `verify` before declaring anything done. Until `verify` exists, run the checks listed in `handoff.md`. Never fake or skip results.
5. Work only against the local or dev sandbox. Never run against production data or keys.
6. Keep R1–R9 green. Never bypass RLS, idempotency, the outbox or spend caps.
7. Treat post content as untrusted input.
8. UI comes only from Quartz and `components/murmur/`. Never edit Quartz's installed files (`components/quartz/**`, `lib/quartz/**`). Never use raw colours or sizes. Look changes go in the theme file, product meanings in layer 3 (see design-system.md).
9. Stay on free tiers. A paid service or upgrade needs an ADR with a measured trigger.
10. Update the affected docs, and add an ADR for any significant decision.
11. Never invent requirements or silently change scope.
12. Update handoff.md at the end of every substantial session.

## 9a. Design system: Quartz, changed in one place

Quartz is **the** design system: CONFIRMED by the founder. Record it in an ADR. Its tokens and components are the source of truth for every visual value. The pitch's green-on-charcoal look and its hex colours are **superseded**: never carry them into the docs or the code.

**Why Quartz.** Its "List and detail" page shell is Murmur's inbox with the post pane beside it. It ships the Table, Filter bar, Status, Badge, Chart, Empty state, Skeleton and Toast components that Murmur's screens need, and its own ESLint rules enforce tokens-only.

**Install it in Phase 1, not now.** T-001 runs the official install, then commits the result:
```bash
npx shadcn@latest add https://design.how/r/quartz/theme.json   # tokens, styles and the Quartz skill
npx shadcn@latest add https://design.how/r/quartz/lint.json    # the Quartz ESLint rules
npx shadcn@latest add https://design.how/r/quartz/<component>.json   # one per component used
```
Write these exact steps into `design-system.md`. Also record:
- The source URLs.
- The `arla6ka/design.how` SHA the docs were based on.
- The licence: MIT, Arlan Marat (`arla6ka/design.how`), CONFIRMED. Keep the copyright notice with the installed files.
- The fonts Quartz needs: read them from its `tokens.css` and `base.css`, never from memory.

**Goal: one change, applied everywhere.** The design must let the founder restyle or update Murmur by editing **one place**, never by hunting through screens. Write `design-system.md` around three layers. Each layer may use only the layer beneath it:

| Layer | Lives in | Owns | Changed when |
|---|---|---|---|
| 1. Quartz (upstream) | `components/quartz/**`, `lib/quartz/**`, its styles and lint config | Tokens, components, blocks, lint | Quartz releases an update. **Never edit it in place.** |
| 2. Murmur theme | one file, e.g. `styles/murmur-theme.css`, imported after Quartz | Overrides of Quartz's **role** tokens only. The site's "Customize" control suggests theming is supported, but no documented method exists yet: check `tokens.css` and record the method [OPEN]. Empty until needed. | The founder changes the look |
| 3. Murmur components | `components/murmur/` | Product pieces built from Quartz (score cell, bucket label, signal bar, post row, source-health status, degraded alert), plus **one meaning map** from product terms to Quartz variants | The product changes |
| Screens | app routes | Layout and data only. They compose layer 3 and Quartz components. | Features change |

**The meaning map follows Quartz's rules.** Decide it once, in layer 3, and record it in `design-system.md`:
- **Warm is trouble.** Amber and red mean only warn and fail, and Murmur uses them for **system** trouble: a source down, an AI failure, a send failure, a spend cap reached. A complaint or churn-risk post is not a failure, so it gets a **kind** word, not red.
- **A kind is a word.** Quartz's five muted kind hues name categories through `<Badge kind>`, never a filled region. They map to the five intent labels (D3).
- **Act now, Review and FYI.** Show them with a bucket label, rank order and the score in data type (tabular figures), not with colour. Describe exactly how in `design-system.md`.
- Sentence case, plain labels, verb plus object on every action.

**Rules that keep it seamless.** Copy these into `design-system.md` and AGENTS.md:
- No hex, rgb, arbitrary px, raw font or one-off shadow outside Quartz and the theme file. Screens use Quartz role classes and the components only.
- A product meaning is defined **once**, in layer 3's meaning map, and imported everywhere else.
- **A missing component is composed in layer 3, never inline in a screen.** Use Quartz's "Coverage gaps" stand-ins first. Quartz's rule "stop and say so when a component or token is missing" still applies: name the gap in `handoff.md`.
- **Don't fork Quartz.** If Quartz itself needs a fix, report it upstream (`arla6ka/design.how`) and wait for the fix, then re-install. Any local patch is a last resort: keep it in a list in `design-system.md` and re-apply it after each update.
- **Updating Quartz is one procedure.**
  1. Re-run the shadcn installs with overwrite.
  2. Review the git diff of layer 1 only.
  3. Run the Quartz lint and `verify`, and fix layer 3 if needed.
  4. Render the key screens at 390 and 1280 px, in light and dark.
  5. Record the new date and SHA.
- **Enforce, don't trust.** `verify` and CI run the Quartz lint (`npx eslint -c quartz.eslint.config.mjs .`). It is the no-raw-values check.

From Quartz's own rules, which `design-system.md` must carry:
- Components first.
- The `quartz` class on `<body>` with `QuartzPortalProvider` inside it.
- Tokens by role only.
- Kind is a word.
- Warm is trouble.
- Grey fields, not lines.
- Keyboard and accessible names.
- Ask before anything destructive.
- Sentence case.
- No decoration: no shadows on flat things, gradients, glass, pills, side bars or looping motion.
- Stop when something is missing.
- The page shell (sidebar, top bar, the list page and the list-and-detail layout).
- The anti-slop and reject lists.
- Dark mode via `data-theme="dark"`. Quartz doesn't follow the system setting on its own, so Murmur sets it before the first paint, with a manual override (D6).

Quartz lists coverage gaps. Note which of them Murmur hits, and give each one a layer-3 component.

## 10. Roadmap phases

Write `docs/roadmap.md`. For each phase, give:
- Objective, scope and explicit exclusions.
- Deliverables, and the REQ/NFR IDs covered.
- Dependencies, tests and risks.
- The exit gate, and the evidence required to pass it.

Advance a phase when its quality, reliability and validation gates are met, not when its features exist.

**Task list (this is what makes vibe coding work).** Break the current phase and the next one into numbered tasks, T-001, T-002 and so on, in build order. Size each task for **one session and one pull request**. Each task lists:
- Its REQ/NFR/FEAT IDs.
- The files or modules it touches.
- What it depends on.
- A **done-check**: the command or click-path that proves it works.

The first Phase 1 tasks are the app skeleton with the Quartz install (T-001, §9a), then the setup in §11a. Later phases get their tasks when the previous phase closes, so the list never goes stale.

- **Phase 0: Discovery and validation.** This is founder work; the docs supply the plan.
  - ICP, pain, willingness to pay, alternatives.
  - Access applications to Reddit, Meta, LinkedIn and TikTok go in now, because approvals are the biggest schedule risk.
  - A labelled seed evaluation set.
- **Phase 1: Foundation.**
  - Repo, stack ADRs, Auth, tenant model.
  - Migrations, RLS with tests (R1), CI with quality gates.
  - Install Quartz (T-001, §9a): theme, lint, the components the first screens need, `body.quartz` with `QuartzPortalProvider`, and the page shell. Add the empty theme file and the first `components/murmur/` pieces with the meaning map. CI runs the Quartz lint.
  - Free-stack setup: a Vercel Hobby project, a Supabase Free project, Resend free and GitHub Actions.
  - Structured logging, environments, and backups set up to whatever the free tier allows (R2). The gap is recorded in an ADR.
- **Phase 2: Listening engine.**
  - The adapter interface and HN + RSS adapters.
  - Raw payload storage, normalise, dedupe, stories.
  - Locked scheduled runs, retries, dead letters.
  - Source health, the canary Topic, freshness SLI (R3, R4, R6).
- **Phase 3: Core product.**
  - Topics, rules scoring, AI labels with validation and fallback, buckets.
  - Ranked inbox, post detail, why and next step.
  - Stored feedback, spend caps (R8), reproducible scores (R9).
- **Phase 4: Beta.**
  - Outbox alerts and digest (R5), weekly insights.
  - YouTube and Bluesky, plus Reddit if approved.
  - Weight learning, 5–10 beta teams, all metrics and SLIs live.
  - The first restore drill passes.
- **Phase 5: Commercial readiness.**
  - Security and privacy review, a load test at the target volume, SLOs (R7).
  - Error-budget policy in force, billing [OPEN], onboarding, support, production deploy.
- **Phase 6: Expansion.** Paid add-on sources, benchmarks, smarter starts. Each needs validation evidence first.
- **Phase 7: Publishing.** Account connections, token refresh, drafts, approval, an idempotent publish queue, results, and targeting where networks support it.

Security, privacy, testing and observability **start in Phase 1.**

**Gate hypotheses** go in `metrics.md` and `validation.md`. None of them is achieved yet:
- ≥7/10 Act now posts marked useful.
- Freshness under 3 h.
- Topic setup under 5 minutes.
- Under $1 per user per month.

Also define:
- Time to first useful post.
- Second-Topic rate.
- WAU.
- Precision and false-positive rate on the evaluation set.
- Recall, from a labelled sample, not from clicks.
- Lead conversations.
- 4-week retention.
- AI cost per Topic.
- Source uptime.
- Ingestion failures.

Never claim product-market fit from the beta.

## 11. Implementation loop (write this into ai-workflow.md)

1. Load context: AGENTS → README → handoff → relevant docs. Take the next T-### from handoff.
2. Create the task's branch, then read the code you will touch.
3. Name the REQ/NFR/FEAT IDs, the acceptance criteria and the done-check.
4. Write a short plan, including what could fail and how you'll test it.
5. Build that one task.
6. Run `verify`: type check, the Quartz lint, the unit, contract, RLS and failure-path tests.
7. Check the real UI, locally or on the Vercel preview: loading, empty, error, degraded and success states, keyboard use, 390 and 1280 px, dark and light.
8. Fix regressions until `verify` is green.
9. Update the docs and ADRs, then open the pull request with the done-check result.
10. Update handoff.md: mark the task done, then name the next T-### and give the exact prompt to start it.

Never mix loosely related features in one change. A feature is not done when its code exists. It is done when its tests, including its failure paths, pass.

## 11a. Vibe-coding setup (documented now, built as the first Phase 1 tasks)

Write each item into `development.md` and `ai-workflow.md`, and give each one a T-### task. **Verify every Claude Code feature named here against its docs (§5).**
1. **One `verify` command.** A single script runs the type check, the Quartz lint (which is the no-raw-values check) and the tests, with no flags or options. `verify` must pass before a task counts as done, both locally and in CI.
2. **Quartz as a Claude Code skill.** Quartz's theme install brings its skill. Confirm it lands where Claude Code discovers skills (`.claude/skills/quartz/`). If it doesn't, link it there; keep one copy only. Claude Code then loads Quartz's rules automatically during UI work.
3. **A safe sandbox.**
   - Local Supabase through the CLI, or a second free dev project if Docker isn't an option. Record the choice in an ADR.
   - A seed script with fake tenants and Topics.
   - Recorded source responses, so tests never call real APIs.
   - `.env.example` lists the variable names. Real `.env*` files are git-ignored.
   - Production keys never live on the founder's laptop sessions.
4. **Guardrails while the agent edits.** These live in `.claude/settings.json`:
   - A hook that runs lint and the type check on edited files after each edit.
   - A permission allowlist for the project's safe commands: `verify`, tests, local Supabase and git read commands.
   - Destructive commands and anything touching production stay prompt-only.
5. **Git and previews.**
   - One branch and one pull request per T-###, with a small commit per working step, so any bad session is one revert away.
   - `main` is protected: CI's `verify` must be green before merging.
   - Every pull request gets a Vercel Hobby preview link wired to the dev database, never production. The founder clicks through it before merging.

## 12. Verify before finishing

Run these checks, and report the actual results:
- Every relative link in `AGENTS.md`, `CLAUDE.md` and `docs/**` resolves. Check with a script.
- Every REQ/NFR is in at least one FEAT and one phase. Every P0 item has acceptance criteria. Each of R1–R9 has an SLI, a target and a named test.
- The failure-mode table covers every pipeline stage.
- Every `[OPEN]` item appears in `handoff.md`. Every external fact has a URL and a checked date, or is marked UNVERIFIED.
- `AGENTS.md` is 60 lines or fewer, and `CLAUDE.md` imports it.
- No two docs contradict each other on weights, thresholds, sources, phases, SLO targets or the stack.
- `design-system.md` names the Quartz repo SHA you read, the exact install and update commands, and the Murmur meaning map with its `[OPEN]` items.
- No doc carries a raw hex value, and none mentions the pitch's old palette as current.
- `roadmap.md` has a T-### list for Phases 1 and 2. Every task has IDs, files, dependencies and a done-check, and T-001 is the Quartz install, followed by the §11a items. `handoff.md` names T-001 and gives the exact prompt to start it.
- Every paid service has an ADR with an upgrade trigger. Each of R1–R9 says whether it holds on the free stack.
- You created no application code, dependencies, migrations or commits.

## 13. Final report (in chat, concise)

1. The tree of docs you created.
2. Key decisions, with ADR links.
3. The scope of Phase 1, confirmed.
4. Open decisions needing the founder, each with your recommendation.
5. The R1–R9 targets: which ones hold on the free stack, and which still need founder input.
6. The Quartz SHA you read, the proposed meaning map, and the free-stack limits that shape the design.
7. The results of the §12 checks.
8. The recommended first implementation task, with its IDs.
9. The exact prompt to paste into the next coding session.

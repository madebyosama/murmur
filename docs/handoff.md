# Handoff

The state of the project for the next session. **Update this at the end of every substantial
session** (AGENTS.md rule 12).

## Current state (2026-12-14)

- **Phase:** documentation complete; Phase 0 (founder) and Phase 1 (build) can start.
- **Code:** none. No dependencies, schema, migrations or app. Quartz is **not installed** yet.
- **Docs:** this `docs/` set, `AGENTS.md`, `CLAUDE.md` (imports AGENTS.md), and 21 ADRs plus a template (D1–D6
  accepted, ADR-007 and ADR-021 accepted, the rest proposed).
- **Quartz:** documentation based on `arla6ka/design.how` at
  `1ce5304466db2ba47a7a7524603e86df77c702bd` ([design-system.md](design-system.md)).
- **Measured numbers:** none.

## Next task

**T-001: App skeleton and Quartz install** (FEAT-002, NFR-010). Full row in
[roadmap.md](roadmap.md#phase-1-tasks).

Exact prompt to start it:

```text
Read AGENTS.md, docs/README.md and docs/handoff.md, then docs/design-system.md, docs/structure.md
and the T-001 row in docs/roadmap.md.
Do T-001: App skeleton and Quartz install (FEAT-002, NFR-010).
Create branch t-001-app-skeleton. Create the Next.js App Router app in the repo root (TypeScript
strict, Tailwind v4, the @/ alias, shadcn init). Then run the Quartz installs exactly as written
in docs/design-system.md: theme.json, lint.json, then one shadcn add per component listed in the
T-001 row. Wire the root layout: import '@/components/quartz/styles.css' as its own import,
<body className="quartz"> with QuartzPortalProvider and one Toaster inside, then
styles/murmur-theme.css (empty). Build the page shell from the Quartz skill. Create
components/murmur/meaning.ts with the meaning map from design-system.md. Don't edit any installed
Quartz file. Check whether the registry provides a Sidebar component (OD-18); if not, stop that
part and record it here. Confirm where the skill files landed (.claude/skills/quartz and
.agents/skills/quartz) and record it.
Done-check: `npm run build` succeeds; `npx eslint -c quartz.eslint.config.mjs .` exits 0;
`npm run dev` renders the shell at 390 and 1280 px; `git diff --stat` shows Quartz files only as
added. Paste the real output of each. Update docs/structure.md, docs/development.md (commands) and
this file, then open one PR.
```

After T-001: T-002 (`verify` and CI), T-003 (Claude Code guardrails), T-004 (local sandbox),
T-005 (environments and previews).

## Verification commands

`npm run verify` doesn't exist until T-002. Until then, run:

| Check | Command |
|---|---|
| Build | `npm run build` |
| Quartz lint (no raw values) | `npx eslint -c quartz.eslint.config.mjs .` |
| Type check | `npx tsc --noEmit` |
| No Quartz files edited | `git diff --stat main -- components/quartz lib/quartz quartz.eslint.config.mjs .claude/skills/quartz` shows only additions from the installer |
| No secrets staged | `git diff --cached --name-only` contains no `.env` file other than `.env.example` |

## Open decisions

The founder decides each. Every `[OPEN]` in the docs points to one of these.

| ID | Decision | Recommendation | Why | Alternatives |
|---|---|---|---|---|
| OD-01 | Timeline: 8 weeks vs 16 weeks vs ~40 days | **Gated phases, no dates** ([roadmap.md](roadmap.md)) | No estimate is evidence-based; Claude Pro limits are unpublished; approvals are outside our control | Pick a date and cut scope to fit it |
| OD-02 | Running cost: $870 vs $880 vs $550 at 1,000 users | **Use the rebuilt, estimated model** in [operations.md](operations.md#cost-model-estimated) (AI ≈ $0.95–2.37 per user) and measure in the beta | The pitch figures disagree and weren't built from current prices | Keep a pitch figure as a placeholder |
| OD-03 | Table count: 6, 7 or 10 | **Accept the derived 26 (Phases 1–4) + 3 (Phase 7)** ([data-model.md](data-model.md)) | Each table has a stated reason tied to a requirement or R1–R9 | Merge tables (fewer, wider) at the cost of clarity |
| OD-04 | When to move from Vercel Hobby to Pro ($20/month) | **Before the first external beta workspace (Phase 4 entry)** | Vercel's terms limit Hobby to "personal or non-commercial use"; a beta for businesses is arguably commercial even if free | At the first paying customer or public launch (cheaper, more terms risk) |
| OD-05 | Customer pricing | **Decide after the Phase 0 interviews** (H-007) | No gross-margin metric is possible without it, but a guess now isn't evidence | Set a placeholder price now and test it in interviews |
| OD-06 | Billing provider | **Decide in Phase 5** with the pricing model | Depends on pricing, tax handling and markets | A merchant of record vs a payment processor (compare in an ADR then) |
| OD-07 | Who labels the evaluation set | **The founder, plus a second labeller on a 50-post overlap** | Agreement score shows whether labels are reliable | Paid annotators; beta users |
| OD-08 | Retention of author handles | **Keep with the post (90 days; YouTube 30), never copy into aggregates** | Needed for context and dedupe; minimised by expiry | Hash handles; drop them entirely |
| OD-09 | Support channel (and privacy contact) | **One email address on the Murmur domain**, answered by the founder; stated hours | Free, simple, works for beta | Shared Slack channel per beta team; a help desk tool (paid) |
| OD-10 | Batch vs synchronous AI | **Batch for labels and insights; synchronous only for Act now explanations** | Batch is 50% cheaper; only explanations are latency-sensitive; alerts don't wait for AI | All synchronous (faster, about 2× label cost); explanations by Batch (cheaper, slower why lines) |
| OD-11 | Supabase Pro at Phase 4 entry, and the R2 target (RPO ≤ 24 h) | **Yes: Pro ($25/month) at Phase 4 entry; RPO 24 h with daily backups; no PITR** | Free has no backups and pauses after a week idle; beta users need R2 and R4 | Stay Free with manual dumps (R2 not met); add PITR ($100/month) |
| OD-12 | How layer 2 overrides Quartz tokens | **Override existing channel/role tokens under Quartz's own light and dark selectors in `styles/murmur-theme.css`; keep it empty until needed** | Quartz documents no theming method; this changes one file and survives updates | Wait for Quartz to document "Customize" |
| OD-13 | "Asking for help" as a sixth intent label | **Add `question` as a sixth label with no kind hue (plain badge word)** after the evaluation set shows it matters | D3 fixes five hued labels; a plain word doesn't break that | Fold into `buying`/`none` (current default) |
| OD-14 | Sign-in method | **Email magic link** | No passwords to store; Supabase Auth supports it (details UNVERIFIED); Auth email deliverability may need Resend as SMTP (verify in T-009) | Email + password; Google sign-in |
| OD-15 | Raw payload retention | **30 days** | Replay window for fixes while protecting the 500 MB Free DB | 7 days (smaller); 90 days (longer replay, more storage) |
| OD-16 | Branch protection on a private Free GitHub repo | **Check in T-005; if unavailable, use a public repo or GitHub's paid plan via an ADR** | GitHub's docs page didn't say which plans include it | Rely on the founder never merging red (weak) |
| OD-17 | Who may delete a Topic | **Any member** (owners can restore from audit) | Small teams; Topics are shared work | Owners only |
| OD-18 | Where Quartz's Sidebar comes from | **Find it in the registry in T-001; if missing, compose a layer-3 stand-in and report upstream** | `SKILL.md`'s page shell names Sidebar, but its component list doesn't | Use shadcn's own sidebar themed by Quartz tokens (risk: not Quartz-reviewed) |
| OD-19 | Use Google News RSS at all | **Yes, behind a flag, storing headline, link and source only** | Useful for brand news; no official docs, so it may break or be disallowed | Publisher RSS feeds only |
| OD-20 | Toolchain details: schema library, test runners, exact Supabase CLI commands | **Decide in T-001 to T-004** (ASSUMED zod, Vitest, Playwright) and record in development.md | Small, reversible choices best made with the code | Decide now without the code |

## Blockers and unverified facts

Nothing blocks T-001. These need checking before the task named:

| Fact (UNVERIFIED) | Before |
|---|---|
| Sidebar component source (OD-18); `~/` registry targets resolve to the project root | T-001 |
| PostToolUse exit-code 2 behaviour | T-003 |
| Supabase CLI migration and seed commands; `pg_net`, `pg_trgm`, `pg_cron` on Free; Free log retention; what keeps a Free project awake | T-004 |
| Branch protection on private Free repos (OD-16) | T-005 |
| HN Algolia rate limit and error shapes | T-017 |
| Bluesky search API; Reddit terms; YouTube error shapes | Phase 4 planning |
| GDPR and ICO texts (fetch failed) | Before the Phase 4 beta ([privacy.md](privacy.md)) |

## Quartz gaps found

| Gap | Layer-3 answer | Status |
|---|---|---|
| Sidebar (OD-18) | TBD in T-001 | Open |
| Retry for a failed job row | `ReplayButton` (Quartz's stand-in) | Planned (T-026) |
| Score cell, signal breakdown | `ScoreCell`, `SignalBreakdown` | Planned (Phase 3) |

## Session log

| Date | Session | Done | Next |
|---|---|---|---|
| 2026-12-14 | Documentation bootstrap | All docs and ADRs; research recorded with URLs; Quartz SHA recorded | T-001 |

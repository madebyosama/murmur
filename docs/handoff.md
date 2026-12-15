# Handoff

The state of the project for the next session. **Update this at the end of every substantial
session** (AGENTS.md rule 12).

## Current state (2026-12-15)

- **Phase:** Phase 1 in progress. The open PRs form a stack: #1 (T-001) → #2 (T-002) →
  T-003 on `t-003-guardrails`. Merge them in order, rebasing each onto `main` after the one below
  it merges.
- **Code:** Next.js 16.5.1 App Router app (TypeScript strict, Tailwind v4, Node 26 in `.nvmrc`); Quartz
  theme, lint and 25 components installed untouched; root layout wired; `AppShell` (top bar, no
  sidebar) and `meaning.ts` in `components/murmur/`; one page, `/`, an empty Inbox. `npm run verify`
  (type check, Quartz lint, project lint, Vitest) and CI (`verify`, `npm audit`, gitleaks). One
  unit test: each intent has its own hue (D3). Claude Code guardrails: `.claude/settings.json`
  (allow/ask/deny) and a PostToolUse hook that Quartz-lints each edited file. No schema, migrations
  or auth yet.
- **Docs:** this `docs/` set, `AGENTS.md`, `CLAUDE.md` (imports AGENTS.md), and 21 ADRs plus a template (D1–D6
  accepted, ADR-007 and ADR-021 accepted, the rest proposed).
- **Quartz:** installed from the design.how registry on 2026-12-14. `SKILL.md` is byte-identical to
  the copy read at `1ce5304466db2ba47a7a7524603e86df77c702bd`; the registry serves no SHA, so the
  exact source commit of the other files is UNVERIFIED ([design-system.md](design-system.md)).
- **Repo:** `madebyosama/murmur` is **public** and personal (checked 2026-12-15), so gitleaks needs
  no licence. OD-16 asks about private repos; it stays open for T-005.
- **Carried forward:** TST-150's client-bundle check (no server env var names in the bundle) has
  nothing to check until T-004 adds the first server env vars; add it then.
- **Measured numbers:** none.

## Next task

**T-004: Local sandbox.** Full row in [roadmap.md](roadmap.md#phase-1-tasks). Needs T-003 merged
first, and Docker (or another container manager) running locally.

Exact prompt to start it:

```text
Read AGENTS.md, docs/README.md and docs/handoff.md, then docs/development.md,
docs/decisions/ADR-015-local-sandbox.md, docs/integrations.md#supabase, docs/data-model.md and the
T-004 row in docs/roadmap.md.
Do T-004: Local sandbox.
Create branch t-004-local-sandbox from main. Install the Supabase CLI (record how in development.md), run
`supabase init`, and start the local stack. Confirm the UNVERIFIED CLI commands (db reset, migration
new, gen types) and whether pg_net, pg_trgm and pg_cron are available, with doc URLs, and record
them in integrations.md. Add supabase/seed.sql (workspaces A and B, a@test, b@test, a member of A,
one Topic of each kind, the canary workspace; only as far as tables exist), `npm run gen:types`
and .env.example with names only. Also add the TST-150 bundle check (no server env var names in the
client bundle) to CI, and the new commands to the allow list in .claude/settings.json.
Done-check: `supabase start` then the reset command loads the seed; `npm run gen:types` writes
types; `git check-ignore .env.local` prints it; `npm run verify` passes. Paste the real output.
Update docs/development.md and this file, then open one PR.
```

After T-004: T-005 (environments and previews), T-006 (theme, including dark mode: the shell is
light-only until then), T-007 (tenancy schema).

## Verification commands

`npm run verify` runs the type check, Quartz lint, project lint and unit tests, stopping at the
first failure. CI also runs `npm audit --audit-level=high` and gitleaks. By hand, also check:

| Check | Command |
|---|---|
| Build | `npm run build` |
| No Quartz files edited | `git diff --stat main -- components/quartz lib/quartz quartz.eslint.config.mjs .claude/skills/quartz` is empty |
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
| OD-12 | How layer 2 overrides Quartz tokens | **Override existing channel/role tokens under Quartz's own light and dark selectors in `styles/murmur-theme.css`; keep it empty until needed** | Quartz documents no theming method, though the installed `tokens.css` calls itself "the one file to retune" (found in T-001), which clashes with never editing Quartz files; this changes one file and survives updates | Wait for Quartz to document "Customize" |
| OD-13 | "Asking for help" as a sixth intent label | **Add `question` as a sixth label with no kind hue (plain badge word)** after the evaluation set shows it matters | D3 fixes five hued labels; a plain word doesn't break that | Fold into `buying`/`none` (current default) |
| OD-14 | Sign-in method | **Email magic link** | No passwords to store; Supabase Auth supports it (details UNVERIFIED); Auth email deliverability may need Resend as SMTP (verify in T-009) | Email + password; Google sign-in |
| OD-15 | Raw payload retention | **30 days** | Replay window for fixes while protecting the 500 MB Free DB | 7 days (smaller); 90 days (longer replay, more storage) |
| OD-16 | Branch protection on a private Free GitHub repo | **Check in T-005; if unavailable, use a public repo or GitHub's paid plan via an ADR** | GitHub's docs page didn't say which plans include it | Rely on the founder never merging red (weak) |
| OD-17 | Who may delete a Topic | **Any member** (owners can restore from audit) | Small teams; Topics are shared work | Owners only |
| OD-18 | Where Quartz's Sidebar comes from | **Not in the registry (checked in T-001). Keep the layer-3 `AppShell` stand-in without a sidebar; add navigation in layer 3 when Phase 2 screens need it, and report the gap upstream** | `SKILL.md`'s page shell names Sidebar, but its component list doesn't | Use shadcn's own sidebar themed by Quartz tokens (risk: not Quartz-reviewed) |
| OD-19 | Use Google News RSS at all | **Yes, behind a flag, storing headline, link and source only** | Useful for brand news; no official docs, so it may break or be disallowed | Publisher RSS feeds only |
| OD-20 | Toolchain details: schema library, test runners, exact Supabase CLI commands | **Decide in T-001 to T-004** (Vitest decided in T-002; ASSUMED zod, Playwright) and record in development.md | Small, reversible choices best made with the code | Decide now without the code |

## Blockers and unverified facts

Nothing blocks T-004 except merging PRs #1, #2 and T-003. These need checking before the task named:

| Fact (UNVERIFIED) | Before |
|---|---|
| Supabase CLI migration and seed commands; `pg_net`, `pg_trgm`, `pg_cron` on Free; Free log retention; what keeps a Free project awake | T-004 |
| Branch protection on private Free repos (OD-16) | T-005 |
| HN Algolia rate limit and error shapes | T-017 |
| Bluesky search API; Reddit terms; YouTube error shapes | Phase 4 planning |
| GDPR and ICO texts (fetch failed) | Before the Phase 4 beta ([privacy.md](privacy.md)) |

## Quartz gaps found

| Gap | Layer-3 answer | Status |
|---|---|---|
| Sidebar (OD-18) | Not in the registry (83 items, none a sidebar). `AppShell` in layer 3: Quartz's top bar and list container, no sidebar. Navigation arrives with the screens that need it | Stand-in built; report upstream |
| Retry for a failed job row | `ReplayButton` (Quartz's stand-in) | Planned (T-026) |
| Score cell, signal breakdown | `ScoreCell`, `SignalBreakdown` | Planned (Phase 3) |

## Session log

| Date | Session | Done | Next |
|---|---|---|---|
| 2026-12-14 | Documentation bootstrap | All docs and ADRs; research recorded with URLs; Quartz SHA recorded | T-001 |
| 2026-12-14 | T-001 | App skeleton, Quartz installed, layout, `AppShell`, `meaning.ts`; OD-18 answered (no Sidebar); skill paths confirmed; project ESLint ignores layer 1 (Quartz's own lint covers it) | T-002 |
| 2026-12-15 | T-002 | `npm run verify`, Vitest with one real test, CI (verify, npm audit, gitleaks); `@types/node` raised to 26 to match `.nvmrc` (Vitest's peer range); `.DS_Store` untracked | T-003 |
| 2026-12-15 | T-003 | `.claude/settings.json` (allow only commands that exist; ask for push and deploys; deny `.env` reads); `scripts/hook-check.sh` Quartz-lints each edited file (type check left to `verify`); PostToolUse exit 2 confirmed; `.claude/settings.local.json` git-ignored | T-004 |

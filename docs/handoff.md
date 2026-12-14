# Handoff

The state of the project for the next session. **Update this at the end of every substantial
session** (AGENTS.md rule 12).

## Current state (2026-12-14)

- **Phase:** Phase 1 in progress; T-001 done on branch `t-001-app-skeleton`.
- **Code:** Next.js 16.5.1 App Router app (TypeScript strict, Tailwind v4, Node 26 in `.nvmrc`); Quartz
  theme, lint and 25 components installed untouched; root layout wired; `AppShell` (top bar, no
  sidebar) and `meaning.ts` in `components/murmur/`; one page, `/`, an empty Inbox. No schema,
  migrations, auth or tests yet.
- **Docs:** this `docs/` set, `AGENTS.md`, `CLAUDE.md` (imports AGENTS.md), and 21 ADRs plus a template (D1–D6
  accepted, ADR-007 and ADR-021 accepted, the rest proposed).
- **Quartz:** installed from the design.how registry on 2026-12-14. `SKILL.md` is byte-identical to
  the copy read at `1ce5304466db2ba47a7a7524603e86df77c702bd`; the registry serves no SHA, so the
  exact source commit of the other files is UNVERIFIED ([design-system.md](design-system.md)).
- **Measured numbers:** none.

## Next task

**T-002: One `verify` command and CI** (NFR-011, TST-140, TST-150). Full row in
[roadmap.md](roadmap.md#phase-1-tasks). T-001's pull request must be merged first.

Exact prompt to start it:

```text
Read AGENTS.md, docs/README.md and docs/handoff.md, then docs/testing.md, docs/development.md and
the T-002 row in docs/roadmap.md.
Do T-002: One verify command and CI (NFR-011, TST-140, TST-150).
Create branch t-002-verify-ci from main. Add `npm run verify`: tsc --noEmit, then
`eslint -c quartz.eslint.config.mjs .`, then `eslint .`, then Vitest (install it; one placeholder
test). Add .github/workflows/ci.yml running verify on every pull request and on main with Node from
.nvmrc, plus a secret scan and a dependency scan where high and critical findings fail the build.
Use only free GitHub features (ADR-021).
Done-check: `npm run verify` exits 0 locally; the PR shows the CI check green; a throwaway commit
with a raw colour in a component makes CI fail (then drop it). Paste the real output of each.
Update docs/development.md and docs/testing.md and this file, then open one PR.
```

After T-002: T-003 (Claude Code guardrails), T-004 (local sandbox), T-005 (environments and
previews), T-006 (theme, including dark mode: the shell is light-only until then).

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
| OD-12 | How layer 2 overrides Quartz tokens | **Override existing channel/role tokens under Quartz's own light and dark selectors in `styles/murmur-theme.css`; keep it empty until needed** | Quartz documents no theming method, though the installed `tokens.css` calls itself "the one file to retune" (found in T-001), which clashes with never editing Quartz files; this changes one file and survives updates | Wait for Quartz to document "Customize" |
| OD-13 | "Asking for help" as a sixth intent label | **Add `question` as a sixth label with no kind hue (plain badge word)** after the evaluation set shows it matters | D3 fixes five hued labels; a plain word doesn't break that | Fold into `buying`/`none` (current default) |
| OD-14 | Sign-in method | **Email magic link** | No passwords to store; Supabase Auth supports it (details UNVERIFIED); Auth email deliverability may need Resend as SMTP (verify in T-009) | Email + password; Google sign-in |
| OD-15 | Raw payload retention | **30 days** | Replay window for fixes while protecting the 500 MB Free DB | 7 days (smaller); 90 days (longer replay, more storage) |
| OD-16 | Branch protection on a private Free GitHub repo | **Check in T-005; if unavailable, use a public repo or GitHub's paid plan via an ADR** | GitHub's docs page didn't say which plans include it | Rely on the founder never merging red (weak) |
| OD-17 | Who may delete a Topic | **Any member** (owners can restore from audit) | Small teams; Topics are shared work | Owners only |
| OD-18 | Where Quartz's Sidebar comes from | **Not in the registry (checked in T-001). Keep the layer-3 `AppShell` stand-in without a sidebar; add navigation in layer 3 when Phase 2 screens need it, and report the gap upstream** | `SKILL.md`'s page shell names Sidebar, but its component list doesn't | Use shadcn's own sidebar themed by Quartz tokens (risk: not Quartz-reviewed) |
| OD-19 | Use Google News RSS at all | **Yes, behind a flag, storing headline, link and source only** | Useful for brand news; no official docs, so it may break or be disallowed | Publisher RSS feeds only |
| OD-20 | Toolchain details: schema library, test runners, exact Supabase CLI commands | **Decide in T-001 to T-004** (ASSUMED zod, Vitest, Playwright) and record in development.md | Small, reversible choices best made with the code | Decide now without the code |

## Blockers and unverified facts

Nothing blocks T-002. These need checking before the task named:

| Fact (UNVERIFIED) | Before |
|---|---|
| PostToolUse exit-code 2 behaviour | T-003 |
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

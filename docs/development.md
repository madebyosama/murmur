# Development

How to set up, run, check and ship. **Commands are `[OPEN]` until the stack exists** (OD-20):
the tasks that create each one are named, and each task updates this file.

## Prerequisites

| Tool | Why | Status |
|---|---|---|
| Node.js (LTS) and npm | Next.js app, scripts, tests | Node 26 (`.nvmrc`, T-001); npm 12 |
| A Docker-API container manager (OrbStack, Docker Desktop, Rancher Desktop, Podman or colima) | `supabase start` needs one ([integrations.md](integrations.md#supabase)) | CONFIRMED requirement |
| Supabase CLI | Local stack, migrations, types, function deploys | Installed in T-004 |
| Git and a GitHub account (personal, so Vercel Hobby can connect it) | Source control, CI | |
| Claude Code on Claude Pro | The builder ([ADR-017](decisions/ADR-017-claude-code-on-pro.md)) | |

No Docker? Use the `murmur-dev` project as the sandbox instead ([ADR-015](decisions/ADR-015-local-sandbox.md)).
That's slower and shared, so run destructive tests only locally.

## Environment variables (names only, never values)

`.env.example` lists these (T-004). Real `.env*` files are git-ignored.

| Name | Where | Secret? |
|---|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | app (browser) | No |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | app (browser) | No (RLS protects data) |
| `SUPABASE_SERVICE_ROLE_KEY` | server and Edge Functions only | **Yes** |
| `ANTHROPIC_API_KEY` | Edge Functions only | **Yes** |
| `RESEND_API_KEY` | Edge Functions only | **Yes** |
| `RESEND_WEBHOOK_SECRET` | app route handler | **Yes** |
| `TOKEN_ENCRYPTION_KEY` | Edge Functions and server (encrypts webhook URLs, later OAuth tokens) | **Yes** |
| `OPS_SLACK_WEBHOOK_URL` | Edge Functions | **Yes** |
| `OPERATOR_USER_IDS` | server | No |
| `APP_BASE_URL` | server, Edge Functions (links in alerts) | No |
| `YOUTUBE_API_KEY`, `BLUESKY_*`, `REDDIT_*` | Edge Functions (Phase 4) | **Yes** |

Local values come from `supabase start` output and test keys. **Production keys never go in a
local file or an agent session** ([security.md](security.md#secrets)).

## Commands

| Command | Does | Created by | Status |
|---|---|---|---|
| `npm run verify` | Type check, Quartz lint, lint, unit tests (Vitest); contract and database tests join when they exist ([testing.md](testing.md#the-verify-command)) | T-002 | CONFIRMED (T-002) |
| `npm run dev` | Next.js dev server on port 3000 (`-- --port N` for another) | T-001 | CONFIRMED (T-001) |
| `npm run build` | Production build | T-001 | CONFIRMED (T-001) |
| `npx eslint .` | Project lint (Next.js rules; ignores Quartz's layer-1 files, which the Quartz lint covers) | T-001 | CONFIRMED (T-001) |
| `npx eslint -c quartz.eslint.config.mjs .` | Quartz lint alone | T-001 | CONFIRMED by Quartz's lint config |
| `supabase start` / `supabase stop` | Local stack | T-004 | CONFIRMED |
| Reset local DB and seed | `supabase db reset` (UNVERIFIED) | T-004 | `[OPEN] OD-20` |
| New migration | `supabase migration new <name>` (UNVERIFIED) | T-004 | `[OPEN] OD-20` |
| `npm run gen:types` | `npx supabase gen types typescript > …` | T-004 | `[OPEN] OD-20` |
| `npm run replay -- --stage … --from … --to …` | Replay a stage | T-023 | `[OPEN] OD-20` |
| `scripts/db-dump.sh` | Manual encrypted dump | T-014 | `[OPEN] OD-20` |

## Local sandbox

- Local Supabase in Docker with `supabase/seed.sql`: two fake workspaces (A, B), users
  `a@test` / `b@test` plus a member of A, one Topic of each kind, and the canary workspace.
- Recorded source responses in `tests/fixtures/`; **tests never call real APIs.**
- Claude, Resend and Slack are faked in tests; for manual runs, dev keys with a Console spend
  limit and a test Slack channel.

## Git, pull requests and previews

- One branch and one PR per T-###; small commits per working step, so a bad session is one
  revert away.
- `main` is protected: CI's `verify` must be green before merging (availability on a private
  Free repo: `[OPEN] OD-16`; the fallback is a public status check plus the founder's rule never
  to merge red).
- Every PR gets a Vercel preview (Preview env vars → `murmur-dev`, never production). The founder
  clicks through it before merging.
- PR description: task ID, REQ/NFR/FEAT IDs, the done-check command and its real output, screen
  captures at 390 and 1280 px in both themes for UI changes, docs updated.

## CI

`.github/workflows/ci.yml` (T-002): on pull requests and pushes to `main`, two jobs:
- `verify`: Node from `.nvmrc`, `npm ci`, `npm run verify`, then `npm audit --audit-level=high`
  (the dependency scan; high and critical fail).
- `secret-scan`: gitleaks over the full history (`gitleaks/gitleaks-action`, free for personal
  accounts; an organisation-owned repo needs a free `GITLEAKS_LICENSE` secret).

Starting the local Supabase stack joins the `verify` job with T-004. Budget: GitHub Free's $12 of
compute a month (about 2,000 Linux minutes, estimated); if a run takes over 8 minutes, cache
dependencies and the Supabase images before adding anything.

## Claude Code setup

Facts verified on 2026-12-14 ([integrations.md](integrations.md#claude-code-build-tooling)).

1. **`CLAUDE.md`** contains one line, `@AGENTS.md`: Claude Code auto-loads CLAUDE.md, not
   AGENTS.md.
2. **Quartz skill:** the theme install puts it at `.claude/skills/quartz/SKILL.md`, where Claude
   Code discovers project skills and loads them by description during UI work. T-003 confirms it;
   if missing, symlink the installed folder there (Claude Code follows symlinked skill folders).
   One copy only.
3. **`.claude/settings.json`** (shared, committed), created in T-003. Target shape:

```json
{
  "permissions": {
    "allow": [
      "Bash(npm run verify)",
      "Bash(npm run test *)",
      "Bash(npm run lint *)",
      "Bash(npm run gen:types)",
      "Bash(npx eslint -c quartz.eslint.config.mjs *)",
      "Bash(supabase start)",
      "Bash(supabase stop)",
      "Bash(supabase status)",
      "Bash(git status *)",
      "Bash(git diff *)",
      "Bash(git log *)",
      "Bash(git show *)",
      "Bash(git branch *)"
    ],
    "ask": [
      "Bash(git push *)",
      "Bash(supabase db push *)",
      "Bash(supabase functions deploy *)",
      "Bash(supabase link *)",
      "Bash(vercel *)"
    ],
    "deny": [
      "Read(./.env)",
      "Read(./.env.production*)"
    ]
  },
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [{ "type": "command", "command": "scripts/hook-check.sh" }]
      }
    ]
  }
}
```

   `scripts/hook-check.sh` reads `tool_input.file_path` from the hook's stdin JSON, runs the
   Quartz lint and ESLint on that file plus the type check, and exits 2 with the errors on stderr
   so Claude sees them (exit-code behaviour for PostToolUse: verify in T-003). Rules are evaluated
   deny → ask → allow. Personal additions go in `.claude/settings.local.json` (git-ignored).
4. Anything destructive or touching production stays prompt-only. Never add production commands
   to `allow`.

## Conventions

- TypeScript `strict`; no `any` without a comment saying why.
- Validate input at every trust boundary (server actions, route handlers, job inputs, adapter
  outputs) with one schema library chosen in T-001 (`[OPEN] OD-20`; ASSUMED zod).
- Small modules; one business rule in one place (`core/domain`).
- No dead code, fake functionality or silent fallbacks. A fallback is explicit, recorded
  (`rules_only` with a reason) and visible.
- No dependency for a few lines of code.
- Every network call through `core/http` with a timeout.

# Releases

How changes reach production safely. Deploy steps: [operations.md](operations.md#deploy).

## Versioning

- The web app and jobs deploy continuously from `main`; there are no app version numbers
  before Phase 5. Each production deploy is identified by its commit SHA.
- **Versioned behaviours** (independently of deploys): `scoring_version` (`v1`, `v2`…), prompt
  versions (`label@1`, `explain@1`, `insights@1`), weight versions per Topic. Each is stored on the
  rows it produced (R9).
- From Phase 5, user-visible changes get a dated changelog entry.

## Release checklist

Before merging any PR that reaches production:
- [ ] `verify` green in CI (no release while any R1–R9 test is red).
- [ ] The done-check run and its output pasted in the PR.
- [ ] Preview clicked through by the founder (UI: 390 and 1280 px, light and dark, keyboard).
- [ ] Migrations follow expand → migrate → contract; TST-110 green.
- [ ] New behaviour that could hurt users sits behind a flag, default off in production.
- [ ] **Rollback steps written in the PR** before merging (below).
- [ ] Docs and ADRs updated; handoff.md updated.
- [ ] For scoring or prompt changes: TST-120 evaluation gate green, numbers in the PR.

## Migrations: expand, migrate, contract

A deploy never needs downtime and never breaks the running version.

1. **Expand:** add new tables, nullable columns, new indexes (`CREATE INDEX CONCURRENTLY` where
   supported), new functions. Old code keeps working.
2. **Migrate:** deploy code that writes both shapes (if needed), then backfill in bounded batches
   from a job, never in the migration itself.
3. **Contract:** in a later release, once nothing reads the old shape, drop it.

Rules: migrations are forward-only SQL files in `supabase/migrations/`; never edit an applied
migration; every migration is tested on a copy of the schema with seed data (TST-110); a risky
production migration gets a manual dump first while on the Free plan
([operations.md](operations.md#backups-and-restore-drills)).

## Feature flags

`feature_flags` table (REQ-115), read by app and jobs with a short cache. Flags gate:
- new sources: `source.<id>` (for example `source.google_news_rss`);
- scoring versions: `scoring.version`;
- prompts: `prompt.label`, `prompt.explain`, `prompt.insights`;
- kill switches: `ai.enabled` (global or per workspace), `alerts.enabled`.

Each can roll back without a deploy (TST-194). Remove a flag once its old path is deleted.

**Built in T-012.** How it works, in plain words:
- One row per flag. `workspace_id` empty means "everyone"; a row for a workspace overrides it
  there. Names are lowercase with dots, like `ai.enabled`.
- Code reads a flag with `core/flags.ts`: `createFlags(restFlagLoader(url, serviceRoleKey))`
  gives a `flag(key, workspaceId?)` function that returns `{enabled, value}`, or `null` when no
  row exists (the caller decides what "unset" means). It reads all flags at once and keeps them
  30 seconds. A job makes a new reader each run, so it sees a flip on its next run.
- To flip a flag today (until operator tooling exists), run SQL in the Supabase SQL editor, and put
  your user id in `updated_by` so the audit row names you:
  `update public.feature_flags set enabled = false, updated_by = '<your user id>', updated_at = now() where key = 'ai.enabled' and workspace_id is null;`
- Every insert, change and delete writes an `audit_log` row (`flag.created`, `flag.changed`,
  `flag.deleted`). Clients can't read or write the table at all.

## Rollback

| What changed | Rollback |
|---|---|
| App code | Redeploy the previous production deployment in Vercel (instant rollback) |
| Edge Functions | Re-deploy the previous commit's functions via the `deploy-db` workflow |
| Scoring version or prompt | Flip the flag back; replay the affected window ([RB-05](operations.md#rb-05-bad-scoring-or-prompt-release)) |
| Expand migration | Usually leave it (it's additive); fix forward |
| Contract migration | Not reversible without a backup: only ship contracts after the code using the old shape has been gone for at least one release |

## Breaking-change policy

- No breaking change to stored data without an expand → migrate → contract path.
- No change to the meaning of an existing scoring or prompt version: make a new version.
- No removal of an export field once Phase 4 starts without notice in the changelog.
- External APIs Murmur exposes: none before Phase 5.

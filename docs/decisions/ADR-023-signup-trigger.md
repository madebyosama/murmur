# ADR-023: A database trigger, not an app call, creates the workspace at sign-up

- **Status:** Accepted
- **Date:** 2026-12-18
- **Deciders:** Proposed by the T-007 session; the founder accepts by merging T-007
- **Requirements:** REQ-002, NFR-001

## Context

REQ-002: signing up creates a workspace of one with the user as owner. The plan said "a sign-up
RPC", a function the app calls after sign-up. If the app never calls it (a crash, a closed tab,
a sign-up from an invite link), the user has an account and no workspace.

## Decision

A trigger on `auth.users` (`handle_new_user`, `supabase/migrations/*_tenancy.sql`) creates the
workspace "My workspace" and the owner membership in the same transaction as the account.
There is no sign-up RPC. Clients still can't insert workspaces themselves.

## Consequences

- Every account always has a workspace, including invited people (they also join the inviting
  workspace when they accept). FEAT-001's "user with zero workspaces" can only happen after
  they leave or are removed from all of them.
- The name starts as "My workspace"; owners rename it (an `update (name)` grant).
- Seeding users (`supabase/seed.sql`) creates their workspaces too; the seed renames them.

## Alternatives considered

- Sign-up RPC called by the app: can be skipped, so REQ-002 could fail silently.

## Links

[data-model.md](../data-model.md#rls), [roadmap.md](../roadmap.md#phase-1-tasks) (T-007)

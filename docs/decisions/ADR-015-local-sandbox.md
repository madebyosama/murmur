# ADR-015: Local sandbox on the Supabase CLI (Docker); dev project as fallback

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** NFR-011; AGENTS.md rule 5

## Context

Agents must never touch production. `supabase start` needs a Docker-API container manager
(OrbStack, Docker Desktop, Rancher Desktop, Podman or colima: CONFIRMED). Supabase Free allows only
2 projects, which dev and prod use.

## Decision

The default sandbox is the local Supabase stack with `supabase/seed.sql` (fake workspaces and
Topics) and recorded source fixtures. If Docker isn't an option on a machine, use `murmur-dev` as
the sandbox, with destructive tests disabled there.

## Consequences

Tests run offline and repeatably; CI runs the same stack. Docker uses local resources.

## Alternatives considered

Only the hosted dev project (shared state, slower, no destructive tests); a third project (not
possible on Free).

## Links

[development.md](../development.md#local-sandbox)

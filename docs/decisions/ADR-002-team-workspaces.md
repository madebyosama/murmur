# ADR-002: Team workspaces from day one (D2)

- **Status:** Accepted (founder decision D2, 2026-12-14)
- **Deciders:** Founder
- **Requirements:** REQ-002, REQ-003, REQ-004, NFR-001

## Context

Retrofitting tenancy later means migrating every table and every RLS policy. Murmur's buyers
include small teams.

## Decision

- A `workspaces` table with `workspace_members` roles `owner` and `member`. A solo user is a
  workspace of one, created at sign-up.
- Every tenant table carries `workspace_id`; RLS checks membership through `is_member()`.
- R1's tests cover cross-workspace access for every table (TST-010).

## Consequences

Invites, role changes and "last owner" rules are Phase 1 work. Every query is scoped by
workspace. Global public content (posts) links to tenants through `topic_posts`
([ADR-019](ADR-019-global-posts-tenant-links.md)).

## Alternatives considered

Fixed by the founder (D2).

## Links

[data-model.md](../data-model.md#rls), [security.md](../security.md)

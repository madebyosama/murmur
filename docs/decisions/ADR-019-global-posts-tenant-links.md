# ADR-019: Public posts stored once; tenants link to them per Topic

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** NFR-001, REQ-025–028

## Context

The same public post can match Topics in many workspaces. Scores and labels depend on the Topic,
not just the post.

## Decision

`posts`, `post_engagement`, `stories` and `raw_payloads` are global (no `workspace_id`) and never
written by clients. `topic_posts`, `scores`, `ai_labels` and `feedback` are tenant tables. Clients
may read a post only through a `topic_posts` link in a workspace they belong to (RLS policy in
[data-model.md](../data-model.md#rls)).

## Consequences

One copy per public post; deletion at the source purges it everywhere. RLS on posts needs a join;
TST-010 covers it explicitly.

## Alternatives considered

A copy of each post per workspace (simpler RLS, more storage and more deletion work).

## Links

[data-model.md](../data-model.md)

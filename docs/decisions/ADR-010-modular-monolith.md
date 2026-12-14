# ADR-010: Modular monolith

- **Status:** Proposed
- **Deciders:** Founder to accept
- **Requirements:** all; supports AGENTS.md rule 2

## Context

One builder working with a coding agent. Few moving parts mean fewer ways to break.

## Decision

One repository; one Next.js app; one Supabase project per environment; shared `core/` modules
(domain, pipeline, adapters, ai, delivery, http) used by both the app and the Edge Functions. Module
boundaries and allowed dependencies are in [architecture.md](../architecture.md#modules). T-015
records how `core/` is shared between Node and Deno (direct import or a build step).

## Consequences

Simple deploys and one place for each rule. Boundaries are enforced by review and import lint
rules, not by network calls.

## Alternatives considered

Microservices (`[LATER]`: trigger is more than one team).

## Links

[structure.md](../structure.md)

# ADR-017: Build with Claude Code on Claude Pro

- **Status:** Proposed (the pitch's later versions; the first said Claude Code or Cursor)
- **Deciders:** Founder to accept
- **Requirements:** none directly; shapes the workflow ([ai-workflow.md](../ai-workflow.md))

## Context

The pitch estimates the build from Claude Pro's usage windows ($20 a month, PROPOSED) and notes
the limits aren't published in tokens. Claude Code supports project skills, CLAUDE.md imports,
hooks and permission rules (CONFIRMED, [integrations.md](../integrations.md#claude-code-build-tooling)).

## Decision

Claude Code on Claude Pro is the builder. Sessions follow the loop in ai-workflow.md: one task
per session and PR, guardrails in `.claude/settings.json`, Quartz's skill loaded for UI work.

## Consequences

Build pace is bounded by plan limits (RISK-14); gates instead of dates (OD-01).

## Cost and upgrade trigger

$20 a month (PROPOSED price from the pitch; UNVERIFIED here). **Trigger to change plan:** weekly
limits block planned tasks for 2 weeks running (measured as tasks deferred in handoff.md).

## Links

[development.md](../development.md#claude-code-setup)

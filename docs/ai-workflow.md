# AI workflow

How a coding agent (Claude Code) builds Murmur, one task at a time. Rules: [../AGENTS.md](../AGENTS.md).
Setup: [development.md](development.md#claude-code-setup).

## The loop

1. **Load context:** AGENTS.md → [README.md](README.md) → [handoff.md](handoff.md) → the docs
   for the task type (table below). Take the next T-### from handoff.md.
2. **Branch:** `git switch -c t-###-short-name`. Read the code you will touch.
3. **Name the target:** the REQ/NFR/FEAT IDs, the acceptance criteria (prd.md) and the
   done-check (roadmap.md).
4. **Plan briefly:** files to change, what could fail, how you'll test it (including failure
   paths).
5. **Build that one task.** Nothing else.
6. **Run `verify`:** type check, Quartz lint, unit, contract, RLS and failure-path tests.
7. **Check the real UI** (if any), locally or on the Vercel preview: loading, empty, error,
   degraded and success states; keyboard only; 390 and 1280 px; light and dark.
8. **Fix regressions** until `verify` is green. Never weaken a test to pass.
9. **Update docs and ADRs**, then open the PR with the done-check result.
10. **Update handoff.md:** mark the task done, name the next T-###, give the exact prompt to
    start it.

A feature isn't done when its code exists. It's done when its tests, including failure paths,
pass. Never mix loosely related features in one change.

## Context to load per task type

| Task type | Load |
|---|---|
| UI | design-system.md, the Quartz skill (auto-loaded), features.md section, user-flows.md section |
| Database or RLS | data-model.md, security.md#rls, releases.md#migrations-expand-migrate-contract, testing.md#rls-tests |
| Source adapter | architecture.md#source-adapters, integrations.md (that source), testing.md (TST-100) |
| Pipeline stage or job | architecture.md#pipeline, data-model.md, testing.md (TST-190 to TST-193) |
| Scoring or prompt | prd.md#scoring-specification, architecture.md#ai-stage, testing.md#evaluation-set |
| Delivery | architecture.md#delivery-and-the-outbox, integrations.md (Resend, Slack) |
| Ops | operations.md, releases.md |

Keep sessions small: start a new session per task, so context stays focused (the pitch's advice
for Claude Pro limits).

## Prompt templates

**Start a task:**
```text
Read AGENTS.md, docs/README.md and docs/handoff.md, then the docs README lists for this task type.
Do T-###: <title from roadmap.md>.
Create branch t-###-<short-name>. State the REQ/NFR/FEAT IDs, the acceptance criteria and the
done-check, then a short plan with what could fail and how you'll test it. Build only this task.
Run `npm run verify` (or the checks in handoff.md until verify exists) and paste the real output.
Update the affected docs and handoff.md, then open one PR.
```

**Fix a failing check:**
```text
`npm run verify` fails with the output below. Find the root cause; don't weaken or skip the test.
Fix it in the smallest change, re-run verify and paste the full output.
<output>
```

**Review before PR:**
```text
Review this branch against AGENTS.md: scope limited to T-###? RLS, idempotency, outbox and spend
caps untouched or tested? Quartz rules (no raw values, components first, meaning map)? Failure
paths tested? Docs and handoff updated? List problems only.
```

## Review and handoff

- The founder reviews every PR on its Vercel preview before merging; CI must be green.
- If the agent finds the docs wrong or missing something, it stops, says so, adds an `[OPEN]`
  item with a new OD number to handoff.md, and asks. It never invents a requirement.
- If a Quartz component or token is missing, the agent stops, names the gap in handoff.md, and
  composes a stand-in only in `components/murmur/`.
- handoff.md is updated at the end of every substantial session, even when the task isn't done
  ("in progress: what works, what doesn't, next step").

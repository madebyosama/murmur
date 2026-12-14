# Validation

How Murmur tests whether the product is worth building, and what counts as evidence. **No
hypothesis is validated yet** (2026-12-14). Metric formulas: [metrics.md](metrics.md). Never claim
product-market fit from the beta: 5–10 teams can invalidate, but can't prove, a market.

## Hypotheses

| ID | Hypothesis | Validating signal | Invalidating signal | Tested in |
|---|---|---|---|---|
| H-001 | Small brands and freelancers miss important untagged posts and want them ranked, not listed. | ≥ 6 of 10 interviewees describe a recent missed post that cost them (a churn, a lead, a bad thread) and a current workaround | Most say they don't care about untagged mentions, or an existing tool already solves it for them | Phase 0 interviews |
| H-002 | Murmur's Act now bucket is useful: **≥ 7 of 10 Act now posts marked useful.** | Phase 3: ≥ 70% on the evaluation set (labeller). Phase 4: ≥ 70% Useful among Act now posts that got feedback, with ≥ 50 votes | < 50% in either | Phase 3 (eval), Phase 4 (beta) |
| H-003 | A new user sets up a Topic in **under 5 minutes.** | Median < 5 min across ≥ 5 usability sessions | Median > 8 min or most users need help | Phase 3 usability test |
| H-004 | Running cost stays **under $1 per user per month.** | Measured AI + infrastructure cost ÷ active users < $1 during the beta | > $2 with no lever left ([operations.md](operations.md#cost-model-estimated)) | Phase 4 |
| H-005 | Freshness under 3 h is enough for the jobs to be done. | Beta users act on Act now posts the same day; no complaints about lateness | Users ask for minutes-level alerts as a must-have | Phase 4 |
| H-006 | Freelancers turn Client hunting leads into conversations. | ≥ 3 lead conversations reported per freelancer per month in the beta | Leads judged useful but not acted on (rules, spam fears) | Phase 4 |
| H-007 | Teams will pay. Price: `[OPEN] OD-05`. | ≥ 3 of 10 interviewees commit to a paid pilot at a named price, or beta teams convert | No price point gets a commitment | Phase 0, Phase 5 |

## Phase 0: interview plan

- **Who:** 10–15 people, at least 4 per ICP (Brand, Niche/Market, Client hunting), none of them
  friends who would be polite. Sources: founder's network, relevant communities (following each
  community's rules on self-promotion).
- **Script (30 minutes):**
  1. Tell me about the last time you found out late about something people said about you (or a
     lead you missed). What happened? What did it cost?
  2. How do you find these posts today? Walk me through last week. What tools, how much time?
  3. What do you pay for today (tools, people)? What did you try and stop using? Why?
  4. If a tool showed you only 3–5 posts a day that need you, what would have to be true for you
     to trust it?
  5. Which sources matter most to you? (Don't suggest a list first.)
  6. Show a static mock of the inbox (no live product). What would you do with the top post?
  7. What would make this worth paying for? Would you pay <price under test> a month?
- **Rules:** ask about past behaviour, not hypotheticals; don't pitch until question 6; write
  notes the same day; record quotes, not opinions.
- **Synthesis:** a table per ICP: pain (severity 1–5), current workaround, willingness to pay,
  sources named. H-001 and H-007 decided from it.

## Phase 0: concierge test

For 3–5 interviewees who showed strong pain: the founder runs their Topic by hand for 2 weeks
(search HN and RSS, pick the top posts, send a daily email). Measure: do they open it, reply,
act on posts? This tests the value before code. Store nothing beyond what they agree to.

## Phase 0: access applications

File every application in Phase 0, because approvals are the biggest schedule risk
([RISK-02](risks.md)). Record the date filed and each reply in this table.

| Application | Needed for | Filed | Status |
|---|---|---|---|
| Reddit Data API (commercial) | Phase 4 listening | Not yet | |
| Meta app review (Pages, Instagram publishing) | Phase 7 | Not yet | |
| LinkedIn Community Management API | Phase 7 | Not yet | |
| TikTok Content Posting API audit | Phase 7 | Not yet | |
| YouTube quota audit (only if needed) | Phase 4 | Not needed yet | |

## Phase 0: seed evaluation set

300 labelled posts (100 per Topic kind) as specified in
[testing.md](testing.md#evaluation-set). Labeller: `[OPEN] OD-07`.

## Phase 3: usability test

5 participants from the interviews; tasks: sign up, create a Topic of their kind, find the top
post, judge it, set an alert (if built). Measure setup time (H-003), errors, and where they
hesitate. Fix the worst issue, re-test with 2 more.

## Phase 4: beta plan

- **Who:** 5–10 teams across the three ICPs, from the interviews and concierge test.
- **Length:** at least 4 weeks after each team's first Topic.
- **Support:** a shared channel or email (`[OPEN] OD-09`); a weekly 15-minute check-in.
- **Measured weekly:** WAU, Act now usefulness (H-002), freshness (R4), alerts delivered (R5),
  cost per user (H-004), lead conversations (H-006), second-Topic rate, retention.
- **Exit:** teams open the inbox weekly without a nudge (pitch's finish line), and the gate
  hypotheses are measured, whatever the result.
- **Promises to beta teams:** written in the beta terms: what is collected, the R1–R9 state on
  the current plan (some don't hold on free tiers: [prd.md](prd.md#reliability-promises-r1r9)),
  and how to export or delete.

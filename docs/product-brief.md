# Product brief

What Murmur is, for whom, and what it won't do. Requirements live in [prd.md](prd.md).
Everything here is PROPOSED by the pitch (`pitches/pitch.html`) unless labelled otherwise.
**No customer has validated any of it yet**: the plan to test it is in
[validation.md](validation.md).

## Problem

Most of what people say about a brand never tags it: Reddit threads, Hacker News comments,
YouTube comments, news stories, blog posts. A normal social inbox only sees @mentions and comments
on owned pages. Listening tools (Sprout Social, Brand24, Talkwalker) see more, but answer with
charts and long feeds that someone still has to read. Small teams and freelancers don't have that
person. (PROPOSED; H-001 tests it.)

## Product in one line

Get to the posts that matter, without reading everything: Murmur reads public posts for your
Topics, scores each one from 0 to 100 and puts the few that need you at the top, each with why it
matters and what to do next.

## Who it is for: one engine, three Topic kinds

| Topic kind | ICP (ASSUMED until Phase 0 interviews) | Job to be done | A "useful" post |
|---|---|---|---|
| Brand | Founder or marketer at a small software or consumer brand (roughly 1–50 staff) with no dedicated social team | "When people talk about us where we're not tagged, tell me what I need to act on today, so I can fix problems and catch churn before it spreads." | A churn risk, a complaint gaining traction, a buyer with an unanswered question |
| Niche / Market | The same people, plus content creators and agencies watching a space | "Show me which themes in my market are rising or cooling, so I can join early and not bet on what's fading." | A rising theme; an open thread where my expertise fits |
| Client hunting | Freelancers and small agencies selling a service (the pitch's example: a Shopify developer) | "Find people who just described a problem I solve, while the thread is fresh, so I can help and win work without cold pitching." | A fresh post asking for help or hiring, with few replies, in a place that allows offers |

Validation questions per ICP are in [validation.md](validation.md#hypotheses).

## Positioning

| | Sprout Social, Brand24, Talkwalker (as described by the pitch) | Murmur |
|---|---|---|
| Output | Dashboards, charts, long mention feeds | A short ranked inbox: Act now, Review, FYI |
| Setup | Query builders, Boolean logic | A Topic: a few keywords, excludes and competitors. Target: under 5 minutes |
| Per post | Sentiment tag | A 0–100 score with a visible breakdown, why it matters and a next step |
| Client hunting | Not the focus | A first-class Topic kind |
| Networks | Many, including closed ones | Free, official sources first (HN, RSS, YouTube, Bluesky, Reddit if approved); X, Instagram, TikTok and LinkedIn as Phase 6 paid add-ons (D5) |

Competitor feature and price claims are UNVERIFIED: the pitch names these tools but cites no
sources about them. Verify before using in marketing.

## Principles (PROPOSED)

1. **One setup:** a Topic is a name, keywords, excludes and competitors. No query language.
2. **One ranked inbox:** sorted by score into buckets, not a feed of every mention.
3. **One next step:** every important post says why it matters and what to do.
4. **Helpful, never spammy:** Murmur drafts replies but never posts to strangers' threads.
5. **Trust:** public posts only; never sold; only post text goes to the AI; export or delete at
   any time ([privacy.md](privacy.md)).
6. **Reliable:** the promises R1–R9 in [prd.md](prd.md#reliability-promises-r1r9) hold, are
   measured and are tested.

## Non-goals

- Twenty networks, a Boolean query builder, custom report designers, dashboards of charts.
- Replying to or posting in third-party communities on the user's behalf. Ever.
- DMs, private profiles, or any non-public data.
- Selling or sharing raw data.
- Paid ads or promised reach (publishing in Phase 7 only gives likely best times).
- X, Instagram, TikTok and LinkedIn listening before Phase 6 (D5).
- Scraping that breaks a network's terms.
- Enterprise infrastructure before traffic justifies it (multi-region, microservices and others:
  see [architecture.md](architecture.md#later-out-of-scope-until-traffic-justifies-it)).

## Business model

Customer pricing is not set: `[OPEN] OD-05`. Without it no gross-margin metric is possible. The
running-cost model is in [operations.md](operations.md#cost-model-estimated). The pitch's gate
hypothesis is a running cost under $1 per user per month (H-004).

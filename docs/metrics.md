# Metrics

Formulas, event names and where each metric is computed. Targets are hypotheses
([validation.md](validation.md)); SLO targets are in [prd.md](prd.md#reliability-promises-r1r9).
**Nothing here is measured yet.**

## North star

**Useful Act now posts per active workspace per week** = Act now posts marked Useful ÷ workspaces
with at least one inbox view that week. It combines value (useful) with use (active). Computed
weekly from `feedback`, `topic_posts` and `events`.

## Gate hypotheses (not achieved)

| Metric | Formula | Target (hypothesis) | Source |
|---|---|---|---|
| Act now usefulness (H-002) | Act now posts marked Useful ÷ Act now posts with any feedback, ≥ 50 votes | ≥ 70% | `feedback` joined to `scores.bucket = 'act_now'` |
| Freshness (R4, H-005) | p95 of `topic_posts.inbox_at − posts.published_at`, per source, 7 days | < 3 h (HN, RSS) | `topic_posts`, `posts` |
| Topic setup time (H-003) | Median of `topic_created.at − topic_setup_started.at` per new user | < 5 min | `events` |
| Cost per user (H-004, NFR-016) | (AI spend from `spend_daily` + fixed infrastructure share) ÷ monthly active users | < $1 | `spend_daily`, invoices |

## Product metrics

| Metric | Formula | Computed from |
|---|---|---|
| Time to first useful post | Median of first `feedback_given(value=useful).at − workspace_created.at` | `events` |
| Second-Topic rate | Workspaces with ≥ 2 Topics ÷ workspaces with ≥ 1 Topic, 14 days after sign-up | `topics` |
| WAU | Distinct users with `inbox_viewed` in the last 7 days | `events` |
| 4-week retention | Users active in week 4 after sign-up ÷ users who signed up in that cohort | `events` |
| Lead conversations (H-006) | `lead_conversation_reported` events per Client hunting workspace per month | `events` |
| AI cost per Topic | Sum of `spend_daily.ai_usd_estimated` per Topic per day (and month) | `spend_daily` |
| Source uptime | Share of collection runs per source that succeeded, per day | `job_runs` |
| Ingestion failures | Failed `job_runs` and `dead` items per source per day | `job_runs`, `posts`, `topic_posts` |

## Quality metrics

Measured on the labelled evaluation set ([testing.md](testing.md#evaluation-set)), per Topic kind
and per scoring and prompt version:

| Metric | Formula |
|---|---|
| Precision (Act now) | Posts scored Act now that the labeller marked Act now ÷ posts scored Act now |
| False-positive rate | Posts scored Act now or Review that the labeller marked FYI or not relevant ÷ posts scored Act now or Review |
| Recall (Act now) | Labeller's Act now posts scored Act now ÷ labeller's Act now posts. **From the labelled sample, never from clicks.** |
| Intent accuracy | Posts whose AI intent equals the labeller's ÷ labelled posts |
| `rules_only` share | Scored posts with `rules_only = true` ÷ scored posts (production, daily) |

## SLIs

One per promise, defined in [prd.md](prd.md#reliability-promises-r1r9) and computed by
`core/ops/slis.ts` (T-025) from `job_runs`, `outbox`, `scores`, `spend_daily` and the health probe
records. Reported weekly in the beta and monthly from Phase 5.

## Events

Names are `snake_case`, past tense, written to `events` from the server (never a third-party
tracker: "no tracking outside Murmur", PROPOSED by the pitch). Properties never include post text
or email addresses.

| Event | When | Properties |
|---|---|---|
| `workspace_created` | Sign-up creates a workspace | `workspace_id` |
| `member_invited`, `member_joined`, `member_removed` | Membership changes | `role` |
| `topic_setup_started` | The Topic form opens for a new Topic | `kind` |
| `topic_created`, `topic_updated`, `topic_deleted` | Topic saved or deleted | `topic_id`, `kind`, `keyword_count` |
| `inbox_viewed` | Inbox page load | `topic_id`, `bucket` |
| `post_opened` | Detail opened | `topic_post_id`, `bucket`, `score` |
| `source_link_opened` | "Open on <source>" clicked | `topic_post_id`, `source` |
| `feedback_given` | Useful or Not useful | `topic_post_id`, `value`, `bucket`, `rules_only` |
| `opening_copied` | Client hunting "Copy opening" | `topic_post_id` |
| `lead_conversation_reported` | User marks a lead as "Got a conversation" (Phase 4) | `topic_post_id` |
| `alert_link_opened` | Arrived from an alert link (link parameter, not an email tracking pixel) | `channel_kind` |
| `alert_channel_connected`, `alert_channel_disconnected` | Channel status changes | `kind`, `reason` |
| `weights_restored` | A weight version restored | `topic_id`, `version` |
| `export_requested`, `deletion_requested` | Data rights actions | `scope` |
| `theme_changed` | Theme override set | `value` |

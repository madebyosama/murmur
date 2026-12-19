# User flows

Each flow lists the happy path, then the failure, empty and degraded paths. States and edge cases
per feature: [features.md](features.md). Copy follows Quartz's rules: sentence case, verb plus
object ([design-system.md](design-system.md#copy-rules)).

## 1. Onboarding (FEAT-001, FEAT-003)

**Happy:**
1. Visitor enters an email → "Check your email for a sign-in link" (or "Continue with Google"; [ADR-024](decisions/ADR-024-sign-in-methods.md)).
2. Link → signed in → a workspace of one is created (owner).
3. Empty inbox: "No Topics yet" with **Create Topic**.
4. Topic setup (flow 2) → inbox shows "No posts yet for <Topic>. The first collection runs
   within an hour."
5. First posts arrive; `first_useful_post` is measured from here ([metrics.md](metrics.md)).

**Failure:** the link expired → "This sign-in link has expired" with **Send a new link**. Email
not delivered → resend after 60 s. Auth down → error state with retry.
**Invite path:** invite link → sign in with the invited email → joined; a different email →
"This invite is for <email>. Sign in with that email."

## 2. Topic create, edit, delete (FEAT-003)

**Happy (target under 5 minutes, H-003):**
1. **Create Topic** → choose kind: Brand, Niche or market, Client hunting (each with one line of
   explanation and example words).
2. Name, keywords (chips), excludes, competitors. Sources default to all available ones.
3. **Create Topic** → saved → inbox for that Topic.

**Edit:** same form; changes apply from the next collection. Weights aren't reset.
**Delete:** **Delete Topic** → confirm dialog naming the Topic and what goes (its posts leave the
inbox; feedback is kept until retention) → deleted.
**Failure:** field errors under each field (what to do, as a sentence); save fails → form keeps
values, error at the form.
**Degraded:** a source is down → note under Sources: "YouTube is down. Your Topic will start
collecting from it when it recovers."

## 3. Inbox (FEAT-009)

**Happy:**
1. Pick a Topic (sidebar or command menu) → bucket control at **Act now** with counts.
2. Rows ranked by score; select a row → detail opens docked beside the list (stacks below on
   narrow screens).
3. Filter by source, intent or date; search text. Counts update as filters change.

**Empty:** a new Topic → "No posts yet…"; an empty bucket → names the other bucket's count.
**No results:** shows the query; **Clear all**.
**Failure:** load fails → "Posts failed to load" with **Retry** and a reference ID.
**Degraded:** one page alert, for example "YouTube isn't collecting since 10:40. Explanations
are paused. Posts are ranked by rules until the AI service recovers." The list still shows.

## 4. Post detail and feedback (FEAT-009, FEAT-010)

**Happy:**
1. Detail shows the post text, source and link (**Open on Hacker News**), score, bucket, intent,
   signal breakdown, and for Act now the why and next step. Client hunting: **Copy opening** and
   the community's self-promotion rules.
2. **Mark useful** / **Mark not useful** → note: "Posts like this will rank a little higher for
   <Topic>."

**Variants:** "Not explained" (rules only) with a line on why; "Removed at the source" (text
hidden); a story with siblings ("3 more posts in this story").
**Failure:** saving feedback fails → the button returns to its previous state with an inline error
(Quartz switch and button pending rules).

## 5. Alerts (FEAT-011)

**Setup (happy):**
1. Settings → Alerts → **Add Slack channel** (paste webhook URL) → a test message is sent →
   "Connected".
2. Email alerts go to members who turn on **Email me Act now posts**.
3. Per Topic: **Act now alerts** and **Daily Review digest** switches (apply immediately).

**Receiving:** an alert names the Topic, score, bucket, intent and first line, and links to the
post in Murmur.
**Failure:** test message fails → "Slack rejected the test message: channel not found. Check the
webhook URL." Later revocation → channel shows "Disconnected" with **Reconnect Slack**, and a page
alert in the inbox. Resend daily cap → "Email alerts are delayed until tomorrow."

## 6. Settings (FEAT-002, FEAT-001)

- **Appearance:** theme System, Light, Dark (applies at once).
- **Members** (owners): invite by email, change role, remove (confirm). The last owner can't be
  removed: "Add another owner first."
- **Sources:** status per source (read-only for users).
- **Weights** (per Topic): current version, history, **Restore version 3** (confirm).

## 7. Export and delete (FEAT-016)

**Export (owner):** Settings → Data → **Export workspace data** → "We'll prepare your export. It
can take a few minutes." → toast when ready with **Download export** (link valid 24 hours; also
reachable on the Data page).
**Delete workspace (owner):** **Delete workspace** → dialog asks to type the workspace name →
deletion runs as a job → the user is signed out of that workspace; an email confirms completion.
**Delete account:** **Delete my account** → confirm → if the user is the last owner of a workspace
with other members, they must transfer ownership or delete the workspace first.
**Failure:** export job fails → `toast.fail` with retry; deletion verification fails → operator
alert; the user sees "Deletion in progress" until it completes.

## 8. Operator flows (FEAT-013, FEAT-014)

Source health → a source in "Down" → open errors → runbook link. Dead letters → filter by stage →
**Replay post 4812** → confirm → logged.

## 9. Publishing (Phase 7, FEAT-019)

Outline only; detailed when Phase 7 opens.
1. **Connect LinkedIn Page** (official OAuth) → connected account with expiry shown.
2. **Draft post** → a version per network → the user edits.
3. **Approve and schedule** for a time → queued. Nothing publishes without this approval.
4. Published → results at 1 h, 1 day, 1 week.

**Failure:** token expired → "Reconnect LinkedIn" (never a silent skip); network rejects the post →
the draft returns to the user with the cause; the publish queue never posts twice (idempotency key
per draft and network).

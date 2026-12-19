# ADR-024: Sign-in methods (closes OD-14)

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** founder (chose the order below, 2026-12-19)
- **Requirements:** REQ-001, REQ-003, REQ-004

## Context

The founder wants several ways to sign in: an email link, email + password, Google, Claude and
ChatGPT. What each needs (checked 2026-12-19):

- **Email link (magic link):** built into Supabase Auth. Needs email sending. We have no domain
  yet, so hosted emails go through Supabase's built-in sender, which has strict limits (exact
  numbers UNVERIFIED) and may only deliver to the project team's own addresses.
- **Google:** built into Supabase Auth. Free. Needs a Google Cloud OAuth client (the founder
  creates it). It needs no email from us, so a second person can join without a domain.
- **Claude:** "Sign in with Claude" is a beta (around 2026-12-16). Supabase documents it as a
  custom OIDC provider (https://supabase.com/docs/guides/auth/social-sign-in/auth-claude). Apps
  are registered in the Claude Console and start in test mode until Anthropic reviews them. Some
  users can't use it (e.g. Claude Enterprise members), so another method must always exist.
  Details come from Supabase's docs and news coverage; confirm in Anthropic's docs before building.
- **ChatGPT:** for hosted commercial apps, "Sign in with ChatGPT" is a limited partner trial,
  joined through OpenAI's interest form (secondary sources, UNVERIFIED in OpenAI's docs).
- **Email + password:** built into Supabase Auth, but it needs a "forgot password" flow, which
  needs reliable email, which needs a domain.

## Decision

1. **Now (T-009):** email link + Google.
2. **Next, as its own task (T-028):** Sign in with Claude, in test mode until Anthropic approves.
3. **Later:** email + password once Murmur has a sending domain (Resend, ADR-014). ChatGPT if
   OpenAI accepts Murmur into its program; the founder can apply any time.

The email link uses a `token_hash` link (our template, `supabase/templates/magic-link.html`), so
it works when opened in a different browser. That template is live locally only: the hosted free
plan won't let us edit templates without custom SMTP (a domain). Hosted links use Supabase's
default `code` link, which works only in the browser that asked for it. The callback handles both. Google uses the standard PKCE code flow.
Both land on `app/auth/callback/route.ts`.

## Consequences

- No passwords stored; nothing to reset yet.
- Until there's a domain, hosted email links are unreliable for people outside the project team.
  Google covers the invite click-path meanwhile.
- Claude sign-in (T-028) is a Supabase custom OIDC provider, `custom:claude`. Anthropic's terms
  for it (Linked Identity Terms) ask for a privacy policy, shown before an account is made, before
  it opens beyond test users. [OPEN] OD-21 in handoff.md.
- Until there's a domain, a hosted email link must be opened in the same browser that asked for it.
- The hosted project needs manual settings (redirect URLs, the Google provider, and later the
  email template); they're listed in docs/development.md#sign-in-setup.

## Alternatives considered

- **All five methods in T-009:** more screens and setup at once. ChatGPT isn't available to us,
  and password needs a domain we don't have.
- **Password first:** needs reset emails, which need a domain.

## Links

- OD-14 in [handoff.md](../handoff.md)
- https://supabase.com/docs/guides/auth/server-side/nextjs
- https://supabase.com/docs/guides/auth/social-login/auth-google

# ADR-006: Dark mode follows the system setting, with a manual override (D6)

- **Status:** Accepted (founder decision D6, 2026-12-14)
- **Deciders:** Founder
- **Requirements:** REQ-074, NFR-010

## Context

Quartz switches theme with `data-theme="dark"` (or the class `dark`) on the quartz element or an
ancestor, and "does not follow the system setting (prefers-color-scheme) on its own" (CONFIRMED,
`SKILL.md` and `theme.json`, 2026-12-14).

## Decision

- Preference `system` | `light` | `dark` in a cookie (`murmur-theme`; no cookie means `system`).
- An inline script in `<head>` sets `data-theme` on `<html>` before first paint: from the cookie,
  else from `prefers-color-scheme`, and it listens for system changes.
- **Changed in T-006 (2026-12-18):** the server doesn't read the cookie, the script does. Reading a
  cookie in the root layout would make every page dynamic under Cache Components; the Next.js guide
  "Preventing flash before hydration" uses this script-only pattern for themes.
- A settings control (segmented control) sets the override.
- Both themes are tested (TST-200).

## Consequences

One small inline script outside Quartz; it sets an attribute only, no styles.

## Alternatives considered

Fixed by the founder (D6).

## Links

[design-system.md](../design-system.md#dark-mode-d6)

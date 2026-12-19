#!/usr/bin/env bash
# T-014 (ADR-016): a manual, encrypted database dump, taken before a risky migration while the
# Free plan has no backups. Writes one encrypted file OUTSIDE the repo; plain SQL never touches disk.
#
# It saves the DATA only. The schema comes back from our migrations, because a schema dump leaves
# out triggers on Supabase's auth tables (our sign-up trigger). The file name carries the newest
# migration version the data belongs to, so a restore rebuilds exactly that schema first.
#
# Usage:  DUMP_PASSPHRASE=... scripts/db-dump.sh <folder outside the repo>
#         Add DB_URL=<connection string> to dump a hosted database; without it, the local stack.
# Restore: docs/operations.md#backups-and-restore-drills.
set -euo pipefail

out_dir="${1:?usage: DUMP_PASSPHRASE=... scripts/db-dump.sh <folder outside the repo>}"
: "${DUMP_PASSPHRASE:?Set DUMP_PASSPHRASE (keep it in your password manager, never in the repo or a chat)}"
[ -d "$out_dir" ] || { echo "db-dump: $out_dir is not a folder" >&2; exit 1; }
repo=$(cd "$(git rev-parse --show-toplevel)" && pwd -P)
out_abs=$(cd "$out_dir" && pwd -P)
case "$out_abs/" in "$repo"/*) echo "db-dump: $out_dir is inside the repo; pick a folder outside it" >&2; exit 1;; esac

target=()
label=local
if [ -n "${DB_URL:-}" ]; then target=(--remote="$DB_URL"); label=remote; fi

version=$(npx supabase db dump "${target[@]}" --data-only --use-copy -s supabase_migrations \
  | grep -oE '^[0-9]{14}' | sort | tail -1)
[ -n "$version" ] || { echo "db-dump: no migration history found; is this the right database?" >&2; exit 1; }
file="$out_abs/murmur-$label-v$version-$(date -u +%Y%m%dT%H%M%SZ).sql.gpg"

echo "db-dump: dumping $label's data (schema at migration $version) to $file ..."
# Only our data: public, plus auth for the users. Supabase's other schemas (storage, ...) we don't use.
npx supabase db dump "${target[@]}" --data-only --use-copy -s public,auth \
  | gpg --batch --yes --quiet --pinentry-mode loopback --passphrase-fd 3 \
      --symmetric --cipher-algo AES256 -o "$file" 3<<<"$DUMP_PASSPHRASE"
echo "db-dump: done, $(wc -c <"$file") bytes."

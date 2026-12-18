#!/usr/bin/env bash
# TST-110, second half: the migrations this branch adds must apply on top of main's schema
# while it holds main's seed data (the situation a real deploy meets). The first half, "all
# migrations apply to an empty database", is `supabase start` / `db reset` itself.
# Usage: scripts/test-new-migrations.sh [base]   (base defaults to origin/main). Needs the local stack.
# It leaves the database on the new schema with the OLD seed: run `npx supabase db reset` after.
set -euo pipefail
base="${1:-origin/main}"

new=$(git diff --name-only --diff-filter=A "$base"...HEAD -- supabase/migrations | wc -l)
if [ "$new" -eq 0 ]; then
  echo "test-new-migrations: no new migrations since $base; nothing to check."
  exit 0
fi

echo "test-new-migrations: $new new migration(s). Rebuilding $base's schema without them..."
npx supabase db reset --last "$new" --no-seed --yes
if git cat-file -e "$base:supabase/seed.sql" 2>/dev/null; then
  echo "test-new-migrations: loading $base's seed data..."
  git show "$base:supabase/seed.sql" | docker exec -i supabase_db_murmur psql -v ON_ERROR_STOP=1 -q -U postgres
else
  echo "test-new-migrations: $base has no seed.sql; checking on an empty schema."
fi
echo "test-new-migrations: applying the new migration(s)..."
npx supabase migration up --yes
echo "test-new-migrations: OK, the new migrations apply on top of $base."

#!/bin/sh
# Claude Code PostToolUse hook: Quartz-lint the file just edited. Exit 2 shows stderr to Claude.
# The type check and project lint stay in `npm run verify`: they cover the whole project and are slow per edit.
file=$(jq -r '.tool_input.file_path // empty')
case "$file" in
  "$CLAUDE_PROJECT_DIR"/*.js | "$CLAUDE_PROJECT_DIR"/*.jsx | "$CLAUDE_PROJECT_DIR"/*.ts | "$CLAUDE_PROJECT_DIR"/*.tsx) ;;
  *) exit 0 ;;
esac
cd "$CLAUDE_PROJECT_DIR" || exit 2
out=$(node_modules/.bin/eslint -c quartz.eslint.config.mjs "$file" 2>&1) || { echo "$out" >&2; exit 2; }

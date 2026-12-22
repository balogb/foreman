#!/usr/bin/env bash
# Runs scripts/check.sh before a cloud session may finish. Does nothing on the Mac.
# Exit 2 sends the failures back to Claude. After three failed tries it lets the
# session end and says so, so rerun the checks before merging.
set -uo pipefail
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0

input="$(cat)"
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
[ -f scripts/check.sh ] || exit 0

# Nothing changed in this session: nothing to check.
if [ -z "$(git status --porcelain 2>/dev/null)" ] &&
  [ -n "$(git branch -r --contains HEAD 2>/dev/null | grep -E 'origin/(HEAD|main)( |$)')" ]; then
  exit 0
fi

session="$(printf '%s' "$input" | sed -n 's/.*"session_id"[: ]*"\([A-Za-z0-9_-]*\)".*/\1/p' | head -1)"
tries_file="${TMPDIR:-/tmp}/check-tries-${session:-default}"

if output="$(bash scripts/check.sh 2>&1)"; then
  rm -f "$tries_file"
  exit 0
fi

tries=$(($(cat "$tries_file" 2>/dev/null || echo 0) + 1))
if [ "$tries" -ge 3 ]; then
  rm -f "$tries_file"
  echo '{"systemMessage": "scripts/check.sh still fails after three tries. This work is not ready to merge."}'
  exit 0
fi
echo "$tries" >"$tries_file"
{
  echo "scripts/check.sh failed (try $tries of 3). Fix the cause, not the check:"
  printf '%s\n' "$output" | tail -60
} >&2
exit 2

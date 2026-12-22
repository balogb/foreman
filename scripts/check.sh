#!/usr/bin/env bash
# The checks a change must pass. CI runs this on every pull request, and a cloud
# session runs it before it finishes. Needs no secrets and touches no live service.
# Usage: bash scripts/check.sh
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

failed=0
step() {
  local name="$1" log
  shift
  log="$(mktemp)"
  if "$@" >"$log" 2>&1; then
    echo "ok    $name"
  else
    echo "FAIL  $name"
    tail -40 "$log"
    failed=1
  fi
  rm -f "$log"
}

# npm ci rejects this lock file (stale @emnapi entry), so install from it without rewriting it.
[ -d node_modules ] || step "install" npm install --no-save --no-audit --no-fund

step "typecheck" npx tsc --noEmit
step "lint" npm run lint
step "tests" npm test

if [ "$failed" -ne 0 ]; then
  echo "Checks failed."
  exit 1
fi
echo "All checks passed."

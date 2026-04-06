#!/usr/bin/env bash
# PostToolUse hook — auto-fixes ESLint violations on every .vue / .ts file Claude touches.
# Exits 0 always so Claude is never blocked; the goal is silent auto-remediation.
set -uo pipefail

command -v jq &>/dev/null || exit 0

FILE=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)

if [[ -z "$FILE" ]] || [[ ! "$FILE" =~ \.(vue|tsx?|mts|cts)$ ]]; then
  exit 0
fi

# --fix writes changes in place. The "|| true" keeps the hook non-blocking when
# ESLint reports unfixable errors (exit 1) — Claude will still see those as lints.
npx eslint --fix "$FILE" 2>/dev/null || true

exit 0

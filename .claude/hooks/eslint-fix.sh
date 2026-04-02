#!/usr/bin/env bash
# PostToolUse hook — auto-fixes ESLint violations on every .vue / .ts file Claude touches.
# Exits 0 always so Claude is never blocked; the goal is silent auto-remediation.
set -uo pipefail

FILE=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)

# Skip anything that isn't a Vue SFC or a TypeScript source file.
if [[ -z "$FILE" ]] || [[ ! "$FILE" =~ \.(vue|ts)$ ]]; then
  exit 0
fi

# --fix writes changes in place. The "|| true" keeps the hook non-blocking when
# ESLint reports unfixable errors (exit 1) — Claude will still see those as lints.
npx eslint --fix "$FILE" 2>/dev/null || true

exit 0

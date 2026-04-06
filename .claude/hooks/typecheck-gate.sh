#!/usr/bin/env bash
# Stop hook — blocks Claude from finishing a turn until vue-tsc reports zero errors.
# vue-tsc is used instead of plain tsc because it understands <script setup> generics
# and SFC-scoped types that tsc alone cannot resolve.
set -uo pipefail

command -v jq &>/dev/null || exit 0

PAYLOAD=$(cat)

# Guard against infinite loops: when a Stop hook has already fired this turn and
# Claude is retrying, allow it to stop unconditionally.
STOP_ACTIVE=$(echo "$PAYLOAD" | jq -r '.stop_hook_active // false')
if [[ "$STOP_ACTIVE" == "true" ]]; then
  exit 0
fi

OUTPUT=$(npx vue-tsc --noEmit 2>&1)
STATUS=$?

if [[ $STATUS -ne 0 ]]; then
  echo "vue-tsc found type errors. Fix them before finishing:" >&2
  echo "$OUTPUT" >&2
  exit 2  # Feeds stderr to Claude and prevents the Stop event from resolving.
fi

exit 0

All files in this directory are composables — reusable logic hooks.

See `.claude/rules/code-style.md` for TypeScript conventions that apply here.

Quick reminders:

- File naming: `useXxx.ts` (always prefixed with `use`)
- Named exports only — never default exports
- Return a plain object of named refs and functions — never `reactive()`
- Clean up side effects (timers, listeners) in `onUnmounted`
- Prefer VueUse primitives over custom re-implementations
- Must be called inside `<script setup>` or `setup()` — not in plain utility files

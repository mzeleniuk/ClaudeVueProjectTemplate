All files in this directory are Pinia stores using the Setup Store syntax.

See `.claude/rules/pinia-store-patterns.md` for the full conventions, canonical
structures, and constraints that apply here.

Quick reminders:

- File naming: `useXxxStore.ts`
- Store ID: camelCase string matching the filename without `use`/`Store`
- State is `ref()` — getters are `computed()` — actions are plain `function`s
- Never call a store at module top level
- Consumers must destructure state with `storeToRefs`

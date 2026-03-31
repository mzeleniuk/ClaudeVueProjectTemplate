---
name: review
description: Review a file or the current git diff against project conventions and Vue 3 + TypeScript best practices. Use when you want a code review. Example: /review src/components/UserCard.vue or /review with no argument to review staged changes
argument-hint: [path/to/file]
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git diff), Bash(git diff *), Bash(npm run lint), Bash(npm run typecheck)
---

Perform a thorough code review against this project's conventions and Vue 3 + TypeScript best practices.

`$ARGUMENTS` is an optional path to a specific file (e.g. `src/components/UserCard.vue`).
If no argument is provided, run `git diff` to review the current uncommitted changes.

---

## Step 1 — Obtain the code

If `$ARGUMENTS` is provided:

- Read the full file at that path
- If the file does not exist, stop and tell the user

If `$ARGUMENTS` is empty:

- Run `git diff` to get the current diff
- If the diff is empty, run `git diff HEAD~1` to show the most recent commit
- If both are empty, ask the user which file or commit range to review

Understand the code's intent completely before writing a single finding.
Do not flag issues from pattern-matching on "typical bugs" — only flag what you actually observe in the code.

---

## Step 2 — Run the static analysis tools

Before reviewing manually, collect real compiler and linter output:

1. Run `npm run typecheck` — capture all TypeScript errors
2. Run `npm run lint` — capture all ESLint errors and warnings

Include any errors from these tools in the findings below, attributed to the correct line numbers.
If a tool is not available, skip it silently and continue.

---

## Step 3 — Run through every checklist

Go through each category in order. For every violation, note the line number, quote the offending snippet, explain why it is wrong, and state the fix.

---

### A. Vue Component Structure

- [ ] Uses `<script setup lang="ts">` — flag any Options API, `defineComponent`, or missing `lang="ts"`
- [ ] Props defined with `defineProps<{}>()` using the generic syntax — flag runtime prop definitions or missing types
- [ ] Emits defined with `defineEmits<{}>()` using the generic syntax — flag string-based `defineEmits(['click'])`
- [ ] Two-way bindings use `defineModel()` — flag manual `modelValue` prop + `update:modelValue` emit patterns
- [ ] Component filename is PascalCase — flag kebab-case or lowercase filenames
- [ ] Generic reusable components are prefixed with `Base` — flag reusable UI components without the prefix
- [ ] Singleton layout components are prefixed with `The` — flag layout wrappers without the prefix
- [ ] `<style scoped>` is used — flag unscoped styles unless there is a documented reason

---

### B. TypeScript Correctness

- [ ] No `any` — flag each occurrence and suggest a narrower type or `unknown` with explicit narrowing
- [ ] Object shapes use `interface`, not `type` — flag `type Foo = { ... }` and suggest `interface Foo { ... }`
- [ ] No `enum` — flag every enum and suggest an `as const` map:
  ```ts
  const Status = { Active: "active", Inactive: "inactive" } as const;
  type Status = (typeof Status)[keyof typeof Status];
  ```
- [ ] No implicit `any` from missing return types on exported functions — flag missing return types
- [ ] No unused variables — strict mode will catch these at build time; flag them early
- [ ] Type assertions (`as Foo`) are justified — flag unsafe casts where a type guard would be safer

---

### C. Imports

- [ ] All cross-boundary imports use the `@/` alias — flag any `../../` relative paths across feature folders
- [ ] Named exports everywhere except `.vue` component default exports — flag unnecessary default exports in `.ts` files
- [ ] No unused imports — flag everything imported but never referenced

---

### D. State Management (Pinia)

- [ ] Setup Store syntax used — flag Options Store syntax (`state: () => ({})`, `actions: {}`, etc.)
- [ ] Store file follows `useXxxStore.ts` naming and lives in `src/stores/` — flag misplaced or misnamed files
- [ ] Store is never called at module top level — flag `useXxxStore()` calls outside `setup()` or lifecycle hooks
- [ ] Server-fetched data lives in stores — flag components that own remote data locally with `ref`/`reactive`
- [ ] Local UI state (loading spinners, modal open state) stays in components — flag stores bloated with UI-only state
- [ ] Reactive state from stores is destructured with `storeToRefs` — flag `const { count } = useXxxStore()` which breaks reactivity

---

### E. Composables

- [ ] All composables are prefixed with `use` — flag helpers that return reactive state without the prefix
- [ ] Composables live in `src/composables/` — flag reusable logic inlined inside components
- [ ] VueUse primitives used where applicable — flag custom re-implementations of `useLocalStorage`, `useFetch`, `useDebounce`, `useEventListener`, etc.
- [ ] VueUse composables are not called inside plain `.ts` utility files — they require component instance context
- [ ] Composables return a plain object of named refs and functions — flag `reactive()` return values that break destructuring

---

### F. Routing

- [ ] Route names are kebab-case strings — flag PascalCase or camelCase route names
- [ ] All page components are lazy-loaded — flag eager imports used directly in route definitions
- [ ] `<RouterView>` has a matching named route — flag named `<RouterView>` that may render nothing silently

---

### G. Error Handling

- [ ] No silent `catch` blocks — flag every `catch` that does nothing, or only `console.log` without re-throwing or surfacing
- [ ] Errors funneled through `useErrorHandler` — flag scattered ad-hoc `try/catch` that duplicates central logic
- [ ] Raw error messages and stack traces are not rendered in the UI — flag `{{ error.message }}` or `{{ error.stack }}` in templates
- [ ] Async actions in stores reset `error` at the start of each call and populate it on failure — flag missing error state management

---

### H. Styling

- [ ] No hardcoded color or size values in `<style scoped>` — flag hex codes, raw `px` spacing values, etc.
- [ ] CSS custom properties used for theming — suggest `var(--color-primary)` patterns where hardcoding is found
- [ ] No layout styles mixed with component styles — utility classes handle layout, scoped styles handle the component's own appearance

---

### I. General Code Quality

- [ ] No dead code — flag commented-out blocks, unreachable branches, exported symbols never referenced
- [ ] No magic numbers or strings — flag unexplained literals that should be named constants
- [ ] Functions do one thing — flag functions longer than ~30 lines that mix concerns
- [ ] `v-for` always has a `:key` — flag missing or index-only keys where a stable unique ID exists
- [ ] No `reactive()` return values from composables or stores — returning a `reactive()` object silently breaks destructuring

---

### J. Tests

- [ ] A test file exists alongside the source — flag `Foo.vue` with no `Foo.test.ts`
- [ ] Test file uses `vi.fn()` — flag any `jest.fn()` references
- [ ] `setActivePinia(createPinia())` is called in `beforeEach` for store tests — flag tests that share store state across cases
- [ ] Composable tests use a `withSetup` wrapper when lifecycle hooks are involved — flag composables tested without component context
- [ ] Tests cover error paths and edge cases, not only the happy path — flag test suites with no failure-case coverage
- [ ] `vi.clearAllMocks()` or `vi.restoreAllMocks()` is called in `afterEach` when spies are used — flag tests that leak mock state

---

## Step 4 — Output format

Group every finding by severity using this exact structure:

### Errors — Must Fix

> These violate project conventions or will cause runtime or type errors.

For each: `[Line X] <Category> — <what is wrong> → <what to do instead>`

### Warnings — Should Fix

> These are convention deviations or code smells that will cause problems at scale.

For each: `[Line X] <Category> — <what is wrong> → <what to do instead>`

### Suggestions — Nice to Have

> These are improvements that would make the code cleaner or more idiomatic, but are not blocking.

For each: `[Line X] <Category> — <observation> → <suggested improvement>`

---

### Summary

End with two lines:

1. Overall quality assessment in one sentence
2. The single most important finding to address first

---

## Tone

Be direct and specific. Do not soften findings with "you might want to consider". If something is wrong, say it is wrong. Only include findings — do not narrate the absence of issues or praise correct code.

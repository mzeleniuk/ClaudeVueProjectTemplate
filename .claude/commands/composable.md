---
name: composable
description: Scaffold a new Vue 3 composable following project conventions. Use when creating a reusable logic hook, stateful utility, or shared behavior. Example: /composable useAuth or /composable useNotification
argument-hint: <useComposableName> [optional description]
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep
---

Scaffold a new Vue 3 composable for this project.

`$ARGUMENTS` contains the composable name and an optional description.
`$ARGUMENTS[0]` is the camelCase composable name starting with `use` (e.g. `useAuth`, `useNotification`).
Any remaining words describe its responsibility.

If no name is provided, ask the user for one before proceeding.

---

## Step 1 — Validate the name

The name must start with `use`. If it does not, stop and tell the user:

> Composable names must be prefixed with `use` (e.g. `useXxx`). Please provide a corrected name.

Then run Glob for `src/composables/<name>.ts`. If the file already exists, stop and ask the user whether to overwrite it.

---

## Step 2 — Check if a store is the right home

Before scaffolding, apply this rule from the project conventions:

> Keep server-fetched data in stores; keep local UI state in components.
> Composables are for reusable client-side logic or state shared across multiple components.

If the user's description is primarily about fetching, caching, or mutating remote data that needs to be shared across the app, stop and say:

> This sounds like it belongs in a Pinia store (`src/stores/useXxxStore.ts`) rather than a composable. Stores own server-fetched data. Use a composable when the logic is reusable client-side behavior that is not inherently global. Would you like to proceed as a composable, or switch to a store?

Continue only when confirmed.

---

## Step 3 — Check for a VueUse equivalent

Before writing custom logic, check whether VueUse already covers the requirement. Common cases:

| If the user wants…                     | Suggest VueUse instead                         |
| -------------------------------------- | ---------------------------------------------- |
| Persist state to localStorage          | `useLocalStorage`                              |
| Debounce or throttle a value           | `useDebounceFn`, `useThrottleFn`               |
| Fetch data with reactive state         | `useFetch`                                     |
| Observe element resize or intersection | `useResizeObserver`, `useIntersectionObserver` |
| Track mouse or pointer position        | `useMouse`                                     |
| Detect media query breakpoints         | `useMediaQuery`                                |
| Manage event listeners safely          | `useEventListener`                             |
| Clone or manipulate dates reactively   | `useDateFormat`                                |

If a VueUse primitive covers the requirement, tell the user which one to use instead and stop. Only proceed if the logic is genuinely custom or wraps VueUse with meaningful domain behavior.

---

## Step 4 — Gather requirements

Ask the user the following questions in a single message. Skip any question whose answer is obvious from the name and description.

1. **Parameters** — what arguments does the composable accept, if any? For each: name, TypeScript type, required or optional.
2. **Returned state** — what reactive values does it expose? For each: name and type (e.g. `const items: Ref<Item[]>`).
3. **Returned actions** — what functions does it expose? For each: name, parameters, and return type.
4. **Side effects** — does it set up watchers, event listeners, intervals, or timers? If yes, are they cleaned up on `onUnmounted`?
5. **Dependencies** — does it call other composables, use a Pinia store, or rely on the component instance context (i.e. must it be called inside `setup()`)?

---

## Step 5 — Generate the composable

Write the file to `src/composables/<name>.ts` using the matching canonical structure below.

### Non-negotiable rules

- Named export only — never a default export from a `.ts` file
- Function name matches the filename: `useNotification` lives in `useNotification.ts`
- Parameters typed explicitly — never `any`; use `unknown` with narrowing if the type is genuinely uncertain
- Return value is a plain object of named refs and functions — never return a single `reactive()` object (it loses type information on destructure)
- All imports use the `@/` alias — never relative `../../` paths across feature boundaries
- No `enum` — use `as const` maps
- `interface` over `type` for object shapes
- If the composable sets up side effects (watchers, listeners, timers), always clean them up in `onUnmounted` or use a VueUse composable that handles cleanup automatically
- Never call VueUse composables inside plain utility functions — they require the component instance context; this composable must itself be called inside `setup()` or `<script setup>` if it uses them

---

### Canonical structure: stateful composable (reactive state + actions)

Path: `src/composables/useXxx.ts`

```ts
import { ref, computed } from "vue";

interface Item {
  id: string;
  // shape
}

export function useXxx() {
  const items = ref<Item[]>([]);
  const isLoading = ref(false);

  const count = computed(() => items.value.length);

  function add(item: Item): void {
    items.value.push(item);
  }

  function remove(id: string): void {
    items.value = items.value.filter((i) => i.id !== id);
  }

  return { items, isLoading, count, add, remove };
}
```

---

### Canonical structure: composable with parameters

```ts
import { ref, watch } from "vue";
import type { Ref } from "vue";

export function useXxx(input: Ref<string>) {
  const result = ref("");

  watch(input, (value) => {
    result.value = transform(value);
  });

  return { result };
}

function transform(value: string): string {
  return value.trim();
}
```

Rules:

- Accept reactive inputs as `Ref<T>` or `ComputedRef<T>` so callers can pass reactive values
- Pure helper functions used only by this composable are module-level, not exported

---

### Canonical structure: composable with side effects and cleanup

```ts
import { ref, onMounted, onUnmounted } from "vue";

export function useXxx() {
  const value = ref<number>(0);
  let intervalId: ReturnType<typeof setInterval> | undefined;

  onMounted(() => {
    intervalId = setInterval(() => {
      value.value++;
    }, 1000);
  });

  onUnmounted(() => {
    if (intervalId !== undefined) {
      clearInterval(intervalId);
    }
  });

  return { value };
}
```

Rules:

- Every `setInterval`, `setTimeout`, `addEventListener`, and `MutationObserver` must have a matching cleanup in `onUnmounted`
- Prefer VueUse equivalents (`useEventListener`, `useIntervalFn`) which handle cleanup automatically

---

### Canonical structure: composable wrapping VueUse with domain behavior

```ts
import { useLocalStorage } from "@vueuse/core";
import { computed } from "vue";

interface Preferences {
  theme: "light" | "dark";
  language: string;
}

const defaults: Preferences = {
  theme: "light",
  language: "en",
};

export function usePreferences() {
  const preferences = useLocalStorage<Preferences>("app:preferences", defaults);

  const isDark = computed(() => preferences.value.theme === "dark");

  function setTheme(theme: Preferences["theme"]): void {
    preferences.value.theme = theme;
  }

  return { preferences, isDark, setTheme };
}
```

Rules:

- Wrap VueUse primitives when you need domain-specific naming, derived state, or typed defaults
- Do not re-implement what VueUse already provides — wrap it instead

---

### TypeScript patterns

**as const map instead of enum:**

```ts
// ✅ correct
const Status = { Idle: "idle", Loading: "loading", Error: "error" } as const;
type Status = (typeof Status)[keyof typeof Status];

// ❌ never
enum Status {
  Idle,
  Loading,
  Error,
}
```

**interface over type for object shapes:**

```ts
// ✅ correct
interface User {
  id: string;
  name: string;
}

// ❌ avoid for object shapes
type User = { id: string; name: string };
```

**unknown + narrowing instead of any:**

```ts
// ✅ correct
function handleError(error: unknown): void {
  if (error instanceof Error) {
    console.error(error.message);
  }
}

// ❌ never
function handleError(error: any): void {
  console.error(error.message);
}
```

---

## Step 6 — Print a creation summary

After writing the file, output:

```
Created:    src/composables/<name>.ts
Parameters: <name: Type, name?: Type> or none
Returns:
  State:    <name: Ref<Type>, name: ComputedRef<Type>> or none
  Actions:  <name(params): ReturnType> or none
Side effects: <watchers / listeners / timers — with cleanup> or none
VueUse deps:  <useFoo, useBar> or none
```

If the composable requires component instance context (uses `onMounted`, `onUnmounted`, watchers, or VueUse composables), also output:

```
⚠ Must be called inside <script setup> or setup() — not in plain .ts utility files.
```

---

## Tone

Generate only what was asked for. No `// TODO` placeholders, no speculative boilerplate. Omit any section that is not needed. Helper functions that are only used internally stay in the same file but are not exported.

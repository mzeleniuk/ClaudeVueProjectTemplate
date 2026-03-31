---
name: store
description: Scaffold a new Pinia store following project conventions. Use when creating a store for server-fetched data, shared application state, or cross-component state. Example: /store useCartStore or /store useUserStore
argument-hint: <useXxxStore> [optional description]
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep
---

Scaffold a new Pinia store for this project.

`$ARGUMENTS` contains the store name and an optional description.
`$ARGUMENTS[0]` is the camelCase store name (e.g. `useCartStore`, `useUserStore`).
Any remaining words describe its responsibility.

If no name is provided, ask the user for one before proceeding.

---

## Step 1 — Validate the name

The name must:

- Start with `use`
- End with `Store`

If it does not match the pattern `useXxxStore`, stop and tell the user:

> Store names must follow the pattern `useXxxStore` (e.g. `useCartStore`). Please provide a corrected name.

Then run Glob for `src/stores/<name>.ts`. If the file already exists, stop and ask the user whether to overwrite it.

---

## Step 2 — Check if a composable is the right home

Before scaffolding, apply this rule from the project conventions:

> Keep server-fetched data in stores; keep local UI state in components.

If the user's description is purely about reusable client-side behavior with no server data, no cross-route state, and no need for global singleton access, stop and say:

> This sounds like it might belong in a composable (`src/composables/useXxx.ts`) rather than a store. Stores are for server-fetched data and state that must survive navigation or be shared across unrelated parts of the app. Composables are for reusable logic scoped to a component tree. Would you like to proceed as a store, or switch to a composable?

Continue only when confirmed.

---

## Step 3 — Gather requirements

Ask the user the following questions in a single message. Skip any question whose answer is obvious from the name and description.

1. **State** — what data does the store hold? For each piece: name, TypeScript type, and initial value.
2. **Getters** — what derived/computed values does it expose? For each: name, return type, and the logic it derives.
3. **Actions** — what mutations or async operations does it perform? For each: name, parameters, return type, and whether it calls an API.
4. **API calls** — if it fetches data, what endpoints or service functions does it use? Does it need loading and error state?
5. **Persistence** — does any state need to survive a page refresh (e.g. via `useLocalStorage` from VueUse)?
6. **Store ID** — confirm the Pinia store ID string to use (default: the store name in kebab-case without `use` and `Store`, e.g. `useCartStore` → `'cart'`).

---

## Step 4 — Generate the store

Write the file to `src/stores/<name>.ts` using the matching canonical structure below.

### Non-negotiable rules

- **Setup Store syntax only** — never Options Store (`state: () => ({})`, `getters: {}`, `actions: {}`)
- Named export only — never a default export from a `.ts` file
- Store ID is a kebab-case string derived from the store name — never a PascalCase or camelCase string
- Pinia store is never called at module top level — only inside `setup()`, `<script setup>`, or lifecycle hooks
- State is `ref()` or `reactive()` — getters are `computed()` — actions are plain `function`s
- Never use `reactive()` for the return value — always return a plain object of named refs, computeds, and functions so consumers can destructure safely
- Async actions always have matching `isLoading` and `error` state unless the caller handles that themselves
- No `any` — use specific types or `unknown` with explicit narrowing
- No `enum` — use `as const` maps
- `interface` over `type` for object shapes
- All imports use the `@/` alias — never relative `../../` paths across feature boundaries
- Never expose raw error messages or stack traces — surface them via `useErrorHandler` or a typed error state

---

### Canonical structure: basic store (synchronous state)

Path: `src/stores/useXxxStore.ts`

```ts
import { ref, computed } from "vue";
import { defineStore } from "pinia";

interface Item {
  id: string;
  name: string;
}

export const useXxxStore = defineStore("xxx", () => {
  const items = ref<Item[]>([]);

  const count = computed(() => items.value.length);

  function add(item: Item): void {
    items.value.push(item);
  }

  function remove(id: string): void {
    items.value = items.value.filter((i) => i.id !== id);
  }

  return { items, count, add, remove };
});
```

---

### Canonical structure: async store (server-fetched data)

```ts
import { ref, computed } from "vue";
import { defineStore } from "pinia";

interface Post {
  id: string;
  title: string;
  body: string;
}

export const usePostStore = defineStore("post", () => {
  const posts = ref<Post[]>([]);
  const isLoading = ref(false);
  const error = ref<string | null>(null);

  const count = computed(() => posts.value.length);

  async function fetchAll(): Promise<void> {
    isLoading.value = true;
    error.value = null;
    try {
      const response = await fetch("/api/posts");
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      posts.value = (await response.json()) as Post[];
    } catch (err) {
      error.value = err instanceof Error ? err.message : "Unknown error";
    } finally {
      isLoading.value = false;
    }
  }

  async function create(payload: Omit<Post, "id">): Promise<void> {
    isLoading.value = true;
    error.value = null;
    try {
      const response = await fetch("/api/posts", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const created = (await response.json()) as Post;
      posts.value.push(created);
    } catch (err) {
      error.value = err instanceof Error ? err.message : "Unknown error";
    } finally {
      isLoading.value = false;
    }
  }

  return { posts, isLoading, error, count, fetchAll, create };
});
```

Rules:

- `isLoading` and `error` are reset at the start of every async action
- `finally` always resets `isLoading` — never rely on the happy path to do it
- Never render `error.value` directly in the UI — pass it to `useErrorHandler` or show a generic message

---

### Canonical structure: store with persisted state (survives refresh)

```ts
import { computed } from "vue";
import { defineStore } from "pinia";
import { useLocalStorage } from "@vueuse/core";

interface UserPreferences {
  theme: "light" | "dark";
  language: string;
}

const defaults: UserPreferences = {
  theme: "light",
  language: "en",
};

export const usePreferencesStore = defineStore("preferences", () => {
  const preferences = useLocalStorage<UserPreferences>(
    "app:preferences",
    defaults,
  );

  const isDark = computed(() => preferences.value.theme === "dark");

  function setTheme(theme: UserPreferences["theme"]): void {
    preferences.value.theme = theme;
  }

  return { preferences, isDark, setTheme };
});
```

Rules:

- Use `useLocalStorage` from VueUse for persistence — never manually call `localStorage.getItem/setItem`
- Always provide typed defaults — never rely on `undefined` initial state for persisted values
- Storage key uses `app:` namespace prefix to avoid collisions

---

### Canonical structure: store consumed in a component

Show the user how to consume the store correctly. Reactive destructuring requires `storeToRefs`:

```vue
<script setup lang="ts">
import { storeToRefs } from "pinia";
import { useXxxStore } from "@/stores/useXxxStore";

const store = useXxxStore();

// storeToRefs preserves reactivity for state and getters
const { items, count, isLoading, error } = storeToRefs(store);

// Actions are plain functions — destructure directly, no storeToRefs needed
const { fetchAll, create } = store;
</script>
```

Never destructure state directly without `storeToRefs`:

```ts
// ❌ breaks reactivity — items and count become plain values
const { items, count } = useXxxStore();
```

---

### TypeScript patterns

**as const map instead of enum:**

```ts
// ✅ correct
const SortOrder = { Asc: "asc", Desc: "desc" } as const;
type SortOrder = (typeof SortOrder)[keyof typeof SortOrder];

// ❌ never
enum SortOrder {
  Asc,
  Desc,
}
```

**interface over type for object shapes:**

```ts
// ✅ correct
interface User {
  id: string;
  email: string;
}

// ❌ avoid for object shapes
type User = { id: string; email: string };
```

**unknown + narrowing instead of any:**

```ts
// ✅ correct
catch (err) {
  error.value = err instanceof Error ? err.message : 'Unknown error'
}

// ❌ never
catch (err: any) {
  error.value = err.message
}
```

---

## Step 5 — Print a creation summary

After writing the file, output:

```
Created:  src/stores/<name>.ts
Store ID: '<kebab-case-id>'
State:    <name: Ref<Type>, name: Ref<Type>> or none
Getters:  <name: ComputedRef<Type>> or none
Actions:  <name(params): ReturnType> or none
Async:    <yes — includes isLoading + error state> or no
Persisted: <key: 'storage-key', fields: name, name> or none
```

Always append the correct consumption pattern:

```
Usage in components:

  import { storeToRefs } from 'pinia'
  import { <name> } from '@/stores/<name>'

  const store = <name>()
  const { <state>, <getters> } = storeToRefs(store)
  const { <actions> } = store
```

---

## Tone

Generate only what was asked for. No `// TODO` placeholders, no speculative boilerplate. Omit any section (getters, persistence, etc.) that is not needed. Internal helper functions used only by the store are module-level and not exported.

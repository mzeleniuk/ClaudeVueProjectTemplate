---
paths:
  - "src/stores/**/*.ts"
---

# Pinia Store Patterns

## Always use Setup Store syntax

Never use the Options Store (`defineStore({ state, getters, actions })`).

```ts
// ✅ Setup Store
import { defineStore } from "pinia";
import { ref, computed } from "vue";

export const useUserStore = defineStore("user", () => {
  // state → ref / reactive
  const currentUser = ref<User | null>(null);
  const isLoading = ref(false);

  // getters → computed
  const isAuthenticated = computed(() => currentUser.value !== null);

  // actions → plain async functions
  async function fetchUser(id: string): Promise<void> {
    isLoading.value = true;
    try {
      currentUser.value = await api.getUser(id);
    } catch (e) {
      useErrorHandler().handle(e);
    } finally {
      isLoading.value = false;
    }
  }

  return { currentUser, isLoading, isAuthenticated, fetchUser };
});

// ❌ never Options Store
export const useUserStore = defineStore("user", {
  state: () => ({ currentUser: null }),
  actions: { fetchUser() {} },
});
```

## Naming and file conventions

- File: `useXxxStore.ts` inside `src/stores/`
- Store id (first `defineStore` arg): camelCase, matches filename without the `use` prefix and `Store` suffix
- Export: named export — `export const useUserStore`

## What belongs in a store vs a component

| Put in store                   | Keep in component               |
| ------------------------------ | ------------------------------- |
| Server-fetched data            | Form field values               |
| Auth/session state             | Modal open/close                |
| Data shared across routes      | Hover / focus state             |
| Derived server data (computed) | Loading for local-only requests |

## Critical constraints

- Never call a store at module top level — Pinia is not available before `app.use(pinia)`:

```ts
// ❌ module top level
const store = useUserStore(); // crashes

// ✅ inside setup() / <script setup> / composable / action
const store = useUserStore();
```

- Never import one store into another at the top level; call it inside the action where it is needed:

```ts
// ✅
async function syncCart() {
  const authStore = useAuthStore(); // called inside action, safe
  if (!authStore.isAuthenticated) return;
}
```

- Return only what consumers actually need — do not spread the entire internal state into the return object

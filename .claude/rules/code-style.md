---
paths:
  - "src/**/*.ts"
  - "src/**/*.vue"
---

# Code Style and TypeScript Conventions

## TypeScript first

Use TypeScript in every file. Prefer `interface` over `type` for object shapes — interfaces are extendable and support declaration merging:

```ts
// ✅
interface User {
  id: string;
  name: string;
}

// ❌ avoid for object shapes
type User = {
  id: string;
  name: string;
};
```

Never use `enum` — use `as const` maps instead:

```ts
// ✅
const Status = { Active: "active", Inactive: "inactive" } as const;
type Status = (typeof Status)[keyof typeof Status];

// ❌
enum Status {
  Active,
  Inactive,
}
```

Never use `any` — use `unknown` and narrow explicitly:

```ts
// ✅
function parse(raw: unknown): User {
  if (!isUser(raw)) throw new Error("Invalid payload");
  return raw;
}

// ❌
function parse(raw: any) {
  return raw;
}
```

## Functional and declarative patterns

Avoid classes. Prefer plain functions, composables, and `const` arrow functions:

```ts
// ✅
export function formatDate(iso: string): string {
  return new Intl.DateTimeFormat("en-US").format(new Date(iso));
}

// ❌
class DateFormatter {
  format(iso: string) { ... }
}
```

Favor iteration and modularization over copy-pasted blocks. If the same logic appears in two places, extract it into a composable (`src/composables/`) or a utility (`src/utils/`).

## Composition API — `<script setup>` only

Always use `<script setup lang="ts">`. Never use Options API or `defineComponent`:

```vue
<!-- ✅ -->
<script setup lang="ts">
const count = ref(0);
</script>

<!-- ❌ -->
<script lang="ts">
export default defineComponent({
  data() {
    return { count: 0 };
  },
});
</script>
```

## Composables for shared logic

Extract any logic that is reused across two or more components into a composable in `src/composables/`. Name it `useXxx`:

```ts
// src/composables/useCounter.ts
export function useCounter(initial = 0) {
  const count = ref(initial);
  const increment = () => count.value++;
  const reset = () => (count.value = initial);
  return { count, increment, reset };
}
```

Do not duplicate reactive logic inline across components — extract it.

## Naming conventions

| Target              | Convention       | Example                          |
| ------------------- | ---------------- | -------------------------------- |
| Component files     | PascalCase       | `UserCard.vue`, `BaseButton.vue` |
| Composables         | `useXxx.ts`      | `useAuth.ts`                     |
| Pinia stores        | `useXxxStore.ts` | `useCartStore.ts`                |
| Pure utilities      | camelCase        | `formatDate.ts`                  |
| Functions / exports | named export     | `export function fetchUser`      |

Default exports are only used for `.vue` component files (Vue ecosystem convention). Everything else uses named exports.

## Imports

Always use the `@/` alias for `src/`. Never use deep relative paths across feature boundaries:

```ts
// ✅
import { useAuthStore } from "@/stores/useAuthStore";

// ❌
import { useAuthStore } from "../../stores/useAuthStore";
```

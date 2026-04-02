---
paths:
  - "src/**/*.vue"
---

# Vue Component Patterns

## Block order

Always write blocks in this order — never rearrange:

```vue
<script setup lang="ts">
// 1. external imports
// 2. interface/type declarations
// 3. defineProps / defineEmits / defineModel
// 4. store and composable calls
// 5. reactive state
// 6. computed
// 7. functions
// 8. lifecycle hooks (onMounted, onUnmounted, …)
</script>

<template>
  <!-- markup -->
</template>

<style scoped>
/* CSS custom properties only */
</style>
```

Omit `<style scoped>` and any other block entirely if it is not needed — never leave empty blocks.

## Props and emits

Always use the generic `<{}>` syntax — never runtime prop definitions:

```ts
// ✅
interface Props {
  label: string;
  count?: number;
}
const props = defineProps<Props>();

const emit = defineEmits<{
  select: [id: string];
  close: [];
}>();

// ❌ never
defineProps({ label: String });
```

## Two-way binding

Use `defineModel()` — never the manual `modelValue` + `update:modelValue` pattern:

```ts
// ✅
const value = defineModel<string>();
const open = defineModel<boolean>("open");

// ❌ never
const props = defineProps<{ modelValue: string }>();
const emit = defineEmits<{ "update:modelValue": [v: string] }>();
```

## Template rules

- Always bind `:key` on `v-for` — use a stable unique id, never the array index
- Prefer `v-show` for frequent toggling, `v-if` for conditional mounting
- Name event handlers `handle<Event>`: `@click="handleClick"`, `@submit="handleSubmit"`

## Component-type constraints

| Type          | Store access | Props       | Slots               |
| ------------- | ------------ | ----------- | ------------------- |
| `Base` prefix | ❌ none      | ✅ required | ✅ encouraged       |
| `The` prefix  | ✅ direct    | ❌ none     | ✅ at least default |
| `Page` suffix | ✅ direct    | rarely      | optional            |
| Feature       | ✅ if needed | ✅          | optional            |

Base components are pure UI — they must not read from or write to any store.

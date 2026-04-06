---
name: component
description: Scaffold a new Vue 3 component following project conventions. Use when creating a component, UI element, layout wrapper, or page shell. Example: /component BaseButton or /component UserCard
argument-hint: <ComponentName> [optional description]
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep
---

Scaffold a new Vue 3 component for this project.

`$ARGUMENTS` contains the component name and an optional description.
`$ARGUMENTS[0]` is the PascalCase component name. Any remaining words describe its purpose.

If no name is provided, ask the user for one before proceeding.

---

## Step 0 — Load project conventions

Before doing anything else, read these two rule files:

1. `.claude/rules/code-style.md` — TypeScript conventions (interface over type, as const maps over enums, unknown over any, naming rules)
2. `.claude/rules/vue-component-patterns.md` — block order, props/emits/model syntax, template rules, and component-type store-access constraints

Apply every rule from both files when generating the component. Do not proceed to Step 1 until both files have been read.

---

## Step 1 — Determine the component type

Derive the type and target path from the component name:

| Name pattern  | Type                       | Target path       |
| ------------- | -------------------------- | ----------------- |
| `Base` prefix | Generic reusable primitive | `src/components/` |
| `The` prefix  | Singleton layout component | `src/layouts/`    |
| `Page` suffix | Route-level page           | `src/pages/`      |
| anything else | Feature-specific component | `src/components/` |

Then run Glob for `src/**/<ComponentName>.vue`. If the file already exists, stop and ask the user whether to overwrite it.

---

## Step 2 — Gather requirements

Ask the user the following questions in a single message. Skip any question whose answer is obvious from the component name and description.

1. **Props** — what data does it accept? For each: name, TypeScript type, required or optional.
2. **Emits** — what events does it fire? For each: event name and payload type.
3. **v-model** — does it need a two-way binding? If yes, what is the value type?
4. **Slots** — does it expose a default slot, named slots, or none?
5. **Dependencies** — does it use a Pinia store or composable? If yes, which one(s)?

Examples where you can skip asking and infer directly:

- `BaseButton` → props: `label: string`, `loading?: boolean`, `disabled?: boolean`; emits: `click`
- `BaseModal` → props: `title: string`; model: `boolean` (open/close); slots: default
- `TheHeader` → no props (singleton); uses a nav store if navigation is dynamic

---

## Step 3 — Generate the component

Write the file to the path determined in Step 1 using the matching canonical structure below.

### Non-negotiable rules

- `<script setup lang="ts">` — always first block; never Options API or `defineComponent`
- Props: `defineProps<Props>()` with the generic syntax — never runtime prop definitions
- Emits: `defineEmits<{ eventName: [payload: Type] }>()` — only if the component actually emits
- v-model: `defineModel<Type>()` — never the manual `modelValue` prop + `update:modelValue` emit pattern
- Imports: `@/` alias only — never relative `../../` paths across feature boundaries
- TypeScript: no `any`, no `enum` — use specific types, `unknown` with narrowing, and `as const` maps
- Styles: `<style scoped>` using CSS custom properties only — never hardcoded hex codes or magic `px` values
- Omit any block (`emits`, `style`, `slots`) entirely if it is not needed — never leave empty blocks

---

### Canonical structure: Base component (generic reusable primitive)

Path: `src/components/BaseXxx.vue`

```vue
<script setup lang="ts">
interface Props {
  // required and optional props
}

const props = defineProps<Props>();

const emit = defineEmits<{
  // eventName: [payload: Type]
}>();
</script>

<template>
  <!-- pure UI, no business logic -->
</template>

<style scoped>
/* CSS custom properties only */
</style>
```

Rules:

- No store access — Base components are pure UI primitives
- Emit user interactions; never mutate external state directly
- Expose slots when inner content should be composable by the parent

---

### Canonical structure: The component (singleton layout wrapper)

Path: `src/layouts/TheXxx.vue`

```vue
<script setup lang="ts">
// import stores directly — singletons configure themselves
</script>

<template>
  <header>
    <slot />
  </header>
</template>

<style scoped>
/* CSS custom properties only */
</style>
```

Rules:

- Never accept props — singletons are not configured from outside
- Always expose at least a default slot
- Call stores directly; never thread data down from `App.vue`

---

### Canonical structure: Page component (route-level view)

Path: `src/pages/XxxPage.vue`

```vue
<script setup lang="ts">
import { useRoute } from "vue-router";
// import useXxxStore from '@/stores/useXxxStore'
</script>

<template>
  <main>
    <!-- page content -->
  </main>
</template>

<style scoped>
/* CSS custom properties only */
</style>
```

Rules:

- Fetch and own data through stores; never call `fetch`/`axios` directly in the component
- Route name in the router must be kebab-case
- Must be registered as a lazy-loaded route (see Step 4)

---

### Canonical structure: Feature component (no special prefix)

Path: `src/components/XxxYyy.vue`

```vue
<script setup lang="ts">
interface Props {
  // props
}

const props = defineProps<Props>();
</script>

<template>
  <!-- markup -->
</template>

<style scoped>
/* CSS custom properties only */
</style>
```

---

### With v-model — always use defineModel()

```vue
<script setup lang="ts">
const value = defineModel<string>(); // default model
const open = defineModel<boolean>("open"); // named model
</script>
```

Never use the manual pattern:

```vue
<script setup lang="ts">
// ❌ never do this
const props = defineProps<{ modelValue: string }>();
const emit = defineEmits<{ "update:modelValue": [value: string] }>();
</script>
```

---

### With named slots

```vue
<template>
  <div>
    <slot name="header" />
    <slot />
    <!-- default slot -->
    <slot name="footer" />
  </div>
</template>
```

---

## Step 4 — Print a creation summary

After writing the file, output:

```
Created: <relative path>
Type:    <Base | The | Page | Feature>
Props:   <prop: Type, prop?: Type> or none
Emits:   <eventName(PayloadType)> or none
Model:   <Type> or none
Slots:   <default, header, footer, ...> or none
```

If the component is a **Page** type, also output:

```
Next step — add a lazy-loaded route to src/router/index.ts:

  {
    path: '/your-path',
    name: 'your-route-name',       ← kebab-case
    component: () => import('@/pages/<ComponentName>.vue'),
  }
```

---

## Tone

Generate only what was asked for. No `// TODO` placeholders, no speculative boilerplate. If a section is not needed, omit it entirely.

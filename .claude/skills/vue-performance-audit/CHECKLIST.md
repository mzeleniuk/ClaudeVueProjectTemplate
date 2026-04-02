# Vue 3 Performance Checklist

## Reactivity

- [ ] `ref` used for primitives; `reactive` only for objects where spread is needed
- [ ] No `.value` access in non-reactive contexts (utility `.ts` files)
- [ ] Large derived lists use `computed`, not recalculated in the template
- [ ] `shallowRef` / `shallowReactive` used for large objects that don't need deep tracking
- [ ] `toRefs` used when destructuring reactive objects (preserves reactivity)

## Rendering

- [ ] Every `v-for` has a stable `:key` (not array index for dynamic lists)
- [ ] `v-if` and `v-for` never on the same element — use a wrapping `<template>`
- [ ] Heavy components use `v-memo` or are wrapped in `<KeepAlive>` where appropriate
- [ ] `v-show` preferred over `v-if` for frequent toggles

## Composables and Stores

- [ ] Composables don't create new watchers/effects on every call — side effects are scoped properly
- [ ] Pinia getters that filter/sort use `computed()` so they memoize
- [ ] `storeToRefs` used when destructuring store state (preserves reactivity)

## Async and Loading

- [ ] All route-level pages lazy-loaded via `() => import(...)`
- [ ] Heavy third-party components use `defineAsyncComponent`
- [ ] `useFetch` / `useAsyncData` from VueUse preferred over manual fetch in lifecycle hooks

## Bundle

- [ ] No wildcard imports from large libraries
- [ ] `vite-plugin-visualizer` (or equivalent) run periodically to check chunk sizes

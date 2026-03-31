---
name: test
description: Generate Vitest unit tests for a component, composable, store, or utility. Use when writing tests for an existing source file. Example: /test src/components/BaseButton.vue or /test src/stores/useCartStore.ts
argument-hint: <path/to/SourceFile>
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep
---

Generate Vitest unit tests for the file provided in `$ARGUMENTS`.

`$ARGUMENTS` is the path to the source file to test (e.g. `src/components/BaseButton.vue`).

If no path is provided, ask the user which file to test before proceeding.

---

## Step 1 — Locate and read the source file

Read the full source file at `$ARGUMENTS`. If the file does not exist, stop and tell the user:

> File not found: `$ARGUMENTS`. Please provide a valid path to an existing source file.

Understand the file completely before writing a single test — its exports, props, emits, reactive state, actions, edge cases, and error branches.

---

## Step 2 — Determine the subject type

Classify the file using these rules:

| File pattern              | Subject type |
| ------------------------- | ------------ |
| `src/components/**/*.vue` | Component    |
| `src/layouts/**/*.vue`    | Component    |
| `src/pages/**/*.vue`      | Component    |
| `src/composables/use*.ts` | Composable   |
| `src/stores/use*Store.ts` | Store        |
| `src/utils/**/*.ts`       | Utility      |

The subject type determines which canonical test structure to use in Step 4.

---

## Step 3 — Locate or plan the test file

Test files live next to their source. Derive the test file path by inserting `.test` before the extension:

| Source file                          | Test file                                 |
| ------------------------------------ | ----------------------------------------- |
| `src/components/BaseButton.vue`      | `src/components/BaseButton.test.ts`       |
| `src/composables/useNotification.ts` | `src/composables/useNotification.test.ts` |
| `src/stores/useCartStore.ts`         | `src/stores/useCartStore.test.ts`         |
| `src/utils/formatDate.ts`            | `src/utils/formatDate.test.ts`            |

Run Glob to check if the test file already exists. If it does, read it, then ask the user:

> A test file already exists at `<path>`. Do you want to (a) add new tests to it, or (b) regenerate it from scratch?

---

## Step 4 — Plan the test cases before writing

Before generating any code, output a numbered list of the test cases you plan to write. Group them by `describe` block. For each test case state:

- What it verifies
- What input or setup it requires
- What the expected output or assertion is

Wait for the user to confirm or adjust the plan before proceeding to Step 5.

---

## Step 5 — Generate the tests

Write the test file using the canonical structure for the subject type.

### Non-negotiable rules for all test types

- Use `vi.fn()` for all mocks — never `jest.fn()`
- Use `vi.spyOn()` to spy on module exports or methods
- Use `vi.mock()` at the top of the file to mock entire modules
- `describe` blocks group related cases — one `describe` per exported unit or feature
- Test names use plain language: `it('returns an empty array when no items exist')`
- Always call `vi.clearAllMocks()` or `vi.restoreAllMocks()` in `afterEach` when spies or mocks are used
- No `any` in test code — type every variable explicitly
- Imports use the `@/` alias — never relative `../../` paths across feature boundaries
- Never test implementation details — test observable behaviour (return values, rendered output, emitted events, state changes)

---

### Canonical structure: Component test

```ts
import { mount } from "@vue/test-utils";
import { describe, it, expect, vi, afterEach } from "vitest";
import BaseButton from "@/components/BaseButton.vue";

describe("BaseButton", () => {
  afterEach(() => {
    vi.clearAllMocks();
  });

  describe("rendering", () => {
    it("renders the label prop", () => {
      const wrapper = mount(BaseButton, {
        props: { label: "Submit" },
      });
      expect(wrapper.text()).toContain("Submit");
    });

    it("renders as disabled when the disabled prop is true", () => {
      const wrapper = mount(BaseButton, {
        props: { label: "Submit", disabled: true },
      });
      expect(wrapper.attributes("disabled")).toBeDefined();
    });
  });

  describe("interactions", () => {
    it("emits a click event when clicked", async () => {
      const wrapper = mount(BaseButton, {
        props: { label: "Submit" },
      });
      await wrapper.trigger("click");
      expect(wrapper.emitted("click")).toHaveLength(1);
    });

    it("does not emit a click event when disabled", async () => {
      const wrapper = mount(BaseButton, {
        props: { label: "Submit", disabled: true },
      });
      await wrapper.trigger("click");
      expect(wrapper.emitted("click")).toBeUndefined();
    });
  });
});
```

**Component test checklist — cover all of these that apply:**

- [ ] Renders correctly with required props only
- [ ] Renders correctly with all optional props provided
- [ ] Conditional rendering (`v-if`, `v-show`) toggles as expected
- [ ] Each `v-for` list renders the correct number of elements
- [ ] Each user interaction (click, input, submit) emits the correct event with the correct payload
- [ ] `v-model` binding updates the model value when the user interacts
- [ ] Slots render the provided content
- [ ] Loading and error states render the correct UI
- [ ] Disabled or readonly states prevent interactions

**Testing slots:**

```ts
it("renders default slot content", () => {
  const wrapper = mount(BaseCard, {
    slots: { default: "<p>Card content</p>" },
  });
  expect(wrapper.find("p").text()).toBe("Card content");
});
```

**Testing v-model:**

```ts
it("updates the model value on input", async () => {
  const wrapper = mount(BaseInput, {
    props: {
      modelValue: "",
      "onUpdate:modelValue": (value: string) =>
        wrapper.setProps({ modelValue: value }),
    },
  });
  await wrapper.find("input").setValue("hello");
  expect(wrapper.props("modelValue")).toBe("hello");
});
```

**Stubbing child components:**

```ts
const wrapper = mount(ParentComponent, {
  global: {
    stubs: { ChildComponent: true },
  },
});
```

---

### Canonical structure: Composable test

Composables that use lifecycle hooks or reactivity must be tested inside a mounted component wrapper. Use this `withSetup` helper:

```ts
import { mount } from "@vue/test-utils";
import type { App } from "vue";

function withSetup<T>(setup: () => T): [T, App] {
  let result!: T;
  const wrapper = mount({
    setup() {
      result = setup();
      return () => null;
    },
  });
  return [result, wrapper.vm.$.appContext.app];
}
```

Full composable test:

```ts
import { describe, it, expect, vi, afterEach } from "vitest";
import { withSetup } from "../test-utils/withSetup";
import { useNotification } from "@/composables/useNotification";

describe("useNotification", () => {
  afterEach(() => {
    vi.clearAllMocks();
  });

  it("starts with an empty notification list", () => {
    const [{ notifications }] = withSetup(() => useNotification());
    expect(notifications.value).toEqual([]);
  });

  it("adds a notification when add() is called", () => {
    const [{ notifications, add }] = withSetup(() => useNotification());
    add({ message: "Saved", type: "success" });
    expect(notifications.value).toHaveLength(1);
    expect(notifications.value[0].message).toBe("Saved");
  });

  it("removes a notification by id when remove() is called", () => {
    const [{ notifications, add, remove }] = withSetup(() => useNotification());
    add({ message: "Saved", type: "success" });
    const id = notifications.value[0].id;
    remove(id);
    expect(notifications.value).toEqual([]);
  });
});
```

**Composable test checklist — cover all of these that apply:**

- [ ] Initial state matches the expected defaults
- [ ] Each action mutates state correctly
- [ ] Computed/derived values update reactively when their dependencies change
- [ ] Async actions set `isLoading` to `true` during execution and `false` on completion
- [ ] Async actions populate an error value on failure
- [ ] Side effects (timers, listeners) are cleaned up when the component unmounts

**Testing cleanup:**

```ts
it("clears the interval on unmount", () => {
  const clearSpy = vi.spyOn(globalThis, "clearInterval");
  const [, app] = withSetup(() => usePolling());
  app.unmount();
  expect(clearSpy).toHaveBeenCalledTimes(1);
});
```

---

### Canonical structure: Store test

```ts
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { setActivePinia, createPinia } from "pinia";
import { useCartStore } from "@/stores/useCartStore";

describe("useCartStore", () => {
  beforeEach(() => {
    setActivePinia(createPinia());
  });

  afterEach(() => {
    vi.clearAllMocks();
  });

  describe("initial state", () => {
    it("starts with an empty cart", () => {
      const store = useCartStore();
      expect(store.items).toEqual([]);
      expect(store.count).toBe(0);
    });
  });

  describe("actions", () => {
    it("adds an item to the cart", () => {
      const store = useCartStore();
      store.add({ id: "1", name: "Widget", price: 9.99 });
      expect(store.items).toHaveLength(1);
      expect(store.count).toBe(1);
    });

    it("removes an item from the cart by id", () => {
      const store = useCartStore();
      store.add({ id: "1", name: "Widget", price: 9.99 });
      store.remove("1");
      expect(store.items).toEqual([]);
    });
  });

  describe("async actions", () => {
    it("sets isLoading to true while fetching", async () => {
      vi.stubGlobal(
        "fetch",
        vi.fn().mockResolvedValue({
          ok: true,
          json: async () => [],
        }),
      );
      const store = useCartStore();
      const promise = store.fetchAll();
      expect(store.isLoading).toBe(true);
      await promise;
      expect(store.isLoading).toBe(false);
    });

    it("populates error state when the request fails", async () => {
      vi.stubGlobal(
        "fetch",
        vi.fn().mockResolvedValue({
          ok: false,
          status: 500,
        }),
      );
      const store = useCartStore();
      await store.fetchAll();
      expect(store.error).toBe("HTTP 500");
      expect(store.isLoading).toBe(false);
    });
  });
});
```

**Store test checklist — cover all of these that apply:**

- [ ] Initial state matches the declared defaults
- [ ] Each getter returns the correct derived value
- [ ] Each synchronous action produces the expected state change
- [ ] Async actions set `isLoading` during execution and clear it on completion
- [ ] Async actions populate `error` on failure and clear it on retry
- [ ] `setActivePinia(createPinia())` is called in `beforeEach` — every test gets a fresh store

---

### Canonical structure: Utility test

```ts
import { describe, it, expect } from "vitest";
import { formatDate } from "@/utils/formatDate";

describe("formatDate", () => {
  it("formats a date as DD/MM/YYYY", () => {
    expect(formatDate(new Date("2024-01-15"))).toBe("15/01/2024");
  });

  it("returns an empty string for an invalid date", () => {
    expect(formatDate(new Date("not-a-date"))).toBe("");
  });

  it("handles leap day correctly", () => {
    expect(formatDate(new Date("2024-02-29"))).toBe("29/02/2024");
  });
});
```

**Utility test checklist — cover all of these that apply:**

- [ ] Happy path with typical input
- [ ] Boundary values (empty string, zero, `null`, `undefined`, empty array)
- [ ] Invalid input returns a safe fallback, not a thrown error or `undefined`
- [ ] Each documented edge case from comments or the function signature

---

### Mocking patterns

**Mock a module import:**

```ts
vi.mock("@/utils/formatDate", () => ({
  formatDate: vi.fn().mockReturnValue("01/01/2024"),
}));
```

**Mock fetch globally:**

```ts
vi.stubGlobal(
  "fetch",
  vi.fn().mockResolvedValue({
    ok: true,
    json: async () => ({ id: "1", name: "Item" }),
  }),
);
```

**Spy on a method without replacing it:**

```ts
const spy = vi.spyOn(console, "error").mockImplementation(() => undefined);
// ... test code ...
expect(spy).toHaveBeenCalledWith(expect.stringContaining("HTTP 500"));
```

**Advance timers:**

```ts
vi.useFakeTimers();
// ... trigger code that uses setTimeout/setInterval ...
vi.advanceTimersByTime(1000);
vi.useRealTimers();
```

---

## Step 6 — Print a creation summary

After writing the file, output:

```
Created:   <relative path to test file>
Subject:   <Component | Composable | Store | Utility>
Describes: <number> describe blocks
Tests:     <number> test cases
Covers:
  - <brief description of each test group>
```

If the composable test requires a `withSetup` helper and no shared test utility file exists yet, also output:

```
Note: the withSetup helper is inlined in this test file.
Consider extracting it to src/test-utils/withSetup.ts if multiple composable tests need it.
```

---

## Tone

Test names read as plain English sentences. No `// TODO` placeholders. Generate only the tests that were planned and confirmed in Step 4. If a behaviour is untestable without a significant refactor, note it in the summary rather than writing a test that defeats itself.

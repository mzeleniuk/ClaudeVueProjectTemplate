---
name: accessibility-audit
description: >-
  Audit Vue 3 components and pages for accessibility issues: semantic HTML,
  ARIA roles and attributes, keyboard navigation, focus management, dynamic
  content announcements, and color contrast (CSS custom properties). Use when
  the user mentions a11y, accessibility, screen readers, keyboard navigation,
  WCAG, or when preparing for a production or compliance review.
allowed-tools: Read, Grep, Glob
---

# Accessibility Audit

## Audit steps

1. **Semantic HTML in templates**
   - Grep `src/components/` and `src/pages/` for `<div @click` and `<span @click`
     that should be `<button>` or `<a>`.
   - Check that headings are hierarchical (`h1` → `h2` → `h3`), not skipped.
   - Verify form inputs are wrapped in `<label>` or linked via `for` / `aria-labelledby`.

2. **ARIA usage**
   - Flag `role` attributes that duplicate native semantics (e.g., `<button role="button">`).
   - Check that `aria-label` or `aria-labelledby` is present on icon-only buttons.
   - Verify `aria-expanded`, `aria-controls`, and `aria-haspopup` are toggled
     correctly in dropdowns and modals.

3. **Keyboard navigation**
   - Confirm interactive elements are reachable via Tab (no `tabindex="-1"` on
     focusable controls except intentional focus traps).
   - Check that modals and dialogs implement a focus trap (focus cycles inside
     while open; returns to trigger on close).
   - Verify `@keydown.esc` closes overlays.

4. **Dynamic content**
   - Look for content that updates without a page navigation — these need an
     `aria-live` region (`polite` for status messages, `assertive` for errors).
   - Check that loading states have `aria-busy="true"` and an accessible label.

5. **Images and icons**
   - Grep for `<img` missing `alt` attributes.
   - Verify decorative SVG icons have `aria-hidden="true"`.
   - Confirm meaningful icons (standalone buttons) have `aria-label`.

6. **Color and contrast (CSS layer)**
   - Check `src/assets/` for CSS custom property definitions.
   - Flag any hardcoded hex/rgb color values in `<style scoped>` blocks that
     bypass the theming system — these are untestable for contrast at a glance.

## Output format

Group findings by component file, then by category:

- 🔴 **Blocker** — fails WCAG 2.1 AA (keyboard trap, missing alt, no label)
- 🟡 **Warning** — degrades experience for assistive technology users
- 🟢 **Enhancement** — WCAG AAA or UX improvement

For WCAG criteria mapping, see [WCAG-QUICK-REF.md](WCAG-QUICK-REF.md).

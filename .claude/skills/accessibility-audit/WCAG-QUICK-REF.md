# WCAG 2.1 Quick Reference (AA — minimum target)

## Perceivable

| Criterion | Requirement                                   | Vue implication                                   |
| --------- | --------------------------------------------- | ------------------------------------------------- |
| 1.1.1     | Non-text content has text alternative         | `alt` on `<img>`, `aria-label` on icon buttons    |
| 1.3.1     | Info and relationships conveyed via structure | Semantic HTML, not just visual styling            |
| 1.4.3     | Contrast ratio ≥ 4.5:1 for normal text        | Use CSS custom properties; avoid hardcoded colors |
| 1.4.11    | Non-text contrast ≥ 3:1 (UI components)       | Borders, icons, form field outlines               |

## Operable

| Criterion | Requirement                    | Vue implication                                      |
| --------- | ------------------------------ | ---------------------------------------------------- |
| 2.1.1     | All functionality via keyboard | No click-only handlers on non-interactive elements   |
| 2.1.2     | No keyboard trap               | Focus trap in modals must have an escape route       |
| 2.4.3     | Focus order is logical         | DOM order matches visual order; avoid `tabindex > 0` |
| 2.4.7     | Focus visible                  | Never `outline: none` without a custom focus style   |

## Understandable

| Criterion | Requirement                           | Vue implication                             |
| --------- | ------------------------------------- | ------------------------------------------- |
| 3.2.2     | No unexpected context change on input | Don't navigate on `@change` without warning |
| 3.3.1     | Error identification                  | Form errors must be text, not just color    |
| 3.3.2     | Labels or instructions                | Every input needs an accessible label       |

## Robust

| Criterion | Requirement                             | Vue implication                                |
| --------- | --------------------------------------- | ---------------------------------------------- |
| 4.1.2     | Name, role, value for all UI components | Custom components expose correct ARIA state    |
| 4.1.3     | Status messages (AA, 2.1)               | `aria-live` for toasts, alerts, async feedback |

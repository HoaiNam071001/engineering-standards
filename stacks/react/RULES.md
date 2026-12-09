# React hard rules

Digest of `stacks/react/`. Full: `{{STANDARDS_DIR}}/stacks/react/` (`components.md`, `async-data.md`, `forms.md`, `styling.md`).

## Components
- Function components + hooks only. One component per file, `PascalCase`, named export, ≤ 150 lines (max 250).
- Props typed explicitly; > ~7 props means split. Do not store state that can be derived from props/state.
- Stable `key` (id, not index, when the list changes).
- ≥ 3 related `useState`, or logic mixed with render → extract a `useXxx` hook.
- `.map` item body > ~10 lines → its own `XxxItem` component.
- Every screen handles loading, error and empty states.
- Shared components (`src/components/`) have no business logic, no API calls, never import from `features/`. Features never import each other.

## Data
- Server data via TanStack Query; never hand-rolled `useEffect` + `fetch`.
- Query keys include every parameter. Debounce search input, abort stale requests, disable submit while pending (no double submit, no race).
- `useEffect` is for syncing with external systems only (see react.dev "You Might Not Need an Effect").

## Forms
- React Hook Form + Zod schema shared with the API contract. Show errors next to the field; validate on blur/submit.

## Styling
- Colors, spacing, radius come from design tokens. No arbitrary Tailwind values (`w-[37px]`).
- Semantic HTML, labels on inputs, keyboard operable, visible focus.

## Rendering
- With SSR/SSG: no `Date.now()`, `Math.random()`, `window` during render.
- Routes from `ROUTES`, text from i18n, numbers from constants.

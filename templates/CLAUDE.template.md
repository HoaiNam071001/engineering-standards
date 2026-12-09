# CLAUDE.md

<!--
Per-project template: copy to the project root as CLAUDE.md (or AGENTS.md for other agents).
Deliberately NOT named CLAUDE.md here so Claude Code does not load it as real instructions in this repo.
Keep it SHORT (< 200 lines): it is loaded in every session, every line costs tokens.
Only write what the AI cannot infer quickly from the code. Give each rule a "why".
`scripts/setup-ai.sh --stack ...` appends the hard-rule digests (core + stacks) below the "Standards" marker.
Delete unused sections.
-->

## Project

<1–2 sentences: what the product does, for whom.>
Stack: <e.g. Next.js 15 App Router + TypeScript + TanStack Query + Prisma/PostgreSQL>

## Most important rule

<!-- 1–3 rules that break the design if violated. Include the sign that you are doing it wrong. -->
<Example: "A new report = a new folder in `src/modules/`. Nothing else changes.
If you must edit `App.tsx` or `registry/` just to show the report, stop: wrong approach.">

## Commands

```bash
pnpm dev                      # run locally (needs docker compose up -d)
pnpm vitest run <path>        # narrow test; prefer this
pnpm lint && pnpm typecheck   # before reporting done
pnpm db:migrate               # create a migration after schema changes
```

### Use this, not that

| ✅ Use | ❌ Not | Why |
|---|---|---|
| `pnpm test` | `npx vitest` | Script sets up the test DB and env |
| `pnpm lint` | `eslint src/` | Script has `--max-warnings 0` and lints config files |

### Traps

<!-- Misleading errors, extra installs, prerequisites. One line each: symptom → fix. -->
- <e.g. `pnpm typecheck` reports missing Prisma types → run `pnpm db:generate` first.>

### Done means

Not done until `pnpm lint`, `pnpm typecheck`, the relevant tests and `pnpm build` are green. If something cannot run (no Docker, missing secret), say which command was not run.

## Structure and main flow

```
src/app/          # routing, thin files
src/features/x/   # business logic by feature, import via index.ts
src/components/   # shared UI, no business logic
src/constants/    # app-wide constants
```

## Shared components: which one for what

| Component | Use when | Don't use when |
|---|---|---|
| `DataTable` | Sortable/paginated list | Static few rows → `Table` |

Check this table before writing markup. UI repeated a 2nd time → add the component and a row here.

## Non-goals

<!-- Things the project deliberately does NOT have, so AI does not add them. -->
<Example: "No database, no auth: static site, content lives in the repo.">

## Project-specific notes

<Easy-to-get-wrong facts: "money is integer VND", "display timezone Asia/Ho_Chi_Minh", "never edit src/generated/".>

<!-- STANDARDS-DIGEST-BEGIN -->
## Standards

Hard rules from engineering-standards (`{{STANDARDS_DIR}}`). Read the full file named in a section only when a rule is unclear.
<!-- STANDARDS-DIGEST-END -->

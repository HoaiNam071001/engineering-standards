---
name: engineering-standards
description: Apply the team's coding standards and architecture (React, Next.js, Node.js/NestJS, TypeScript, Go) when writing, reviewing, debugging, refactoring or scaffolding code, or when asked about conventions, project structure, API design or AI setup. Also for "chuẩn code", "review code", "tạo dự án mới".
---

# Engineering Standards

Standards root: `{{STANDARDS_DIR}}`
(If the line above still shows a placeholder, you are inside the standards repo itself: use the repo root.)

Paths below are relative to that root. Read only what the task needs; never load the whole repo.

## 1. Read the hard rules first (small)

The project's `AGENTS.md`/`CLAUDE.md` may already embed them; if so, skip this step.

- Always: `core/RULES.md`
- Then the digest of each stack in use: `stacks/<stack>/RULES.md`
  (detect from `package.json`, `go.mod`, `next.config.*`, `vite.config.*`, `nest-cli.json`).
  Go projects use `stacks/go/RULES.md` only (no JS/TS stacks).

If a rule is unclear or the task is large, open the full file named in the digest.

## 2. Read on demand

| Task | Read |
|---|---|
| Split / place / share code, constants | `core/code-organization.md` |
| Naming | `core/naming.md` |
| API calls, mutations, search (FE) | `stacks/react/async-data.md` |
| Forms | `stacks/react/forms.md`, `core/i18n.md` |
| UI, styling, shared components | `stacks/react/components.md`, `stacks/react/styling.md`, `core/accessibility.md` |
| Server Actions, cache, images (Next.js) | `stacks/nextjs/coding-style.md` |
| REST API design | `architecture/api-design.md` |
| DB schema, migrations, queries | `architecture/database.md` |
| Caching | `architecture/caching.md` |
| Dates, money | `core/datetime-money.md` |
| Tests | `core/testing.md` |
| Error handling, logging | `core/error-handling.md` |
| Security review | `core/security.md` |
| Adding a dependency | `core/dependencies.md` |
| Feature flags | `core/feature-flags.md` |
| Performance | `core/performance.md` |
| Lint config, ESLint errors | `stacks/<stack>/tooling.md` (fix the code per the rule's `message`; do not disable the rule) |
| Project structure of a stack | `stacks/<stack>/project-structure.md` |
| Graceful shutdown, health, runbook | `stacks/nodejs/coding-style.md`, `process/incidents.md` |
| CI/CD, release, hotfix | `process/ci-cd.md`, `process/release.md` |
| Before saying "done" | `process/definition-of-done.md` |
| Review a PR | `core/code-review.md` |
| Debug (incl. token-efficient debugging) | `core/debugging.md` |
| Monorepo FE + BE | `architecture/monorepo.md` |
| Set up / improve AI config (hooks, skills, MCP) | `ai/README.md` |

Unknown stack: apply `core/` + `architecture/`, check `references/external-repos.md`, and propose a new stack with the `learn-from-repo` skill and `scripts/new-stack.sh`.

## 3. Apply

- New code: place files per the stack's `project-structure.md`; search for an existing shared component/hook/util before writing one.
- New project: copy configs with `scripts/setup-ai.sh <project> --stack <list> --tooling`, then fill `AGENTS.md`.
- Review: for each issue give `file:line`, the broken rule, and a concrete fix. Severity: required / `nit:` / `suggestion:` / `question:`. Correctness, security and architecture first; leave what linters catch.
- Debug: reproduce → quote the exact error → narrow down → state a hypothesis BEFORE editing → fix the root cause → add a regression test. After 2 failed fixes, stop and gather more information.
- Refactor: keep behavior, have tests first, separate PR from feature changes.
- Commits: Conventional Commits.

## 4. Never

- `any`, `enum`, `var`, `console.log`, empty `catch {}`, secrets in code.
- Cross-feature imports (only through the public `index.ts`).
- New abstractions, layers or libraries without a real need (KISS, YAGNI); a second library for something the standard one already does.
- Hardcoded numbers, routes, endpoints, text or colors; floats for money.
- Silencing a lint/type error instead of fixing the code.
- Reporting "done" before `process/definition-of-done.md` is met. Re-check for `TODO`, placeholders and over-promising descriptions; state what is missing.
- Inventing business content or data; missing information → ask.

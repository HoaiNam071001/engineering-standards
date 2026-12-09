# Next.js (App Router) hard rules

Digest of `stacks/nextjs/`. Also follow `react/RULES.md`. Full: `{{STANDARDS_DIR}}/stacks/nextjs/`.

- Server Component by default. Add `'use client'` only for state, effects, event handlers or browser APIs, and put it on the lowest leaf component.
- Fetch data in Server Components. Do not call your own API over HTTP from the server.
- Server Action / Route Handler = public API: validate input with Zod AND check authentication + authorization + ownership every time.
- Server-only code imports `server-only`. Secrets never use the `NEXT_PUBLIC_` prefix.
- `app/` holds routing and page composition only; business logic lives in `features/`.
- `loading.tsx` / `error.tsx` where needed, `not-found.tsx` for 404.
- Use `next/image`, `next/font`, `next/link`; `metadata` / `generateMetadata` for SEO.
- State the cache strategy per page/data (static, ISR, dynamic). After a mutation call `revalidatePath` / `revalidateTag`. Per-user data is never shared-cached.
- Cache tags are declared once in `features/<x>/server/tags.ts` and imported by both readers and `revalidateTag`; no loose tag strings.
- `/health` must not be prerendered or cached.
- No `Date.now()`, `Math.random()`, `window` in render (hydration mismatch).

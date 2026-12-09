---
paths:
  - "src/modules/**/*.controller.ts"
  - "src/modules/**/dto/**/*.ts"
  - "src/app/api/**/route.ts"
  - "src/**/actions.ts"
---

# API rules (engineering-standards/architecture/api-design.md)

- Validate body/query/params with `.strict()` schemas; numeric query params use `z.coerce`.
- Check authentication + authorization + resource ownership before doing anything.
- Controllers / route handlers stay thin: call a service, no business logic, no direct DB access.
- Return response DTOs, never ORM entities; do not expose sensitive fields.
- Errors: throw `AppError` with a `code`; shape `{ error: { code, message, details, requestId } }`.
- Lists are always paginated (`pageSize` max 100).
- API contract change → update OpenAPI / `packages/contracts`; breaking change → new version.

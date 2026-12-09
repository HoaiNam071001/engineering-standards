# Node.js backend hard rules

Digest of `stacks/nodejs/`, `architecture/backend.md`, `architecture/api-design.md`. Full: `{{STANDARDS_DIR}}/stacks/nodejs/`.

- Organize by business module. Controller is thin (parse, call service, map response); logic in services; data access in repositories.
- Validate every input at the boundary (body, query, params, headers) with strict schemas. Return DTOs, never ORM entities.
- Central error handler; error shape `{ error: { code, message, details, requestId } }`. Throw `AppError` with a `code`.
- Config read and validated once at startup (Zod). No scattered `process.env`.
- Structured logging (pino) with `requestId`. No `console.log`. No secrets/PII in logs.
- Never block the event loop: CPU-heavy work goes to a worker thread or queue.
- Multi-table writes use a transaction. Lists are always paginated (max page size 100).
- Check authentication, authorization and resource ownership on every endpoint (IDOR).
- Graceful shutdown on SIGTERM (close HTTP server, DB, queues). `/health` and `/health/ready`.
- Integration tests run against a real DB (Testcontainers); mock only external HTTP/email.
- Schema changes: never edit a committed migration; use expand → migrate → contract.

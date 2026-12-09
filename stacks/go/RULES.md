# Go hard rules

Digest of `stacks/go/`. Go replaces the JS/TS stacks; core rules still apply. Full: `{{STANDARDS_DIR}}/stacks/go/`.

- Layout: `cmd/<app>/main.go` stays thin; code in `internal/`, organized by business module, dependencies point inward.
- Interfaces are declared on the consumer side; dependencies passed via constructors. No `init()`, no mutable globals.
- Handle each error once: return it with context (`fmt.Errorf("...: %w", err)`) OR log it, never both.
- No `panic` in production code; only `main` may exit.
- `context.Context` is the first parameter of every function that does I/O.
- Every goroutine can be stopped (context) and is awaited (`errgroup` / `WaitGroup`).
- HTTP clients and servers always set timeouts.
- Logging with `log/slog` (JSON to stdout); no secrets in logs.
- SQL via sqlc/pgx with parameters; migrations with goose or golang-migrate.
- Graceful shutdown on `SIGTERM`.
- Done = `gofumpt`, `golangci-lint`, `go test -race`, `govulncheck` all green.

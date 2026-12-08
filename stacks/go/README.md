# go

> Phạm vi: Backend service (REST/gRPC API), worker, CLI viết bằng **Go ≥ 1.24**. Kiến trúc theo [architecture/backend.md](../../architecture/backend.md): chia theo module nghiệp vụ, phụ thuộc một chiều vào trong.

**Dùng kèm**: [core/](../../core/) · [architecture/backend.md](../../architecture/backend.md) · [architecture/api-design.md](../../architecture/api-design.md) · [architecture/database.md](../../architecture/database.md)

| File | Nội dung |
|---|---|
| [coding-style.md](coding-style.md) | Đặt tên, lỗi, goroutine, context, interface, test |
| [project-structure.md](project-structure.md) | Bố cục `cmd/` + `internal/`, luật phụ thuộc, command/query |
| [tooling.md](tooling.md) | gofumpt, golangci-lint v2, govulncheck, Makefile, CI, Docker |

## Stack khuyến nghị

| Nhu cầu | Lựa chọn |
|---|---|
| HTTP router | Thư viện chuẩn `net/http` (Go 1.22+ có route theo method và tham số) · chi · echo |
| API contract | OpenAPI + **oapi-codegen**; gRPC: protobuf + **buf** |
| Database | PostgreSQL với **pgx**; truy vấn bằng **sqlc** (sinh code từ SQL) |
| Migration | goose hoặc golang-migrate |
| Config | Biến môi trường → struct (`caarlos0/env`), validate khi khởi động |
| Logging | `log/slog` (thư viện chuẩn), JSON ra stdout |
| Đồng thời | `golang.org/x/sync/errgroup` |
| Test | `testing` + `go-cmp` (hoặc testify, chọn một), Testcontainers |
| Observability | OpenTelemetry |

## Checklist nhanh

- [ ] `cmd/<app>/main.go` mỏng; code nằm trong `internal/`
- [ ] Interface khai báo ở **phía dùng**; phụ thuộc truyền qua constructor, không `init()`, không global có thể thay đổi
- [ ] Mỗi lỗi được **xử lý một lần**: hoặc trả về (kèm ngữ cảnh), hoặc log, không cả hai
- [ ] Không `panic` trong code production; chỉ `main` được thoát
- [ ] Mọi goroutine dừng được (context) và được chờ (`errgroup`/`WaitGroup`)
- [ ] `context.Context` là tham số đầu tiên của hàm có I/O
- [ ] HTTP client và server luôn có timeout
- [ ] `make lint test` xanh: gofumpt, golangci-lint, `go test -race`
- [ ] `govulncheck` trong CI
- [ ] Graceful shutdown khi nhận `SIGTERM`

## Nguồn tham khảo

- [Effective Go](https://go.dev/doc/effective_go) · [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments)
- [Google Go Style Guide](https://google.github.io/styleguide/go/)
- [uber-go/guide](https://github.com/uber-go/guide)
- [ThreeDotsLabs/wild-workouts-go-ddd-example](https://github.com/ThreeDotsLabs/wild-workouts-go-ddd-example)
- [evrone/go-clean-template](https://github.com/evrone/go-clean-template)
- [Organizing a Go module](https://go.dev/doc/modules/layout) (tài liệu chính thức về bố cục)

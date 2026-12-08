# go: Tooling

| Mục đích | Công cụ |
|---|---|
| Phiên bản Go | Dòng `go` và `toolchain` trong `go.mod`; dùng bản Go đang được hỗ trợ (2 bản mới nhất) |
| Format | **gofumpt** (chặt hơn gofmt) + **goimports** (sắp xếp import, nhóm import nội bộ riêng) |
| Lint | **golangci-lint v2** |
| Lỗ hổng | **govulncheck** (chỉ báo lỗ hổng mà code **thật sự gọi tới**) |
| Sinh code | oapi-codegen (OpenAPI), sqlc (SQL), buf (protobuf), mockgen hoặc viết fake tay |
| Lối vào lệnh | **Makefile** (hoặc Taskfile) |
| Công cụ dev | Khai báo bằng `tool` trong `go.mod` (Go 1.24+), chạy bằng `go tool <tên>` |

## 1. Makefile: lối vào duy nhất

Mọi lệnh (người, CI, AI agent) chạy qua `make`. Lệnh trong Makefile có sẵn cờ đúng (`-race`, tag build), nên **không gọi `go test` trực tiếp**:

```makefile
.PHONY: fmt lint test test-integration generate vuln build pre-commit

fmt:
	go tool gofumpt -w .
	go tool goimports -w -local github.com/myorg/orders-service .

lint:
	golangci-lint run ./...

test:
	go test -race -count=1 -shuffle=on ./...

test-integration:                     # cần Docker (Testcontainers)
	go test -race -count=1 -tags=integration ./...

generate:
	go generate ./...

vuln:
	go tool govulncheck ./...

build:
	CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o bin/api ./cmd/api

pre-commit: fmt lint test             # chạy trước khi báo "xong"
```

```bash
# Khai báo công cụ trong go.mod (phiên bản được khoá cùng module)
go get -tool mvdan.cc/gofumpt@latest
go get -tool golang.org/x/tools/cmd/goimports@latest
go get -tool golang.org/x/vuln/cmd/govulncheck@latest
go get -tool github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@latest
```

golangci-lint **không** cài bằng `go tool` (nhà phát triển khuyến nghị dùng binary chính thức); ghim phiên bản trong CI và README.

Thêm vào [CLAUDE.md / AGENTS.md](../../templates/CLAUDE.template.md) của dự án:

| ✅ Dùng | ❌ Không dùng | Vì sao |
|---|---|---|
| `make test` | `go test ./...` | Thiếu `-race`, có thể dùng cache cũ |
| `make lint` | `go vet ./...` | Chỉ là một phần nhỏ của bộ lint |
| `make generate` | Sửa tay file `*.gen.go` | File sinh tự động sẽ bị ghi đè |

## 2. `.golangci.yml` (v2)

Bắt đầu từ bộ nền dưới đây. Bộ linter quá lớn (wsl, nlreturn, godot, mnd, varnamelen...) tạo rất nhiều cảnh báo về khoảng trắng và kiểu viết, làm người và AI bỏ qua cảnh báo thật; chỉ thêm khi cả team đồng ý.

```yaml
version: "2"

run:
  timeout: 5m

linters:
  default: standard            # errcheck, govet, ineffassign, staticcheck, unused
  enable:
    - revive                   # quy ước đặt tên, comment export
    - gosec                    # lỗi bảo mật phổ biến
    - errorlint                # dùng errors.Is/As, %w đúng cách
    - errname                  # ErrXxx / XxxError
    - bodyclose                # quên đóng resp.Body
    - sqlclosecheck            # quên rows.Close()
    - rowserrcheck             # quên rows.Err()
    - noctx                    # HTTP request không có context
    - contextcheck             # không truyền tiếp context
    - gochecknoinits           # cấm init()
    - exhaustive               # switch trên enum phải đủ case
    - nilerr                   # trả nil khi err != nil
    - misspell
    - unconvert
    - depguard                 # ép luật phụ thuộc giữa các tầng
  settings:
    depguard:
      rules:
        domain:
          files: ["**/internal/*/domain/**"]
          deny:
            - pkg: "github.com/myorg/orders-service/internal/*/adapters"
              desc: "domain không được phụ thuộc adapters. Xem stacks/go/project-structure.md#2-luật-phụ-thuộc"
            - pkg: "net/http"
              desc: "domain không biết HTTP"
  exclusions:
    presets: [comments, std-error-handling]   # bỏ yêu cầu comment cho mọi tên export trong code service (thư viện public thì bỏ "comments")
    rules:
      - path: _test\.go
        linters: [gosec, noctx]

formatters:
  enable:
    - gofumpt
    - goimports
  settings:
    goimports:
      local-prefixes: [github.com/myorg/orders-service]
```

> Tên linter và cú pháp cấu hình đổi theo phiên bản golangci-lint; chạy `golangci-lint config verify` sau khi sửa và kiểm tra tài liệu khi nâng cấp.

Quy tắc giống bên JS: sửa code thay vì tắt rule; `//nolint:<tên-linter> // lý do` chỉ khi thật cần, luôn ghi tên linter cụ thể và lý do (bật `nolintlint` để ép).

## 3. API-first: sinh code từ hợp đồng

Hợp đồng API (`api/openapi.yaml` hoặc `api/proto/`) là **nguồn gốc**; code server/client được sinh ra, không viết tay struct request/response:

```go
// internal/order/ports/http.go
//go:generate go tool oapi-codegen -config ../../../api/oapi-codegen.yaml ../../../api/openapi.yaml
```

- File sinh ra có tên `*.gen.go`, được commit, **không sửa tay**; CI chạy `make generate` rồi `git diff --exit-code` để bắt trường hợp quên sinh lại.
- gRPC: `buf lint` và `buf breaking` trong CI để chặn thay đổi phá vỡ client.
- Truy vấn DB: viết SQL trong `queries/*.sql`, sinh code Go type-safe bằng **sqlc**.

## 4. Config

```go
type Config struct {
    HTTPAddr        string        `env:"HTTP_ADDR" envDefault:":8080"`
    DatabaseURL     string        `env:"DATABASE_URL,required"`
    ShutdownTimeout time.Duration `env:"SHUTDOWN_TIMEOUT" envDefault:"25s"`
}

func Load() (Config, error) {
    cfg, err := env.ParseAs[Config]()   // github.com/caarlos0/env
    if err != nil {
        return Config{}, fmt.Errorf("parse config: %w", err)
    }
    return cfg, cfg.validate()          // kiểm tra thêm ràng buộc (URL hợp lệ, giá trị dương)
}
```

Đọc **một lần** khi khởi động, thiếu thì dừng ngay; truyền `Config` (hoặc phần cần) qua constructor. Không gọi `os.Getenv` rải rác.

## 5. Test tích hợp

- Testcontainers for Go (`github.com/testcontainers/testcontainers-go/modules/postgres`), dùng đúng phiên bản PostgreSQL như production, cấu hình nhanh như ở [nodejs/tooling.md](../nodejs/tooling.md#test) (`fsync=off`, tmpfs).
- Tách bằng build tag `//go:build integration` để `make test` chạy nhanh không cần Docker.
- Khởi động container **một lần** cho cả package trong `TestMain`, mỗi test tự tạo dữ liệu với giá trị unique.

## 6. Profiling

```go
import _ "net/http/pprof"   // chỉ mở trên cổng nội bộ, không public
```

```bash
go tool pprof http://localhost:6060/debug/pprof/profile?seconds=30   # CPU
go tool pprof http://localhost:6060/debug/pprof/heap                  # bộ nhớ
go test -bench . -benchmem -cpuprofile cpu.out ./internal/order/...
```

## 7. CI

```yaml
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-go@v5
        with: { go-version-file: go.mod }
      - run: make generate && git diff --exit-code     # code sinh ra đã được cập nhật
      - run: test -z "$(go tool gofumpt -l .)"         # đã format
      - uses: golangci/golangci-lint-action@v8
        with: { version: v2.6 }                          # ghim phiên bản
      - run: make test
      - run: make test-integration
      - run: make vuln
      - run: make build
```

> Kiểm tra phiên bản mới nhất của các action và golangci-lint khi áp dụng.

## 8. Dockerfile

```dockerfile
FROM golang:1.25-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/api ./cmd/api

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/api /api
USER nonroot:nonroot
ENTRYPOINT ["/api"]
```

Image distroless không có shell: nhỏ, ít lỗ hổng. Health check do nền tảng (Kubernetes probe) gọi `/health`, không cần `curl` trong image.

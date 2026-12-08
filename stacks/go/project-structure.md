# go: Cấu trúc dự án

## 1. Bố cục tối giản

Bắt đầu nhỏ, chỉ thêm thư mục khi có nhu cầu thật. Bố cục đầy đủ kiểu `golang-standards/project-layout` (`/build`, `/deployments`, `/web`...) **không phải chuẩn chính thức** và thừa với đa số service.

```
orders-service/
├── cmd/
│   └── api/
│       └── main.go            # mỏng: gọi app.Run(), xử lý exit code
├── internal/                  # code của service; package ngoài module không import được
│   ├── app/                   # lắp ráp: đọc config, tạo dependency, khởi động server, shutdown
│   ├── config/                # struct config + validate
│   ├── order/                 # MỘT module nghiệp vụ (xem mục 2)
│   │   ├── domain/            # entity, value object, lỗi nghiệp vụ; không import gì của tầng khác
│   │   ├── app/               # use case: command/, query/, contracts.go (interface cần dùng)
│   │   ├── adapters/          # repository (Postgres), client gọi service khác
│   │   └── ports/             # HTTP/gRPC handler, consumer message
│   └── platform/              # hạ tầng dùng chung: db, httpserver, logger, otel
├── api/
│   └── openapi.yaml           # hợp đồng API, nguồn sinh code (xem tooling.md)
├── migrations/                # file SQL migration
├── Makefile                   # lối vào duy nhất cho mọi lệnh
├── .golangci.yml
├── Dockerfile
├── go.mod
└── AGENTS.md / CLAUDE.md
```

- **`pkg/`**: chỉ tạo khi thật sự có code cho **module khác** import (thư viện dùng chung giữa nhiều repo). Không chắc → để trong `internal/`.
- Service nhỏ (vài endpoint): có thể bỏ tầng `domain/app/adapters/ports`, để phẳng `internal/order/{handler.go, service.go, repository.go}`. Tách tầng khi nghiệp vụ phức tạp lên.
- CLI hoặc nhiều binary: mỗi binary một thư mục trong `cmd/`.

## 2. Luật phụ thuộc

Phụ thuộc chỉ đi **vào trong**, giống [architecture/backend.md](../../architecture/backend.md):

```
ports (HTTP, gRPC, consumer) ──► app (use case) ──► domain
adapters (Postgres, HTTP client) ──implements──► interface trong app/contracts.go
```

- `domain` không import `app`, `adapters`, `ports`, không import thư viện DB hay HTTP.
- `app` định nghĩa **interface nó cần** trong `contracts.go`; `adapters` cài đặt interface đó. Interface khai báo ở phía **dùng**, không ở phía cài đặt:

```go
// internal/order/app/contracts.go
type OrderRepository interface {
    Get(ctx context.Context, id domain.OrderID) (*domain.Order, error)
    Update(ctx context.Context, id domain.OrderID, fn func(*domain.Order) error) error
}

type PaymentClient interface {
    Refund(ctx context.Context, orderID domain.OrderID, amount domain.Money) error
}
```

- Module nghiệp vụ không import package nội bộ của module khác; giao tiếp qua interface hoặc event.
- Ép bằng lint `depguard` (xem [tooling.md](tooling.md)) hoặc `go-arch-lint`.

## 3. Use case: mỗi command / query một file

Mỗi thao tác là một file trong `app/command/` hoặc `app/query/`, có struct input riêng và một handler. Dễ tìm, dễ test, không có "service" 1.000 dòng.

```
internal/order/app/
├── contracts.go
├── command/
│   ├── cancel_order.go
│   └── place_order.go
└── query/
    ├── get_order.go
    └── list_orders.go
```

```go
// internal/order/app/command/cancel_order.go
type CancelOrder struct {
    OrderID domain.OrderID
    UserID  domain.UserID
}

type CancelOrderHandler struct {
    repo     OrderRepository
    payments PaymentClient
}

func NewCancelOrderHandler(repo OrderRepository, payments PaymentClient) CancelOrderHandler {
    return CancelOrderHandler{repo: repo, payments: payments}
}

func (h CancelOrderHandler) Handle(ctx context.Context, cmd CancelOrder) error {
    return h.repo.Update(ctx, cmd.OrderID, func(o *domain.Order) error {
        return o.Cancel(cmd.UserID)   // quy tắc nghiệp vụ nằm trong domain
    })
}
```

**Log, metric, tracing gắn bằng decorator**, không viết lặp lại trong từng handler:

```go
// internal/platform/decorator/logging.go
type CommandHandler[C any] interface {
    Handle(ctx context.Context, cmd C) error
}

type commandLogging[C any] struct {
    base   CommandHandler[C]
    logger *slog.Logger
}

func (d commandLogging[C]) Handle(ctx context.Context, cmd C) (err error) {
    start := time.Now()
    defer func() {
        d.logger.InfoContext(ctx, "command handled",
            "command", fmt.Sprintf("%T", cmd), "duration", time.Since(start), "error", err)
    }()
    return d.base.Handle(ctx, cmd)
}
```

Không log nguyên struct command nếu nó chứa dữ liệu nhạy cảm.

## 4. Lắp ráp (wiring)

Mọi dependency được tạo **một lần** trong `internal/app` và truyền qua constructor. Không dùng `init()`, không biến global giữ DB/logger:

```go
// cmd/api/main.go
func main() {
    if err := app.Run(context.Background()); err != nil {
        slog.Error("app stopped", "error", err)
        os.Exit(1)
    }
}
```

Dự án lớn có thể dùng `google/wire` để sinh code wiring; dự án vừa và nhỏ viết tay là đủ và dễ đọc hơn.

## 5. Tên package

- Chữ thường, ngắn, không gạch dưới, không viết hoa: `order`, `payment`, `httpserver`.
- Đặt theo **cái nó cung cấp**, không đặt `util`, `helper`, `common`, `base`, `misc`: những package này lớn dần thành nơi chứa mọi thứ. Hàm format tiền → `money`; hàm retry → `retry`.
- Tên package là một phần của tên khi gọi: `order.New()` thay vì `order.NewOrder()`; `httpserver.Server` thay vì `httpserver.HTTPServer`.
- Tên file: `snake_case.go`; test: `<file>_test.go`.

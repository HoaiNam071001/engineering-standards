# go: Coding Style

Nền tảng: `gofumpt` định dạng, golangci-lint kiểm tra ([tooling.md](tooling.md)). Phần dưới là những quy tắc tool không tự bắt được hết. Khi bộ chuẩn này không nói tới, theo [Google Go Style Guide](https://google.github.io/styleguide/go/) và [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments).

## 1. Lỗi

### 1.1. Bọc lỗi kèm ngữ cảnh

```go
// ❌ mất ngữ cảnh; "failed to" lặp lại ở mọi tầng thành "failed to x: failed to y: failed to z"
return err
return fmt.Errorf("failed to get order: %v", err)

// ✅ ngữ cảnh ngắn, %w ở cuối
return fmt.Errorf("get order %s: %w", id, err)
```

- `%w` khi caller **cần** kiểm tra lỗi gốc bằng `errors.Is/As` (đa số trường hợp bên trong service).
- `%v` ở **ranh giới** khi không muốn lộ lỗi của thư viện bên dưới thành một phần API của package (caller không được phụ thuộc vào việc bạn dùng pgx hay database/sql).
- Đặt `%w` ở **cuối** chuỗi để đọc lỗi theo thứ tự từ ngoài vào trong.
- Không viết hoa chữ đầu, không dấu chấm cuối (lỗi thường bị nối vào chuỗi khác).

### 1.2. Xử lý lỗi một lần

Mỗi lỗi: **hoặc trả về, hoặc log**, không cả hai. Log rồi trả về làm cùng một lỗi xuất hiện nhiều lần trong log.

```go
// ❌
if err != nil {
    log.Printf("could not get user: %v", err)
    return err
}

// ✅ trả về; tầng ngoài cùng (handler HTTP, consumer) log một lần
if err != nil {
    return fmt.Errorf("get user %s: %w", id, err)
}

// ✅ hoặc xử lý hẳn (fallback) và không trả về
if err := cache.Set(ctx, key, v); err != nil {
    logger.WarnContext(ctx, "cache set failed, continuing", "key", key, "error", err)
}
```

### 1.3. Lỗi caller cần phân biệt

```go
// Sentinel error: lỗi cố định, không mang dữ liệu
var ErrOrderNotFound = errors.New("order not found")

// Kiểu lỗi riêng: lỗi mang dữ liệu
type ValidationError struct {
    Field string
    Reason string
}

func (e *ValidationError) Error() string { return e.Field + ": " + e.Reason }

// Caller
if errors.Is(err, order.ErrOrderNotFound) { ... }
var vErr *order.ValidationError
if errors.As(err, &vErr) { ... }
```

- Đặt tên: sentinel `ErrXxx` (export) / `errXxx` (nội bộ); kiểu lỗi `XxxError`.
- So sánh bằng `errors.Is/As`, **không** so `err == ErrX` hay so chuỗi `err.Error()`.
- Tầng HTTP map lỗi nghiệp vụ sang mã HTTP và [định dạng lỗi chuẩn](../../architecture/api-design.md#định-dạng-lỗi) **ở một chỗ**.

### 1.4. Không panic

- Code production **không `panic`** cho lỗi có thể xảy ra (input sai, mất kết nối); trả `error`.
- Chấp nhận `panic` cho lỗi lập trình không thể phục hồi lúc khởi động (ví dụ `regexp.MustCompile` với chuỗi hằng).
- Chỉ `main()` được gọi `os.Exit` / `log.Fatal`, và chỉ **một lần**: dồn logic vào `run() error` để `defer` còn chạy được.

```go
func main() {
    if err := run(); err != nil {
        fmt.Fprintln(os.Stderr, err)
        os.Exit(1)
    }
}
```

## 2. Context

- `ctx context.Context` là **tham số đầu tiên** của mọi hàm có I/O hoặc có thể chạy lâu.
- **Không lưu context trong struct**; truyền theo từng lời gọi.
- Không truyền `nil` context; chưa có thì `context.TODO()`.
- `context.WithValue` chỉ cho dữ liệu theo request đi xuyên tầng (request ID, trace, user đã xác thực), **không** để truyền tham số tuỳ chọn. Key là kiểu riêng không export.
- Tôn trọng huỷ: vòng lặp dài kiểm tra `ctx.Err()`; gọi DB/HTTP luôn truyền `ctx`.

## 3. Goroutine & đồng thời

### 3.1. Không "bắn rồi quên"

Mọi goroutine phải **dừng được** (qua context hoặc đóng channel) và **được chờ** trước khi hàm/chương trình kết thúc.

```go
// ❌ không ai chờ, không ai dừng, lỗi bị nuốt
go sendEmail(order)

// ✅ errgroup: chạy song song, lỗi đầu tiên huỷ phần còn lại, chờ tất cả
g, ctx := errgroup.WithContext(ctx)
g.Go(func() error { return loadUser(ctx, userID) })
g.Go(func() error { return loadOrders(ctx, userID) })
if err := g.Wait(); err != nil {
    return fmt.Errorf("load dashboard: %w", err)
}
```

- Việc nền thật sự (gửi email sau khi đặt hàng) → đưa vào **queue**, không bật goroutine trong handler HTTP.
- Giới hạn số goroutine đồng thời khi lặp qua danh sách lớn: `g.SetLimit(n)`.
- Không khởi động goroutine trong `init()`.

### 3.2. Channel, mutex, atomic

- Channel có kích thước **0 hoặc 1**. Lớn hơn phải ghi lý do (kích thước đó được chọn thế nào, đầy thì sao).
- Mutex là field không export, đặt ngay trên các field nó bảo vệ; không nhúng (`embed`) `sync.Mutex` vào struct export.
- Dùng kiểu atomic của thư viện chuẩn (`atomic.Int64`, `atomic.Bool`, Go 1.19+), không cần thư viện ngoài.
- Từ Go 1.22, biến vòng lặp là biến mới mỗi vòng: **không cần** viết `v := v` trước khi dùng trong goroutine.

## 4. Interface & dependency

- **Interface khai báo ở phía dùng**, nhỏ (1–3 method), chỉ chứa method phía dùng cần. Hàm nhận interface, trả struct cụ thể.
- Không tạo interface "phòng khi sau này cần" cho thứ chỉ có một cài đặt và không cần mock.
- Kiểm tra lúc compile rằng type cài đặt đủ interface:
  ```go
  var _ app.OrderRepository = (*PostgresOrderRepository)(nil)
  ```
- Dependency truyền qua **constructor**. Tránh `init()` và **biến global có thể thay đổi** (logger, DB, config global): chúng làm test phải chạy tuần tự và ẩn phụ thuộc.
- Constructor nhiều tham số tuỳ chọn → **option struct** hoặc **functional options**:
  ```go
  func NewClient(baseURL string, opts ...Option) *Client
  client := payment.NewClient(url, payment.WithTimeout(5*time.Second), payment.WithRetry(3))
  ```

## 5. Kiểu dữ liệu & giá trị

- **Thời gian**: `time.Time` cho thời điểm, `time.Duration` cho khoảng thời gian; không dùng `int` kèm comment "đơn vị giây". Config đọc duration dạng `"5s"`. Xem thêm [core/datetime-money.md](../../core/datetime-money.md).
- **Tiền**: số nguyên đơn vị nhỏ nhất (`int64`) hoặc thư viện decimal; không `float64`.
- **Enum** bắt đầu từ `iota + 1`, để giá trị zero nghĩa là "chưa đặt":
  ```go
  type OrderStatus int

  const (
      OrderStatusPending OrderStatus = iota + 1
      OrderStatusPaid
      OrderStatusCancelled
  )
  ```
  Bật lint `exhaustive` để `switch` trên enum phải xử lý đủ mọi giá trị.
- **Copy slice/map ở ranh giới**: nhận vào rồi lưu, hoặc trả ra field nội bộ, thì copy (`slices.Clone`, `maps.Clone`), nếu không bên ngoài sửa được trạng thái bên trong.
- Khởi tạo struct **ghi rõ tên field** (`Order{ID: id, Status: s}`); bỏ qua field có giá trị zero.
- Tham số boolean "trần" khó đọc ở chỗ gọi → dùng kiểu riêng, hoặc ghi chú tên:
  ```go
  printInfo("foo", true /* isLocal */, true /* done */)
  ```
- Receiver: con trỏ khi method sửa struct hoặc struct lớn; nhất quán trong một type (không trộn).

## 6. Đặt tên

- `MixedCaps`, không gạch dưới. Từ viết tắt giữ nguyên hoa/thường: `userID`, `HTTPServer`, `parseURL`.
- Tên ngắn cho phạm vi ngắn (`i`, `r`, `ctx`), tên mô tả cho phạm vi rộng.
- Getter không có `Get`: `o.Status()` thay vì `o.GetStatus()`.
- Không lặp tên package: `order.Service` thay vì `order.OrderService`.

## 7. HTTP & I/O

- **Luôn có timeout.** `http.DefaultClient` và `http.ListenAndServe` **không có** timeout:
  ```go
  client := &http.Client{Timeout: 10 * time.Second}

  srv := &http.Server{
      Addr:              ":8080",
      Handler:           router,
      ReadHeaderTimeout: 5 * time.Second,
      ReadTimeout:       15 * time.Second,
      WriteTimeout:      15 * time.Second,
      IdleTimeout:       60 * time.Second,
  }
  ```
- Tạo request bằng `http.NewRequestWithContext`. Luôn `defer resp.Body.Close()` (lint `bodyclose`).
- `database/sql`: `defer rows.Close()` và kiểm tra `rows.Err()` sau vòng lặp (lint `sqlclosecheck`, `rowserrcheck`).
- Validate input ở handler (struct sinh từ OpenAPI + validate), rồi mới gọi use case.

## 8. Graceful shutdown

Cùng 4 bước như [nodejs/coding-style.md](../nodejs/coding-style.md#10-graceful-shutdown): báo không sẵn sàng → ngừng nhận → chờ request đang chạy (có timeout) → đóng tài nguyên.

```go
func Run(ctx context.Context) error {
    ctx, stop := signal.NotifyContext(ctx, os.Interrupt, syscall.SIGTERM)
    defer stop()

    // ... tạo db, srv
    g, gctx := errgroup.WithContext(ctx)
    g.Go(func() error {
        if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
            return err
        }
        return nil
    })
    g.Go(func() error {
        <-gctx.Done()
        ready.Store(false)                       // /health/ready trả 503
        time.Sleep(readinessDrain)               // chờ load balancer ngừng gửi request
        shutdownCtx, cancel := context.WithTimeout(context.Background(), shutdownTimeout)
        defer cancel()
        return srv.Shutdown(shutdownCtx)        // ngừng nhận + chờ request đang chạy
    })
    err := g.Wait()
    db.Close()
    return err
}
```

## 9. Logging

- `log/slog` với handler JSON ra **stdout**; logger truyền qua constructor, không dùng logger global trong code nghiệp vụ.
- Dùng biến thể có context (`InfoContext`) để gắn request ID / trace ID.
- Quy tắc nội dung log: [core/error-handling.md](../../core/error-handling.md#logging).

## 10. Test

- **Table-driven** với tên trường rõ và `t.Run` cho từng case:
  ```go
  func TestCalculateDiscount(t *testing.T) {
      t.Parallel()
      tests := []struct {
          name  string
          total int64
          want  int64
      }{
          {name: "when total exceeds 1,000,000, returns 10% off", total: 2_000_000, want: 200_000},
          {name: "when total is below threshold, returns zero", total: 500_000, want: 0},
      }
      for _, tt := range tests {
          t.Run(tt.name, func(t *testing.T) {
              t.Parallel()
              got := CalculateDiscount(tt.total)
              if got != tt.want {
                  t.Errorf("CalculateDiscount(%d) = %d, want %d", tt.total, got, tt.want)
              }
          })
      }
  }
  ```
- `t.Error` để báo lỗi và **chạy tiếp** (thấy hết các sai khác); `t.Fatal` khi bước sau không thể chạy (setup lỗi, kết quả `nil`).
- **Không gọi `t.Fatal`/`t.FailNow` từ goroutine khác** goroutine của test; gửi lỗi về qua channel hoặc dùng `t.Error`.
- Helper gọi `t.Helper()`; dọn dẹp bằng `t.Cleanup`. Context cho test: `t.Context()` (Go 1.24+).
- So sánh struct bằng `go-cmp` (`cmp.Diff(want, got)`), thông báo dạng `(-want +got)`. Nhóm chọn testify thì dùng thống nhất cả repo, không trộn hai kiểu.
- Chạy với `-race` (đã có trong `make test`). `t.Parallel()` cho test độc lập; không dùng cùng `t.Setenv`.
- Ưu tiên **test black-box**: package `order_test` test qua API export, giống cách code khác dùng package. Test white-box (cùng package) chỉ cho logic nội bộ khó với tới.
- Code có goroutine và thời gian: cân nhắc `testing/synctest` (Go 1.25+) thay vì `time.Sleep` trong test.

### Contract test cho repository

Cùng **một bộ test** chạy với mọi cài đặt của một interface (Postgres thật và bản in-memory dùng cho unit test). Bảo đảm bản in-memory hành xử giống bản thật, nên unit test dùng nó mới đáng tin:

```go
// internal/order/adapters/repository_contract_test.go
func TestOrderRepositories(t *testing.T) {
    t.Parallel()
    repos := map[string]app.OrderRepository{
        "postgres": newPostgresRepo(t),   // Testcontainers
        "memory":   adapters.NewMemoryOrderRepository(),
    }
    for name, repo := range repos {
        t.Run(name, func(t *testing.T) {
            t.Parallel()
            testGetReturnsNotFound(t, repo)
            testUpdateIsAtomic(t, repo)
        })
    }
}

func testGetReturnsNotFound(t *testing.T, repo app.OrderRepository) {
    t.Helper()
    _, err := repo.Get(t.Context(), domain.OrderID(uuid.NewString()))
    if !errors.Is(err, domain.ErrOrderNotFound) {
        t.Errorf("Get(unknown) error = %v, want ErrOrderNotFound", err)
    }
}
```

Nguyên tắc chung về dữ liệu test, các đầu ra cần kiểm tra: [core/testing.md](../../core/testing.md).

## 11. Hiệu năng (chỉ ở đoạn code nóng)

Chỉ áp dụng khi đã đo được đoạn code đó nằm trên đường nóng ([core/performance.md](../../core/performance.md)); còn lại ưu tiên dễ đọc:

- Chuyển số ↔ chuỗi bằng `strconv` thay vì `fmt.Sprint`.
- Cấp trước capacity khi biết kích thước: `make([]T, 0, n)`, `make(map[K]V, n)`.
- Không chuyển `string` ↔ `[]byte` lặp lại trong vòng lặp.
- Đo bằng benchmark (`go test -bench . -benchmem`) và `pprof` trước và sau khi sửa.

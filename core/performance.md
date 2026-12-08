# Hiệu năng & Performance budget

Nguyên tắc: **đo trước, tối ưu sau**, và đặt ngân sách (budget) để hiệu năng không xuống dần theo thời gian.

## 1. Ngân sách hiệu năng

### Frontend (đo trên thiết bị di động tầm trung, mạng 4G)

| Chỉ số | Ngưỡng tốt | Ghi chú |
|---|---|---|
| **LCP** (Largest Contentful Paint) | ≤ 2.5s | Core Web Vitals |
| **INP** (Interaction to Next Paint) | ≤ 200ms | Core Web Vitals |
| **CLS** (Cumulative Layout Shift) | ≤ 0.1 | Core Web Vitals |
| Lighthouse Performance | ≥ 90 | Trang public / landing |
| JS tải ban đầu (gzip) | ≤ 200 KB | Mỗi route |
| Ảnh hero | ≤ 200 KB, WebP/AVIF | |

### Backend

| Chỉ số | Ngưỡng |
|---|---|
| API đọc p95 | ≤ 300ms |
| API ghi p95 | ≤ 500ms |
| Error rate | < 0.1% |
| Query DB đơn lẻ | ≤ 100ms (chậm hơn → log cảnh báo "slow query") |

Ngưỡng có thể điều chỉnh theo dự án, nhưng **phải có con số** và ghi trong README của dự án.

## 2. Đo ở đâu

| Việc | Công cụ |
|---|---|
| Kiểm tra trong CI | Lighthouse CI (`@lhci/cli`), `size-limit` cho bundle |
| Đo người dùng thật (RUM) | `web-vitals` gửi về analytics, Vercel Speed Insights, Sentry Performance |
| Phân tích bundle | `vite-bundle-visualizer`, `@next/bundle-analyzer` |
| React render | React DevTools Profiler |
| Backend | Metrics p50/p95/p99 theo endpoint, tracing (OpenTelemetry), `EXPLAIN ANALYZE` |
| Load test | k6 hoặc Artillery trước sự kiện lớn |

Ví dụ `size-limit` trong CI:
```json
{ "size-limit": [{ "path": "dist/assets/index-*.js", "limit": "200 KB" }] }
```

## 3. Frontend: checklist

- [ ] Code-splitting theo route; thư viện nặng (editor, chart, map) lazy load
- [ ] Tách **metadata nhẹ** (nạp ngay, dùng cho danh sách/menu) khỏi **nội dung nặng** (lazy, chỉ tải khi mở). Ví dụ `meta.ts` và `index.tsx` trong [auto-discovery](../architecture/frontend.md#auto-discovery-thêm-module--thêm-folder)
- [ ] Trang tĩnh (trang chủ, landing) có thể **prerender (SSG)** lúc build, deploy lên static host, không cần server
- [ ] Ảnh đúng kích thước, `width`/`height` cố định (chống CLS), lazy load ảnh dưới màn hình đầu
- [ ] Font: `font-display: swap`, preload font chính, tự host (`next/font`)
- [ ] Không import cả thư viện khi chỉ dùng 1 hàm (`lodash` → `lodash-es` hoặc hàm riêng)
- [ ] Danh sách dài → virtualization
- [ ] Không có waterfall request ([stacks/react/async-data.md](../stacks/react/async-data.md#6-các-lỗi-hay-gặp-khác))
- [ ] Debounce input tìm kiếm; throttle scroll/resize
- [ ] Không re-render thừa (đo bằng Profiler trước khi thêm memo)

## 4. Backend: checklist

- [ ] Phân trang mọi danh sách, giới hạn `pageSize`
- [ ] Index cho query hay chạy ([architecture/database.md](../architecture/database.md#5-index)); không N+1
- [ ] Việc chậm → queue ([architecture/backend.md](../architecture/backend.md#việc-nền-background-jobs))
- [ ] Gọi service ngoài có timeout; song song hoá request độc lập
- [ ] Nén response (gzip/brotli), chỉ trả field cần
- [ ] Cache có chủ đích ([architecture/caching.md](../architecture/caching.md))
- [ ] Connection pool DB cấu hình đúng với số instance

## 5. Quy tắc

- PR làm **vượt ngân sách** → phải tối ưu hoặc giải thích + được approve riêng.
- Tối ưu phải đi kèm **số đo trước/sau** trong mô tả PR.
- Không tối ưu sớm những đoạn không nằm trên đường nóng (hot path); ưu tiên code dễ đọc.
- **Profile trước khi tối ưu**: tìm đúng chỗ chậm bằng số liệu, không đoán.
  - Node.js: `node --cpu-prof` (mở file `.cpuprofile` bằng Chrome DevTools), `--heap-prof` cho bộ nhớ, hoặc `clinic doctor/flame`.
  - Trình duyệt: tab Performance của DevTools, React Profiler.
  - Go: `pprof` (xem [stacks/go/tooling.md](../stacks/go/tooling.md)).
- **Benchmark có số liệu**: hàm nóng có benchmark (`vitest bench`, `go test -bench`); so sánh trước/sau trên cùng máy, chạy nhiều lần.

## 6. Load test

- Kịch bản k6 lưu trong repo: `tests/load/<luồng>.js` (ví dụ `checkout.js`), có **ngưỡng đạt/không đạt** (`thresholds`) lấy từ ngân sách ở mục 1:
  ```js
  export const options = {
    stages: [{ duration: '2m', target: 200 }, { duration: '5m', target: 200 }],
    thresholds: { http_req_duration: ['p(95)<300'], http_req_failed: ['rate<0.01'] },
  };
  ```
- Chạy trên môi trường staging có dữ liệu gần thật, **không** chạy vào production khi chưa báo trước.
- Chạy trước sự kiện lớn hoặc sau thay đổi lớn về kiến trúc; không cần chạy mỗi PR.

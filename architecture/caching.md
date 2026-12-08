# Caching

> "There are only two hard things in Computer Science: cache invalidation and naming things." (Phil Karlton)

Cache làm hệ thống nhanh hơn nhưng thêm một nguồn sai lệch dữ liệu. **Chỉ cache khi đo thấy cần**, và luôn biết cách làm mới.

## 1. Các tầng cache

| Tầng | Cache gì | Công cụ | TTL gợi ý |
|---|---|---|---|
| Trình duyệt / CDN | Asset tĩnh (JS, CSS, ảnh, font) có hash trong tên file | `Cache-Control: public, max-age=31536000, immutable` | 1 năm |
| CDN | Trang/API public ít thay đổi | `s-maxage` + `stale-while-revalidate` | Vài phút |
| Next.js | Trang tĩnh, ISR, kết quả fetch | `revalidate`, tag | Theo nghiệp vụ |
| Client (TanStack Query) | Dữ liệu server trong phiên làm việc | `staleTime`, `gcTime` | `staleTime` 0–60s |
| Backend (Redis) | Kết quả query nặng, dữ liệu tra cứu, session, rate limit | Redis | Theo nghiệp vụ |
| In-memory (process) | Cấu hình, dữ liệu gần như bất biến | `Map` / `lru-cache` | Ngắn, nhớ có nhiều instance |

## 2. Quyết định có cache không

Cache khi **đủ cả 3**:
1. Đọc nhiều hơn ghi rất nhiều.
2. Tính toán/truy vấn tốn kém (đã đo).
3. Chấp nhận được việc dữ liệu cũ trong khoảng TTL.

❌ Không cache: số dư, tồn kho khi đặt hàng, quyền truy cập ngay sau khi bị thu hồi, dữ liệu theo user ở cache dùng chung.

## 3. Chiến lược

| Chiến lược | Mô tả | Khi nào |
|---|---|---|
| **Cache-aside** *(mặc định)* | Đọc cache → miss thì đọc DB rồi ghi cache | Hầu hết trường hợp |
| Write-through | Ghi DB đồng thời cập nhật cache | Dữ liệu đọc ngay sau khi ghi |
| Stale-while-revalidate | Trả dữ liệu cũ, làm mới ở nền | Trang public, dashboard |

```ts
async function getProduct(id: string): Promise<Product> {
  const key = CACHE_KEYS.product(id);
  const cached = await redis.get(key);
  if (cached) return productSchema.parse(JSON.parse(cached));

  const product = await productsRepo.findById(id);
  await redis.set(key, JSON.stringify(product), 'EX', PRODUCT_CACHE_TTL_SECONDS);
  return product;
}
```

## 4. Cache key

- Định nghĩa tập trung (`CACHE_KEYS`), có **tiền tố theo module và version**: `v1:product:{id}`, `v1:user:{id}:permissions`.
- Đổi cấu trúc dữ liệu cache → tăng version (`v2:`) thay vì xoá tay.
- Key chứa **mọi tham số** ảnh hưởng kết quả (locale, tenant, filter).
- Dữ liệu theo user phải có `userId`/`tenantId` trong key.

## 5. Invalidation

- Mỗi cache phải trả lời được: **"khi dữ liệu gốc đổi, cache này được làm mới thế nào?"**. Ghi rõ trong code (comment ở nơi định nghĩa key).
- Ưu tiên **xoá key khi ghi** (trong service sau khi commit transaction), kết hợp TTL làm lưới an toàn.
- Không cache mà không có TTL (trừ asset có hash).
- Dùng domain event (`ProductUpdatedEvent`) để xoá cache ở các module liên quan.

## 6. Tránh sự cố

| Vấn đề | Cách tránh |
|---|---|
| **Cache stampede**: nhiều request cùng miss, cùng đánh vào DB | Lock/single-flight, hoặc TTL ngẫu nhiên (jitter) |
| Cache sập kéo sập app | Lỗi cache → fallback đọc DB, log cảnh báo; không throw |
| Cache rác/phình to | Luôn có TTL, giới hạn bộ nhớ + chính sách loại bỏ (LRU) |
| Lộ dữ liệu giữa user | Không cache response có cookie/Authorization ở CDN (`Cache-Control: private`) |

## 7. TanStack Query (client)

- `staleTime` mặc định toàn app (ví dụ 30s) đặt trong `query-client.ts`; tuỳ chỉnh theo từng query khi có lý do.
- Dữ liệu gần như tĩnh (danh mục, cấu hình) → `staleTime` dài (vài phút đến `Infinity`).
- Sau mutation → invalidate theo query key factory ([stacks/react/async-data.md](../stacks/react/async-data.md#4-mutation-cập-nhật-ui-sau-khi-ghi)).

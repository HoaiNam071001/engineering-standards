# Comment, tài liệu & deprecation

## 1. Comment trong code

| ✅ Viết comment khi | ❌ Không viết comment khi |
|---|---|
| Giải thích **vì sao** chọn cách này (ràng buộc nghiệp vụ, workaround bug thư viện) | Lặp lại điều code đã nói (`// tăng i lên 1`) |
| Cảnh báo hệ quả không hiển nhiên ("đổi thứ tự sẽ làm hỏng ...") | Thay cho tên biến/hàm tồi → đổi tên |
| Link tới ticket, tài liệu, issue của thư viện | Đánh dấu ai sửa, khi nào → git đã lưu |
| Regex, thuật toán, công thức phức tạp | Code bị comment-out → xoá |

```ts
// ✅ giải thích vì sao
// Cổng thanh toán trả callback trùng lặp tới 3 lần (xem SHOP-812),
// nên kiểm tra idempotency theo transactionId trước khi cập nhật đơn.
if (await paymentsRepo.exists(transactionId)) return;
```

### Comment cho dòng code "chịu lực" (load-bearing)

Có những dòng trông như chi tiết nhỏ, có thể "dọn dẹp" đi, nhưng bỏ đi là hỏng. Đánh dấu rõ để người sau (và AI) không xoá nhầm:

```ts
// `timeZone: 'UTC'` là bắt buộc, không phải để trang trí: chuỗi yyyy-mm-dd được parse
// thành nửa đêm UTC. Format theo múi giờ máy sẽ ra ngày hôm trước ở phía tây UTC,
// và trang prerender lúc build sẽ lệch với lúc hydrate ở trình duyệt người xem.
const formatter = new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeZone: 'UTC' });
```

Dấu hiệu cần comment kiểu này: thứ tự gọi hàm quan trọng, option nhìn như mặc định nhưng không phải, workaround bug thư viện, giá trị phải khớp với hệ thống khác.

## 2. JSDoc / TSDoc

**Bắt buộc** cho:
- Hàm/class/type **public** của package dùng chung (`packages/*`) và `src/utils`, `src/hooks` dùng chung.
- Hàm có tham số hoặc hành vi không hiển nhiên từ tên + type.

**Không cần** cho: component/hàm nội bộ của feature có tên và type đã rõ.

```ts
/**
 * Phân bổ số tiền thành nhiều phần sao cho tổng các phần bằng đúng số ban đầu.
 * Phần dư được cộng dần vào các phần đầu tiên.
 *
 * @param amount - Số tiền (đơn vị nhỏ nhất, số nguyên)
 * @param ratios - Tỉ lệ từng phần, ví dụ [1, 1, 1]
 * @returns Mảng số tiền, tổng bằng `amount`
 * @example allocate(100, [1, 1, 1]) // [34, 33, 33]
 */
export function allocate(amount: number, ratios: readonly number[]): number[] { ... }
```

Không lặp type trong JSDoc (`@param {number}`); TypeScript đã có.

## 3. TODO / FIXME

Định dạng bắt buộc, có **người**, **ticket**:

```ts
// TODO(nam, SHOP-456): bỏ fallback này khi API v1 ngừng hoạt động (dự kiến 03/2027)
// FIXME(an, SHOP-470): tính sai khi đơn có > 100 sản phẩm
```

- `TODO` không có ticket → không được merge (có thể ép bằng ESLint `no-warning-comments` hoặc script CI).
- Định kỳ rà TODO cũ, chuyển vào [tech-debt](../process/tech-debt.md).

## 4. Tài liệu dự án

| Tài liệu | Vị trí | Nội dung tối thiểu |
|---|---|---|
| `README.md` | Root | Mô tả, yêu cầu (Node version), chạy local, biến môi trường, test, deploy, link tài liệu khác |
| `CLAUDE.md` | Root | Hướng dẫn ngắn cho AI ([templates/CLAUDE.template.md](../templates/CLAUDE.template.md)) |
| `docs/adr/` | | Quyết định kiến trúc ([architecture/adr](../architecture/adr/)) |
| `README.md` của module | `modules/payments/README.md` | Chỉ cho module **phức tạp**: luồng chính, trạng thái, tích hợp bên ngoài |
| API docs | `/docs` (OpenAPI) | Sinh tự động từ code |
| `CHANGELOG.md` | Root (thư viện/app có release) | Sinh tự động ([process/release.md](../process/release.md)) |

Tài liệu cập nhật **trong cùng PR** với thay đổi code. Tài liệu sai còn tệ hơn không có tài liệu.

Sơ đồ (luồng, kiến trúc) viết bằng **Mermaid** trong Markdown để review và sửa được qua git.

## 5. Deprecation: bỏ dần code / API

Không xoá đột ngột thứ đang có người dùng. Quy trình:

1. **Đánh dấu**:
   ```ts
   /** @deprecated Dùng `formatMoney` thay thế. Sẽ xoá sau 2027-03-01 (SHOP-901). */
   export function formatPrice(value: number): string { ... }
   ```
   Bật rule `@typescript-eslint/no-deprecated` để IDE/lint cảnh báo nơi đang dùng.
2. **Thông báo**: ghi trong CHANGELOG, thông báo team; API public: header `Deprecation` + `Sunset`, ghi trong tài liệu API.
3. **Chuyển đổi**: sửa các nơi đang dùng sang cái mới (tốt nhất trong cùng PR nếu ít).
4. **Xoá** sau thời hạn đã hẹn (nội bộ: ≥ 1 sprint; API public: ≥ 3–6 tháng hoặc theo cam kết với khách hàng).

API REST: thay đổi phá vỡ → version mới (`/v2`), giữ `/v1` đến hết hạn ([architecture/api-design.md](../architecture/api-design.md)).

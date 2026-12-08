# Ngày giờ & Tiền

Hai loại dữ liệu gây bug âm thầm nhiều nhất: sai múi giờ, sai làm tròn. Theo đúng các quy tắc dưới đây ở cả FE, BE và DB.

## Phần 1: Ngày giờ

### Quy tắc vàng

> **Lưu và truyền ở UTC. Chỉ chuyển sang múi giờ địa phương khi hiển thị.**

| Tầng | Quy tắc |
|---|---|
| Database | `timestamptz` (thời điểm), `date` (ngày không có giờ: ngày sinh, ngày lễ) |
| API | ISO 8601 có `Z`: `"2026-12-08T08:00:00Z"`; ngày thuần: `"2026-12-08"` |
| Backend | Server chạy `TZ=UTC`; tính toán bằng `Date`/thư viện ở UTC |
| Frontend | Parse ISO → hiển thị theo múi giờ người dùng (mặc định `Asia/Ho_Chi_Minh`) |

### Phân biệt "thời điểm" và "ngày lịch"

| Loại | Ví dụ | Lưu |
|---|---|---|
| Thời điểm (instant) | Lúc tạo đơn, lúc thanh toán | `timestamptz` / ISO có `Z` |
| Ngày lịch | Ngày sinh, hạn chót "trong ngày 31/12" | `date` / `"YYYY-MM-DD"`, **không** kèm giờ, không chuyển múi giờ |
| Giờ địa phương lặp lại | Cửa hàng mở 8:00 mỗi ngày | `time` + múi giờ của cửa hàng |

❌ Lưu ngày sinh dạng `2000-05-10T00:00:00Z` → hiển thị ở múi giờ âm sẽ thành 09/05.

### Thư viện & helper

- Dùng **một** thư viện cho cả dự án: `date-fns` (+ `date-fns-tz` hoặc `@date-fns/tz`) hoặc `dayjs` (+ plugin `utc`, `timezone`).
- Tạo helper dùng chung ở `src/utils/date/` (FE) và `common/date/` (BE): `formatDate`, `formatDateTime`, `formatRelative`, `startOfDayInTz`.
- Không gọi `new Date().toLocaleString()` rải rác; không tự cộng `7 * 60 * 60 * 1000` để "đổi sang giờ Việt Nam".
- Định dạng hiển thị là constant: `DATE_FORMAT = 'dd/MM/yyyy'`, `DATETIME_FORMAT = 'HH:mm dd/MM/yyyy'`.

### Các bẫy hay gặp

| Bẫy | Cách tránh |
|---|---|
| `new Date('2026-12-08')` hiểu là UTC, `new Date('2026-12-08T00:00')` hiểu là giờ máy | Luôn parse bằng thư viện với định dạng rõ ràng |
| Lọc "đơn hàng hôm nay" theo ngày UTC | Tính khoảng `[đầu ngày, cuối ngày)` theo múi giờ người dùng rồi đổi sang UTC |
| So sánh ngày bằng chuỗi đã format | So sánh timestamp hoặc dùng hàm của thư viện |
| Test phụ thuộc giờ hiện tại | Fake timer (`vi.useFakeTimers()`, `vi.setSystemTime`) |
| Tháng trong JS bắt đầu từ 0 | Dùng thư viện, tránh `new Date(y, m, d)` |

## Phần 2: Tiền

### Quy tắc vàng

> **Không bao giờ dùng số thực (float) cho tiền.** `0.1 + 0.2 = 0.30000000000000004`

| Tầng | Quy tắc |
|---|---|
| Database | `bigint` (đơn vị nhỏ nhất) hoặc `numeric(19,4)` |
| API | `{ "amount": 150000, "currency": "VND" }`: số nguyên đơn vị nhỏ nhất + mã ISO 4217 |
| Code | Số nguyên; phép chia/phần trăm dùng thư viện decimal (`decimal.js`, `big.js`) hoặc `dinero.js` |
| Hiển thị | `Intl.NumberFormat` qua helper `formatMoney(money, locale)` |

Đơn vị nhỏ nhất: VND = đồng (0 chữ số thập phân), USD = cent (2 chữ số).

### Tính toán

```ts
// ❌
const discount = total * 0.15;

// ✅ chia/nhân phần trăm với quy tắc làm tròn rõ ràng
const DISCOUNT_RATE_BPS = 1500; // 15% tính bằng basis point
const discount = Math.round((total * DISCOUNT_RATE_BPS) / 10_000);
```

- Quy tắc làm tròn là **quyết định nghiệp vụ**: ghi rõ (làm tròn từng dòng hay tổng, làm tròn lên/xuống/gần nhất), đặt ở một hàm duy nhất.
- Chia tiền thành nhiều phần (trả góp, chia hoá đơn) → phân bổ phần dư để tổng khớp tuyệt đối (`allocate` của dinero.js).
- **Mọi tính toán giá cuối cùng ở backend.** FE chỉ hiển thị và tính tạm để xem trước.
- Không cộng tiền khác loại tiền tệ.

### Test

Có test cho: làm tròn, giảm giá, thuế, phân bổ phần dư, số tiền 0, số tiền rất lớn.

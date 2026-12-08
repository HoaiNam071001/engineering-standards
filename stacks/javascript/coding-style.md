# javascript: Coding Style

Format (dấu chấm phẩy, nháy, xuống dòng) **do Prettier quyết định**, không tranh luận trong review.
File này chỉ ghi quy tắc về **cách viết**.

## 1. Biến

```js
// ❌
var count = 0;
let user = getUser();   // không gán lại → nên là const

// ✅
const user = getUser();
let retries = 0;        // có gán lại
```

## 2. So sánh & giá trị rỗng

```js
// ❌
if (value == null) {}
const name = input.name || 'Guest';      // '' và 0 cũng bị thay
const city = user && user.address && user.address.city;

// ✅
if (value === null || value === undefined) {}
const name = input.name ?? 'Guest';
const city = user?.address?.city;
```

## 3. Hàm

- Dùng **arrow function** cho callback và hàm ngắn; `function` declaration cho hàm cấp module (được hoist, có tên trong stack trace) đều chấp nhận, nhưng **thống nhất trong một dự án**.
- Nhiều hơn 3 tham số → dùng object + destructuring:

```js
// ❌
createUser('An', 'an@x.com', 25, true, 'admin');

// ✅
createUser({ name: 'An', email: 'an@x.com', age: 25, isActive: true, role: 'admin' });

function createUser({ name, email, age, isActive = true, role = 'member' }) { ... }
```

- Giá trị mặc định đặt ở tham số, không `x = x || default` trong thân hàm.

## 4. Bất biến

```js
// ❌ sửa object/array đầu vào
function addItem(cart, item) {
  cart.items.push(item);
  return cart;
}

// ✅ trả về bản mới
function addItem(cart, item) {
  return { ...cart, items: [...cart.items, item] };
}
```

Ưu tiên `map`, `filter`, `reduce`, `toSorted()`, `toReversed()` (không mutate) hơn `sort()` / `reverse()` / `push` trên dữ liệu dùng chung.
`reduce` phức tạp khó đọc → dùng vòng `for...of`.

## 5. Bất đồng bộ

```js
// ❌ promise trôi nổi: lỗi bị nuốt
saveLog(data);

// ❌ await tuần tự những việc độc lập
const user = await getUser(id);
const orders = await getOrders(id);

// ✅
await saveLog(data);
const [user, orders] = await Promise.all([getUser(id), getOrders(id)]);
```

- Không trộn `async/await` với `.then()` trong cùng một hàm.
- Không dùng `await` trong vòng lặp khi các bước độc lập; dùng `Promise.all` (giới hạn concurrency với `p-limit` nếu nhiều).
- Dùng `Promise.allSettled` khi muốn chạy hết dù một số lỗi.

## 6. Module

```js
// ❌ default export: tên tuỳ tiện khi import, khó refactor/tìm kiếm
export default function formatPrice() {}

// ✅ named export
export function formatPrice() {}
```

- Ngoại lệ: framework yêu cầu default export (Next.js `page.tsx`, `layout.tsx`, React.lazy).
- Thứ tự import: thư viện ngoài → alias nội bộ (`@/...`) → tương đối (`./`). Để ESLint tự sắp xếp.
- Không import vòng tròn (circular).

### Barrel file (`index.ts` re-export)

Barrel tiện cho import ngắn, nhưng dùng tràn lan sẽ làm chậm build/test (phải nạp cả cây module), gây import vòng tròn và tăng bundle khi tree-shaking không hoạt động.

| ✅ Dùng barrel | ❌ Không dùng barrel |
|---|---|
| Public API của **một feature/module** (`features/orders/index.ts`) | Ở **mọi folder** (`components/index.ts`, `utils/index.ts`, `hooks/index.ts`) |
| Public API của **package** trong monorepo | Barrel lồng barrel (`index.ts` re-export `index.ts` khác) |
| | Bên trong chính feature đó (file trong `orders/` import nhau bằng đường dẫn trực tiếp) |

```ts
// features/orders/index.ts: chỉ export những gì bên ngoài cần, liệt kê tường minh
export { OrderList } from './components/order-list';
export { useOrders } from './api/get-orders';
export type { Order } from './types';

// ❌ export * from './components';   // lộ hết nội bộ, khó tree-shake
```

Shared component import trực tiếp theo file: `import { Button } from '@/components/ui/button'`.

## 7. Chuỗi, số, ngày

- Template literal thay vì nối chuỗi: `` `Hello ${name}` ``.
- Format tiền/số theo locale: `new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n)`.
- **Không tính tiền bằng số thực** (`0.1 + 0.2 !== 0.3`): dùng số nguyên đơn vị nhỏ nhất hoặc thư viện decimal.
- Ngày giờ: dùng `date-fns` hoặc `dayjs`; truyền/lưu ở dạng ISO UTC.
- Chi tiết về ngày giờ và tiền: [core/datetime-money.md](../../core/datetime-money.md).

## 8. Điều kiện

- Ưu tiên early return (xem [core/principles.md](../../core/principles.md#6-hàm)).
- `switch` dài hoặc map giá trị → dùng object lookup:

```js
// ❌
function getStatusLabel(status) {
  switch (status) {
    case 'PAID': return 'Đã thanh toán';
    case 'SHIPPED': return 'Đang giao';
    default: return 'Không rõ';
  }
}

// ✅
const STATUS_LABELS = { PAID: 'Đã thanh toán', SHIPPED: 'Đang giao' };
const getStatusLabel = (status) => STATUS_LABELS[status] ?? 'Không rõ';
```

## 9. Class

- Ưu tiên hàm + module cho logic thuần. Dùng class khi cần đóng gói state + hành vi, hoặc framework yêu cầu (NestJS).
- Trường private: `#field` (JS) hoặc `private` (TS).

## 10. Comment

- Viết comment giải thích **vì sao**, không phải **làm gì**.
- `// TODO(tên): mô tả + mã ticket` để có chủ và theo dõi được.
- Không để code bị comment-out. Git đã lưu lịch sử.
- JSDoc cho hàm public của thư viện/package dùng chung.

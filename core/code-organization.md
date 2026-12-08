# Tổ chức code: chia nhỏ, dùng chung, constants

Ba quy tắc giúp codebase dễ sửa lâu dài và cũng giúp AI đọc ít token hơn (xem [debugging.md](debugging.md#phần-b-debug-cùng-ai-tiết-kiệm-token)):
1. **File nhỏ, một trách nhiệm**
2. **Thứ dùng nhiều nơi thì tách ra dùng chung**
3. **Không hardcode: khai báo constants một chỗ, dùng nhiều nơi**

---

## 1. Giới hạn kích thước

| Đối tượng | Khuyến nghị | Tối đa (ESLint báo lỗi) |
|---|---|---|
| File bất kỳ (`.ts`, `.js`) | ≤ 200 dòng | **300 dòng** |
| React component (`.tsx`) | ≤ 150 dòng | **250 dòng** |
| Hàm / method | ≤ 30 dòng | **50 dòng** |
| Tham số của hàm | ≤ 3 | 4 (nhiều hơn → object) |
| Độ sâu lồng `if/for` | ≤ 2 | 3 |
| Props của component | ≤ 7 | 10 |
| Số component export trong 1 file | 1 | 1 (+ component con nội bộ nhỏ) |

Ngoại lệ (được tắt rule `max-lines`): file sinh tự động, file migration, file test lớn, file cấu hình, file constants/i18n dạng dữ liệu thuần.
Mọi ngoại lệ khác phải có comment giải thích: `/* eslint-disable max-lines -- lý do */`.

> Dòng đếm **không tính** dòng trống và comment (`skipBlankLines`, `skipComments`).

## 2. Khi nào phải tách

Tách ngay khi gặp **một trong các dấu hiệu** sau, không đợi chạm giới hạn:

| Dấu hiệu | Cách tách |
|---|---|
| File vượt giới hạn ở bảng trên | Tách theo trách nhiệm (xem bên dưới) |
| Tên file/hàm phải dùng "và" để mô tả (`validateAndSave`) | Tách thành 2 hàm |
| Component có nhiều khối UI tách biệt (header, list, filter, footer) | Mỗi khối là 1 component con |
| Component vừa lấy dữ liệu, vừa xử lý logic, vừa render | Tách: hook lấy dữ liệu / hook logic / component hiển thị |
| JSX có `map` với nội dung item > ~10 dòng | Tách component `XxxItem` |
| Có ≥ 3 `useState` liên quan đến cùng một việc | Tách custom hook |
| Service có > ~7 public method hoặc phục vụ nhiều use case khác nhau | Tách service theo use case |
| Hàm có nhiều đoạn được ngăn bằng comment `// bước 1`, `// bước 2` | Mỗi bước là một hàm |
| Một thay đổi nhỏ buộc phải đọc cả file dài để hiểu | File đang làm quá nhiều việc |

### Tách theo trách nhiệm: ví dụ component

```
// ❌ order-page.tsx 420 dòng: fetch + filter + bảng + modal + format

// ✅
features/orders/
├── components/
│   ├── order-page.tsx           # ghép các phần lại (≤ 60 dòng)
│   ├── order-filters.tsx        # bộ lọc
│   ├── order-table.tsx          # bảng
│   ├── order-table-row.tsx      # 1 dòng
│   └── cancel-order-dialog.tsx  # modal
├── hooks/
│   └── use-order-filters.ts     # state + logic bộ lọc (đồng bộ URL)
├── api/
│   └── get-orders.ts            # useOrders()
└── utils/
    └── format-order-status.ts
```

### Tách theo trách nhiệm: ví dụ backend

```
// ❌ orders.service.ts 600 dòng: tạo đơn, huỷ, hoàn tiền, báo cáo, gửi mail

// ✅
modules/orders/
├── services/
│   ├── place-order.service.ts
│   ├── cancel-order.service.ts
│   └── refund-order.service.ts
├── orders.report.service.ts
└── (gửi mail → module notifications lắng nghe event)
```

## 3. Dùng chung: khi nào tách ra shared

### Quy tắc "2 nơi"

| Tình huống | Đặt ở đâu |
|---|---|
| Chỉ 1 component/file dùng | Để cạnh nơi dùng (cùng file hoặc cùng folder) |
| ≥ 2 nơi **trong cùng 1 feature/module** dùng | Đưa lên folder dùng chung của feature: `features/x/components/`, `features/x/utils/` |
| ≥ 2 **feature/module khác nhau** dùng | Đưa xuống tầng shared: `src/components/`, `src/hooks/`, `src/utils/`, `common/` (BE) |
| ≥ 2 **app khác nhau** dùng (web, admin, api) | Đưa vào `packages/` của monorepo |

> **UI và hằng số**: thấy lặp ở nơi thứ 2 là tách ngay.
> **Logic nghiệp vụ** trông giống nhau: cân nhắc theo Rule of Three ([principles.md](principles.md#4-dry-nhưng-đừng-quá-tay)), vì hai đoạn giống nhau hôm nay có thể thay đổi theo hai hướng khác nhau ngày mai.

### Điều kiện để một thứ được vào shared

- **Không chứa nghiệp vụ** của feature cụ thể. `Button`, `DataTable`, `formatCurrency` được; `OrderStatusBadge` thì để trong feature `orders`.
- **API tổng quát, cấu hình qua props/tham số**, không `if (feature === 'orders')` bên trong.
- Có **type rõ ràng** và **test** (với util) hoặc ví dụ dùng (với component, ví dụ Storybook nếu có).
- Đặt tên theo **chức năng**, không theo nơi dùng đầu tiên (`ConfirmDialog`, không phải `DeleteOrderDialog`).

### Các tầng component dùng chung (Frontend)

Chi tiết tại [stacks/react/components.md](../stacks/react/components.md).

| Tầng | Vị trí | Ví dụ |
|---|---|---|
| UI primitives | `src/components/ui/` | `Button`, `Input`, `Select`, `Badge`, `Dialog` |
| Composite dùng chung | `src/components/` | `DataTable`, `ConfirmDialog`, `EmptyState`, `PageHeader`, `SearchInput` |
| Layout | `src/components/layouts/` | `MainLayout`, `AuthLayout` |
| Feature component | `src/features/x/components/` | `OrderTable`, `OrderStatusBadge` |

## 4. Constants: không hardcode

### Cái gì phải là constant

| Loại | ❌ Hardcode | ✅ Constant |
|---|---|---|
| Số có ý nghĩa | `if (items.length > 50)` | `MAX_CART_ITEMS` |
| Thời gian | `setTimeout(fn, 300000)` | `SESSION_REFRESH_INTERVAL_MS` |
| Đường dẫn route | `navigate('/orders/' + id)` | `ROUTES.orderDetail(id)` |
| Endpoint API | `apiClient.get('/api/v1/orders')` | `API_ENDPOINTS.orders.list` |
| Giá trị enum / trạng thái | `status === 'PAID'` rải rác | `ORDER_STATUS.PAID` + type suy từ nó |
| Key localStorage / cookie / query key | `localStorage.getItem('token')` | `STORAGE_KEYS.accessToken` |
| Mã lỗi | `code: 'ORDER_NOT_FOUND'` ở nhiều nơi | `ERROR_CODES.ORDER_NOT_FOUND` |
| Regex | `/^0\d{9}$/` lặp lại | `PHONE_REGEX_VN` |
| Màu, khoảng cách, font | `color: '#1a73e8'` | Design token (Tailwind theme, CSS variable) |
| Text hiển thị cho người dùng | `'Đặt hàng thành công'` rải rác | File i18n / `MESSAGES` |
| Cấu hình môi trường | `'https://api.shop.vn'` | `env.API_URL` (xem [security.md](security.md)) |

**Không cần** làm constant: `0`, `1`, `-1`, `''`, `true/false` với nghĩa hiển nhiên; chuỗi chỉ dùng **một lần** và tự giải thích (ví dụ `className`).

### Đặt constants ở đâu

| Phạm vi | Vị trí |
|---|---|
| Chỉ dùng trong 1 file | Đầu file đó |
| Dùng trong 1 feature/module | `features/x/constants.ts` · `modules/x/x.constants.ts` |
| Dùng toàn app | `src/constants/` (`routes.ts`, `storage-keys.ts`, `pagination.ts`...) |
| Dùng chung FE + BE | `packages/contracts` (trạng thái, mã lỗi, giới hạn validate) |
| Phụ thuộc môi trường | Biến môi trường + `config/env.ts`, **không** phải constant |

Không tạo một file `constants.ts` khổng lồ chứa mọi thứ; chia theo chủ đề.

### Cách viết

```ts
// src/constants/routes.ts
export const ROUTES = {
  home: '/',
  orders: '/orders',
  orderDetail: (id: string) => `/orders/${id}`,
} as const;

// packages/contracts/src/order-status.ts
export const ORDER_STATUS = {
  AWAITING_PAYMENT: 'AWAITING_PAYMENT',
  PAID: 'PAID',
  SHIPPED: 'SHIPPED',
  CANCELLED: 'CANCELLED',
} as const;
export type OrderStatus = (typeof ORDER_STATUS)[keyof typeof ORDER_STATUS];

export const ORDER_STATUS_LABEL: Record<OrderStatus, string> = {
  AWAITING_PAYMENT: 'Chờ thanh toán',
  PAID: 'Đã thanh toán',
  SHIPPED: 'Đang giao',
  CANCELLED: 'Đã huỷ',
};

// src/constants/time.ts
export const ONE_MINUTE_MS = 60 * 1000;
export const SESSION_REFRESH_INTERVAL_MS = 5 * ONE_MINUTE_MS;
```

- Tên `UPPER_SNAKE_CASE`, có đơn vị (`_MS`, `_BYTES`, `_VND`).
- Luôn `as const` để giữ literal type.
- Dùng `Record<Type, ...>` cho bảng ánh xạ, giúp TypeScript báo lỗi khi thêm trạng thái mới mà quên label.
- Constant **không chứa logic**. Nếu cần tính toán, viết hàm thuần cạnh nó.

### Suy ra thay vì duy trì bảng tra tay

Nếu giá trị **tính được** từ dữ liệu sẵn có, đừng bắt người viết duy trì một bảng ánh xạ tay. Bảng tay sẽ thiếu mục mới và lệch theo thời gian.

| ❌ Duy trì tay | ✅ Suy ra |
|---|---|
| Map `category → màu` phải thêm mỗi khi có category mới | Hash chuỗi category → chọn trong palette cố định (cùng input luôn ra cùng màu) |
| Danh sách route/menu viết tay | Sinh từ cấu trúc thư mục ([auto-discovery](../architecture/frontend.md#auto-discovery-thêm-module--thêm-folder)) |
| Type viết tay song song với schema | `z.infer<typeof schema>` |
| Mảng các giá trị enum viết lại ở UI | Lấy từ `Object.values(ORDER_STATUS)` |

```ts
const CATEGORY_PALETTE = ['indigo', 'sky', 'emerald', 'amber', 'rose'] as const;

/** Cùng một category luôn ra cùng một màu, không cần bảng tra. */
export function categoryColor(category: string): (typeof CATEGORY_PALETTE)[number] {
  let hash = 0;
  for (const char of category) hash = (hash * 31 + char.charCodeAt(0)) | 0;
  return CATEGORY_PALETTE[Math.abs(hash) % CATEGORY_PALETTE.length]!;
}
```

Ngoại lệ: khi ánh xạ mang **ý nghĩa nghiệp vụ** (trạng thái `CANCELLED` phải màu đỏ), dùng `Record<Type, ...>` viết tường minh để TypeScript bắt thiếu mục.

## 5. Code generator: tạo module mới theo khuôn

Khi đã có ≥ 3 feature/module cùng cấu trúc, tạo **generator** để module mới sinh ra đúng chuẩn ngay từ đầu (đúng folder, đúng tên file, có sẵn test và export):

```bash
pnpm gen feature orders     # tạo src/features/orders/{api,components,hooks,...}, index.ts, test mẫu
pnpm gen module payments    # BE: controller, service, repository, dto, module, test
```

- Công cụ: [plop](https://plopjs.com/), [hygen](https://www.hygen.io/), `nest g resource` (NestJS), hoặc một script nhỏ copy folder mẫu.
- **Chỉ làm khi kiến trúc đã ổn định.** Generator viết quá sớm sẽ nhân bản một cấu trúc chưa đúng.
- Khuôn mẫu là code thật trong repo (`templates/feature/`), được lint và review như code khác.
- Kết hợp với skill AI `/new-feature` (xem [ai/skills-and-subagents.md](../ai/skills-and-subagents.md)): skill gọi generator rồi điền nghiệp vụ, thay vì để AI tự tạo cấu trúc mỗi lần mỗi khác.

## 6. Ép bằng tool

Cấu hình đầy đủ ở [stacks/javascript/tooling.md](../stacks/javascript/tooling.md) và [stacks/typescript/tooling.md](../stacks/typescript/tooling.md):

```js
'max-lines': ['error', { max: 300, skipBlankLines: true, skipComments: true }],
'max-lines-per-function': ['warn', { max: 50, skipBlankLines: true, skipComments: true }],
'max-params': ['warn', 3],
'max-depth': ['warn', 3],
'complexity': ['warn', 10],
'@typescript-eslint/no-magic-numbers': ['warn', {
  ignore: [-1, 0, 1, 2, 100],
  ignoreEnums: true, ignoreNumericLiteralTypes: true,
  ignoreReadonlyClassProperties: true, ignoreTypeIndexes: true,
  ignoreArrayIndexes: true, ignoreDefaultValues: true,
}],
'react/no-multi-comp': ['warn', { ignoreStateless: true }],
```

Với code cũ chưa đạt, bật ở mức `warn` trước, sửa dần, rồi nâng lên `error`.

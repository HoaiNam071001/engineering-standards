# Kiến trúc Frontend

Áp dụng cho React (Vite) và Next.js. Dựa trên [bulletproof-react](https://github.com/alan2207/bulletproof-react) và [Feature-Sliced Design](https://feature-sliced.design/).
Cấu trúc thư mục chi tiết cho từng framework: [stacks/react](../stacks/react/project-structure.md), [stacks/nextjs](../stacks/nextjs/project-structure.md).

## Mô hình: Feature-based

```
src/
├── app/          # Khởi tạo ứng dụng: router, providers, layout gốc
├── features/     # Mỗi tính năng nghiệp vụ là 1 folder độc lập
│   └── orders/
│       ├── api/          # gọi API + query hooks của feature
│       ├── components/   # UI riêng của feature
│       ├── hooks/
│       ├── types/
│       ├── utils/
│       └── index.ts      # PUBLIC API: chỉ export những gì bên ngoài được dùng
├── components/   # UI dùng chung, KHÔNG chứa nghiệp vụ (Button, Modal, Table)
├── hooks/        # hooks dùng chung
├── lib/          # cấu hình thư viện: api-client, query-client, i18n
├── stores/       # global state (nếu thật sự cần)
├── types/        # type dùng chung
├── utils/        # hàm thuần dùng chung
├── constants/    # hằng số toàn app: routes, storage keys... (xem core/code-organization.md)
└── config/       # env
```

## Luật phụ thuộc (one-way)

```
app  ──►  features  ──►  components / hooks / lib / utils / types
```

- `features/*` **không import lẫn nhau**. Cần dùng chung → đưa xuống tầng shared, hoặc ghép chúng ở tầng `app/` (route/page).
- Tầng shared **không import** từ `features/` hay `app/`.
- Component/hook/util dùng ở ≥ 2 feature → chuyển xuống tầng shared (quy tắc "2 nơi" tại [core/code-organization.md](../core/code-organization.md#3-dùng-chung-khi-nào-tách-ra-shared)).
- Import feature qua `index.ts`: `import { OrderList } from '@/features/orders'`, không `@/features/orders/components/order-list`.

Ép bằng ESLint:
```js
// eslint.config.js (trích)
'import/no-restricted-paths': ['error', {
  zones: [
    { target: './src/features/orders', from: './src/features', except: ['./orders'] },
    { target: './src/features', from: './src/app' },
    { target: ['./src/components', './src/hooks', './src/lib', './src/utils', './src/types'],
      from: ['./src/features', './src/app'] },
  ],
}],
```

## Auto-discovery: thêm module = thêm folder

Với những app có **nhiều mục cùng dạng**, như trang tài liệu, widget dashboard, module admin, trang landing theo chiến dịch hay plugin, hãy để hệ thống **tự tìm module từ cấu trúc thư mục** thay vì bắt người viết đăng ký tay ở route, mảng cấu hình, menu...

> Quy tắc: **Thêm một mục mới = thêm một folder. Không sửa file nào khác.** Nếu phải sửa `App.tsx` hay một danh sách tập trung để mục mới hiện ra, thiết kế đang sai.

```
src/modules/
├── _template/            # khuôn để copy, bị loại khỏi registry
│   ├── meta.ts
│   └── index.tsx
├── orders-report/
│   ├── meta.ts           # bắt buộc: metadata nhẹ (title, category, icon...), nạp NGAY
│   ├── index.tsx         # bắt buộc: nội dung nặng, nạp LAZY
│   └── chart.tsx         # tuỳ chọn: component riêng của module
└── revenue-report/
```

```ts
// src/registry/modules.ts
import { lazy, type ComponentType } from 'react';
import { moduleMetaSchema, type ModuleEntry } from '@/types/module';

const metaModules = import.meta.glob<{ default: unknown }>('../modules/*/meta.ts', { eager: true });
const pageLoaders = import.meta.glob<{ default: ComponentType }>('../modules/*/index.tsx');

export const modules: ModuleEntry[] = Object.entries(metaModules)
  .filter(([path]) => !path.includes('/_template/'))
  .map(([path, mod]) => {
    const slug = path.split('/').at(-2)!;                 // tên folder = slug = route
    const loader = pageLoaders[path.replace('/meta.ts', '/index.tsx')];
    if (!loader) throw new Error(`Module "${slug}" thiếu index.tsx`); // fail fast lúc build
    return { slug, meta: moduleMetaSchema.parse(mod.default), Component: lazy(loader) };
  });
```

Lợi ích:
- **Không có danh sách tay** để quên cập nhật hay bị conflict khi merge.
- **Lazy load tự động**: mỗi folder là một chunk JS riêng, trang danh sách chỉ tải `meta.ts`.
- **Hợp đồng rõ ràng**: thiếu file hoặc `meta` sai schema thì build lỗi ngay.
- AI/người mới thêm module chỉ cần copy `_template/`. Có thể kèm skill `/new-<module>` để dựng khung.

Điều kiện:
- `meta.ts` **nhẹ**, không import thư viện nặng (vì được nạp ngay cho mọi module).
- Tên folder `kebab-case`, vì nó là slug và route.
- Validate `meta` bằng schema (Zod) hoặc `satisfies ModuleMeta`.
- Ghi quy tắc "thêm folder, không sửa chỗ khác" vào `CLAUDE.md` của dự án.

> Next.js App Router đã làm sẵn điều này cho route (`app/<route>/page.tsx`). Pattern trên dùng cho Vite SPA, hoặc cho danh sách module *bên trong* một trang.

## Phân loại state: chọn đúng công cụ

| Loại state | Ví dụ | Công cụ |
|---|---|---|
| **Server state** (dữ liệu từ API) | danh sách đơn hàng, profile | **TanStack Query** (hoặc Server Components ở Next.js). ❌ Không nhét vào Redux/Zustand |
| **URL state** | filter, tab, trang hiện tại, search | Query string (`useSearchParams`, `nuqs`) để share/bookmark được |
| **Form state** | input form | **React Hook Form + Zod** |
| **Local UI state** | mở/đóng modal, hover | `useState` |
| **Global client state** | theme, giỏ hàng offline, user session phía client | **Zustand** hoặc Context (ít thay đổi). Giữ càng nhỏ càng tốt |
| **Persistent state** (còn lại sau khi tải lại trang) | theme đã chọn, cột bảng đã ẩn, bản nháp form | `localStorage` qua **một helper** có schema + version (xem dưới). Không lưu token hay dữ liệu nhạy cảm |

> Phần lớn "global state" thực ra là server state. Dùng TanStack Query đúng cách sẽ xoá được 80% store.

Persistent state: không gọi `localStorage` rải rác. Dữ liệu cũ trong trình duyệt người dùng có thể sai định dạng sau khi bạn đổi code, nên phải **validate khi đọc** và có **version**:

```ts
// lib/storage.ts
export function createStorage<T>(key: string, schema: z.ZodType<T>, fallback: T, version = 1) {
  const fullKey = `app:${key}:v${version}`;     // đổi cấu trúc → tăng version, key cũ bị bỏ qua
  return {
    get(): T {
      try {
        const raw = localStorage.getItem(fullKey);
        if (!raw) return fallback;
        const parsed = schema.safeParse(JSON.parse(raw));
        return parsed.success ? parsed.data : fallback;
      } catch {
        return fallback;                         // SSR, chế độ riêng tư, JSON hỏng
      }
    },
    set(value: T) {
      try { localStorage.setItem(fullKey, JSON.stringify(value)); } catch { /* đầy bộ nhớ: bỏ qua */ }
    },
  };
}

export const tableColumnsStorage = createStorage('orders-columns', z.array(z.string()), []);
```

Zustand có middleware `persist` (có `version` + `migrate`) cũng đạt yêu cầu này.

## Gọi API

- Một **api-client** duy nhất (`lib/api-client.ts`) xử lý: base URL, gắn token, parse lỗi về dạng chuẩn, refresh token.
- Mỗi feature có `api/` chứa hàm gọi API + hook query/mutation:
  ```ts
  // features/orders/api/get-orders.ts
  export const getOrders = (params: GetOrdersParams) =>
    apiClient.get<Paginated<Order>>('/orders', { params });

  export const ordersQueryKeys = {
    all: ['orders'] as const,
    list: (params: GetOrdersParams) => [...ordersQueryKeys.all, 'list', params] as const,
  };

  export const useOrders = (params: GetOrdersParams) =>
    useQuery({ queryKey: ordersQueryKeys.list(params), queryFn: () => getOrders(params) });
  ```
- Type response lấy từ package dùng chung với BE (xem [monorepo.md](monorepo.md)) hoặc generate từ OpenAPI. **Không định nghĩa tay type trùng lặp với BE.**

## Xử lý lỗi & trạng thái

- Mỗi màn hình dữ liệu có đủ 4 trạng thái: **loading**, **error**, **empty**, **success**.
- Error Boundary ở cấp route; lỗi không mong đợi gửi về Sentry.
- Lỗi API hiển thị message thân thiện theo `error.code`, không hiển thị message kỹ thuật.

## Hiệu năng

- Code-splitting theo route (`lazy`, hoặc tự động với Next.js).
- Ảnh: đúng kích thước, định dạng hiện đại (WebP/AVIF), lazy load (`next/image`).
- Danh sách dài → virtualization (`@tanstack/react-virtual`).
- Đo trước khi tối ưu: React DevTools Profiler, Lighthouse, Web Vitals. Không rải `useMemo`/`useCallback` khắp nơi khi chưa đo.

## Trình duyệt hỗ trợ

Ghi rõ danh sách trình duyệt hỗ trợ trong `package.json` để công cụ build, Autoprefixer, Babel/SWC và lint dùng chung một nguồn:

```json
{ "browserslist": ["defaults and supports es6-module", "not dead"] }
```

- Chỉnh theo người dùng thật (xem analytics); ví dụ app nội bộ chỉ cần 2 phiên bản Chrome/Edge gần nhất.
- Ghi chính sách vào README: trình duyệt nào được test, trình duyệt nào "chạy được nhưng không cam kết".
- Dùng API web mới (ví dụ `Array.prototype.toSorted`, CSS `:has`) thì kiểm tra trên [caniuse](https://caniuse.com/) với danh sách này; có thể bật `eslint-plugin-compat` để lint báo.

## Accessibility (a11y) tối thiểu

- Dùng thẻ HTML đúng nghĩa (`button`, `nav`, `main`, `label`).
- Mọi input có label; ảnh có `alt`; điều khiển được bằng bàn phím.
- Bật `eslint-plugin-jsx-a11y`.

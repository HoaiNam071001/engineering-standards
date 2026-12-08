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

## Phân loại state: chọn đúng công cụ

| Loại state | Ví dụ | Công cụ |
|---|---|---|
| **Server state** (dữ liệu từ API) | danh sách đơn hàng, profile | **TanStack Query** (hoặc Server Components ở Next.js). ❌ Không nhét vào Redux/Zustand |
| **URL state** | filter, tab, trang hiện tại, search | Query string (`useSearchParams`, `nuqs`) để share/bookmark được |
| **Form state** | input form | **React Hook Form + Zod** |
| **Local UI state** | mở/đóng modal, hover | `useState` |
| **Global client state** | theme, giỏ hàng offline, user session phía client | **Zustand** hoặc Context (ít thay đổi). Giữ càng nhỏ càng tốt |

> Phần lớn "global state" thực ra là server state. Dùng TanStack Query đúng cách sẽ xoá được 80% store.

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

## Accessibility (a11y) tối thiểu

- Dùng thẻ HTML đúng nghĩa (`button`, `nav`, `main`, `label`).
- Mọi input có label; ảnh có `alt`; điều khiển được bằng bàn phím.
- Bật `eslint-plugin-jsx-a11y`.

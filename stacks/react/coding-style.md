# react: Coding Style

## 1. Component

```tsx
// ✅ Chuẩn một component
import { type ReactNode } from 'react';

type OrderCardProps = {
  order: Order;
  onCancel?: (orderId: string) => void;
  footer?: ReactNode;
};

export function OrderCard({ order, onCancel, footer }: OrderCardProps) {
  const canCancel = order.status === 'AWAITING_PAYMENT';

  return (
    <article className="rounded border p-4">
      <h3>{order.code}</h3>
      {canCancel && onCancel && (
        <button type="button" onClick={() => onCancel(order.id)}>Huỷ đơn</button>
      )}
      {footer}
    </article>
  );
}
```

- **Function component**, named export, tên `PascalCase`.
- Type props đặt tên `<Component>Props`, khai báo ngay trên component.
- Không dùng `React.FC` (thêm `children` ngầm định ở bản cũ, khó dùng generic).
- Component **dưới ~150 dòng**. Dài hơn thì tách component con hoặc custom hook.
- Một file một component chính (component phụ nhỏ, chỉ dùng nội bộ thì được để chung).

## 2. Props

- Callback: prop `onXxx`, handler bên trong `handleXxx`.
- Boolean prop đặt tên `isXxx`/`hasXxx`/`showXxx`; truyền `<Modal isOpen />`.
- Tránh **prop drilling** quá 2–3 cấp → dùng composition (`children`, slot props) trước, Context sau.
- Không truyền object/array tạo mới mỗi render vào component được memo hoá.
- Không spread props bừa bãi (`{...props}`) trừ component wrapper của element HTML.

## 3. State: tối thiểu & đúng chỗ

Xem bảng phân loại state tại [architecture/frontend.md](../../architecture/frontend.md#phân-loại-state-chọn-đúng-công-cụ).

```tsx
// ❌ state thừa, phải đồng bộ bằng effect
const [items, setItems] = useState<Item[]>([]);
const [total, setTotal] = useState(0);
useEffect(() => { setTotal(items.reduce((s, i) => s + i.price, 0)); }, [items]);

// ✅ tính trực tiếp khi render
const [items, setItems] = useState<Item[]>([]);
const total = items.reduce((sum, item) => sum + item.price, 0);
```

- Đặt state ở component **thấp nhất** cần nó.
- State phụ thuộc nhau, chuyển trạng thái phức tạp → `useReducer`.
- Giá trị khởi tạo **tốn kém** (đọc `localStorage`, parse dữ liệu lớn) → truyền **hàm** để chỉ chạy một lần:
  ```tsx
  // ❌ readDraft() chạy lại ở MỌI lần render, kết quả bị bỏ đi
  const [draft, setDraft] = useState(readDraft());
  // ✅ chỉ chạy ở lần render đầu
  const [draft, setDraft] = useState(() => readDraft());
  ```
  Giá trị rẻ (`0`, `''`, `[]`) không cần.

## 4. `useEffect`: dùng ít nhất có thể

Effect chỉ để **đồng bộ với hệ thống bên ngoài** (DOM API, subscription, thư viện không phải React).

| ❌ Đừng dùng effect để | ✅ Thay bằng |
|---|---|
| Fetch dữ liệu | TanStack Query / Server Component / loader của router |
| Tính dữ liệu từ props/state | Tính trong lúc render (`useMemo` nếu đắt) |
| Xử lý hành động của user | Gọi trong event handler |
| Reset state khi prop đổi | `key` trên component |

Effect bắt buộc có cleanup nếu tạo subscription/timer/listener.

## 5. Custom hook

- Tên bắt đầu bằng `use`; trả về object khi có > 2 giá trị.
- Tách hook khi: logic dùng lại ở nhiều nơi, **hoặc** component quá dài và logic tách được khỏi UI.
- Hook của feature để trong `features/<x>/hooks/`; hook chung trong `src/hooks/`.

```tsx
export function useDisclosure(initial = false) {
  const [isOpen, setIsOpen] = useState(initial);
  const open = useCallback(() => setIsOpen(true), []);
  const close = useCallback(() => setIsOpen(false), []);
  const toggle = useCallback(() => setIsOpen((v) => !v), []);
  return { isOpen, open, close, toggle };
}
```

## 6. Danh sách & điều kiện

- `key` là ID ổn định. Index chỉ dùng cho list tĩnh không bao giờ thay đổi thứ tự.
- Điều kiện: cẩn thận với `0 && <X />` (render ra "0"). Dùng `count > 0 && ...` hoặc ternary.
- JSX điều kiện phức tạp → tách biến hoặc early return.

## 7. Hiệu năng

- **Đo trước khi tối ưu** (React DevTools Profiler).
- Nếu dùng **React Compiler** thì không cần `useMemo`/`useCallback`/`memo` thủ công. Nếu không, chỉ dùng khi đo thấy vấn đề hoặc truyền vào component được memo / dependency của hook.
- Lazy load route và component nặng: `lazy(() => import(...))` + `Suspense`.

## 8. Form

React Hook Form + Zod; schema dùng lại từ `packages/contracts` nếu có.

```tsx
const form = useForm<CreateOrderInput>({ resolver: zodResolver(createOrderSchema) });
```

## 9. Styling

- Chọn **một** cách cho toàn dự án: Tailwind CSS (khuyến nghị) **hoặc** CSS Modules.
- Tailwind: gộp class có điều kiện bằng `clsx` + `tailwind-merge` (`cn()`), sắp xếp class bằng `prettier-plugin-tailwindcss`.
- Không inline style trừ giá trị động (vị trí, kích thước tính toán).
- Component UI dùng chung để ở `src/components/ui/`, không chứa logic nghiệp vụ.

## 10. Test

- Test theo cách người dùng tương tác: `@testing-library/react` + `user-event`, query theo role/label (`getByRole('button', { name: /huỷ đơn/i })`), **không** query theo class/test-id trừ khi bất khả kháng.
- Mock API bằng **MSW**, không mock hook/module nội bộ.
- Test hook bằng `renderHook`.

```tsx
it('calls onCancel when cancel button is clicked', async () => {
  const onCancel = vi.fn();
  render(<OrderCard order={pendingOrder} onCancel={onCancel} />);
  await userEvent.click(screen.getByRole('button', { name: /huỷ đơn/i }));
  expect(onCancel).toHaveBeenCalledWith(pendingOrder.id);
});
```

## 11. SSR / SSG: render tất định (tránh lỗi hydration)

Khi HTML được render sẵn ở server hoặc lúc build (Next.js, Vite + prerender), React ở trình duyệt phải render ra **đúng y hệt** HTML đó. Nếu khác, sẽ bị lỗi hydration, nháy giao diện, hoặc hiển thị sai.

**Không dùng trong lúc render** (chỉ dùng trong `useEffect`, event handler, hoặc truyền từ server xuống):

| ❌ Trong render | Vì sao khác nhau | ✅ Thay bằng |
|---|---|---|
| `Date.now()`, `new Date()` | Server/lúc build và trình duyệt khác thời điểm | Lấy thời điểm ở server rồi truyền xuống; hoặc hiển thị sau khi mount |
| `Math.random()`, `crypto.randomUUID()` làm id | Mỗi lần chạy một giá trị | `useId()` |
| `window`, `localStorage`, `navigator`, `matchMedia` | Không tồn tại ở server | Đọc trong `useEffect`; hoặc dùng CSS (media query) thay vì JS |
| Format ngày/số theo **múi giờ/locale của máy** | Máy build và máy người xem khác múi giờ | Truyền `timeZone`, `locale` cố định vào `Intl` |

```ts
// ✅ cố định múi giờ khi format ngày thuần (yyyy-mm-dd).
// Ngày thuần được parse là nửa đêm UTC; format theo múi giờ máy sẽ ra ngày hôm trước
// ở mọi nơi phía tây UTC, làm HTML lúc build và lúc hydrate lệch nhau.
const dateFormatter = new Intl.DateTimeFormat('vi-VN', { dateStyle: 'medium', timeZone: 'UTC' });
```

- Giá trị chỉ có ở client (theme từ localStorage, kích thước màn hình) → render giá trị mặc định ở lần đầu, cập nhật sau khi mount; hoặc dùng cookie để server biết trước.
- Tránh `suppressHydrationWarning` trừ chỗ thật sự không tránh được (ví dụ timestamp cụ thể), và ghi comment lý do.
- Cây component ở entry server và entry client phải **giống nhau** (cùng provider, cùng `StrictMode`, cùng router).
- Xem thêm về ngày giờ: [core/datetime-money.md](../../core/datetime-money.md).

# react: Chia nhỏ & dùng chung component

Bổ sung cho [coding-style.md](coding-style.md). Nguyên tắc chung ở [core/code-organization.md](../../core/code-organization.md).

## 1. Ba loại component

| Loại | Trách nhiệm | Được làm | Không được làm |
|---|---|---|---|
| **Page / Container** | Ghép các phần, lấy params, gọi hook dữ liệu | Gọi `useXxx()`, truyền dữ liệu xuống | Chứa JSX chi tiết dài, style chi tiết |
| **Feature component** | UI của một nghiệp vụ cụ thể | Dùng type nghiệp vụ (`Order`), gọi hook của feature | Bị import từ feature khác |
| **Shared / UI component** | UI tổng quát, tái sử dụng | Nhận dữ liệu qua props, phát sự kiện qua `onX` | Gọi API, biết về nghiệp vụ, đọc store toàn cục |

Ưu tiên component **"presentational"**: nhận props → render → gọi callback. Logic và dữ liệu đặt ở hook hoặc ở component cha.

## 2. Quy trình chia nhỏ một component lớn

1. **Tách hook dữ liệu**: mọi `useQuery`/`useMutation` → `features/x/api/`.
2. **Tách hook logic**: các `useState` + handler liên quan → `useXxx()` trong `features/x/hooks/`.
3. **Tách khối UI**: mỗi vùng có tiêu đề/ý nghĩa riêng → 1 component con.
4. **Tách item của list**: nội dung trong `.map()` → `XxxItem` / `XxxRow`.
5. **Tách hằng số & hàm format**: ra `constants.ts`, `utils/`.
6. Component gốc còn lại chỉ **ghép** các phần (thường ≤ 60 dòng).

```tsx
// ✅ sau khi tách
export function OrderPage() {
  const { filters, setFilter, resetFilters } = useOrderFilters();
  const { data, isLoading, error } = useOrders(filters);
  const cancelDialog = useDisclosure();

  if (error) return <ErrorState error={error} />;

  return (
    <>
      <PageHeader title="Đơn hàng" />
      <OrderFilters value={filters} onChange={setFilter} onReset={resetFilters} />
      <OrderTable orders={data?.data ?? []} isLoading={isLoading} onCancel={cancelDialog.open} />
      <CancelOrderDialog isOpen={cancelDialog.isOpen} onClose={cancelDialog.close} />
    </>
  );
}
```

## 3. Khi nào đưa component ra dùng chung

Theo quy tắc "2 nơi" ở [core/code-organization.md](../../core/code-organization.md#3-dùng-chung-khi-nào-tách-ra-shared):

```
Dùng 1 nơi                        → để cạnh nơi dùng
Dùng ≥ 2 nơi trong cùng feature   → features/x/components/
Dùng ≥ 2 feature                  → src/components/  (bỏ hết nghiệp vụ ra)
Dùng ≥ 2 app (web, admin)         → packages/ui/
```

### Cách "nâng" một feature component thành shared

```tsx
// ❌ trong features/orders: dính nghiệp vụ, không dùng lại được
export function DeleteOrderDialog({ order }: { order: Order }) {
  const { mutate } = useDeleteOrder();
  return <Dialog title={`Xoá đơn ${order.code}?`} onConfirm={() => mutate(order.id)} />;
}

// ✅ src/components/confirm-dialog.tsx: tổng quát
type ConfirmDialogProps = {
  isOpen: boolean;
  title: string;
  description?: string;
  confirmLabel?: string;
  variant?: 'default' | 'danger';
  isLoading?: boolean;
  onConfirm: () => void;
  onClose: () => void;
};
export function ConfirmDialog(props: ConfirmDialogProps) { ... }

// features/orders dùng lại:
<ConfirmDialog
  isOpen={isOpen}
  title={`Xoá đơn ${order.code}?`}
  variant="danger"
  isLoading={isPending}
  onConfirm={() => deleteOrder(order.id)}
  onClose={close}
/>
```

## 4. Thiết kế API cho component dùng chung

- **Composition trước, props sau**: dùng `children` hoặc slot (`header`, `footer`, `actions`) thay vì thêm hàng chục prop boolean.
  ```tsx
  // ❌ <Card showHeader headerTitle="..." showFooter footerButtons={[...]} />
  // ✅
  <Card>
    <Card.Header title="..." actions={<Button>Sửa</Button>} />
    <Card.Body>...</Card.Body>
  </Card>
  ```
- **Variant thay vì nhiều boolean**: `variant="primary" | "secondary" | "danger"`, `size="sm" | "md" | "lg"` (dùng `class-variance-authority` với Tailwind).
- **Kế thừa props HTML gốc** cho component bọc element:
  ```tsx
  type ButtonProps = React.ComponentProps<'button'> & { variant?: ButtonVariant; isLoading?: boolean };
  ```
- **Controlled + uncontrolled** cho input-like: hỗ trợ `value` + `onChange`, và `defaultValue`.
- Có **trạng thái** đầy đủ: `disabled`, `isLoading`, `error`, `empty`.
- **Accessibility mặc định**: role, aria, focus, điều khiển bằng bàn phím (dùng Radix / shadcn/ui làm nền).
- Không `margin` ngoài ở component dùng chung; khoảng cách do component cha quyết định.

## 5. Component dùng chung nên có sẵn

Dự án mới nên có sẵn các component này trước khi làm feature, để tránh mỗi người tự viết một kiểu:

| Nhóm | Component |
|---|---|
| Nhập liệu | `Button`, `Input`, `Textarea`, `Select`, `Checkbox`, `Switch`, `DatePicker`, `FormField` |
| Hiển thị | `Badge`, `Avatar`, `Card`, `Tooltip`, `Skeleton`, `Spinner` |
| Phản hồi | `Toast`, `Alert`, `ConfirmDialog`, `Dialog`, `Drawer` |
| Trạng thái | `EmptyState`, `ErrorState`, `LoadingState` |
| Dữ liệu | `DataTable` (sort, phân trang), `Pagination`, `SearchInput` |
| Bố cục | `PageHeader`, `MainLayout`, `Container`, `Stack` |

### Bảng "dùng component nào cho việc gì"

Có component dùng chung mà không ai biết khi nào dùng thì mọi người (và AI) vẫn tự viết lại. Bộ component dùng chung phải đi kèm một bảng hướng dẫn, đặt trong `CLAUDE.md` của dự án hoặc README của `src/components/`:

| Component | Dùng khi | Không dùng khi |
|---|---|---|
| `DataTable` | Danh sách bản ghi cần sort, phân trang | Bảng tra cứu tĩnh vài dòng → `Table` |
| `ConfirmDialog` | Xác nhận hành động (xoá, huỷ) | Form nhiều field → `Dialog` + form |
| `EmptyState` | Danh sách rỗng, kèm hành động tiếp theo | Lỗi tải dữ liệu → `ErrorState` |
| `Compare` | So sánh 2+ lựa chọn cạnh nhau (trước/sau, đúng/sai) | Dữ liệu dạng bảng nhiều cột → `Table` |

Quy tắc đi kèm:
- **Tìm trong bảng trước khi tự viết markup.** Nội dung không khớp component nào thì đó là dấu hiệu cần component mới, không phải viết tay một lần.
- Một dạng UI lặp ở **2 nơi** → thêm vào `src/components/`, export và **thêm một dòng vào bảng**.
- Cấm viết tay thứ đã có component (ví dụ cấm thẻ `<table>` thô khi đã có `Table`). Ghi rõ điều cấm này trong bảng.

### Storybook (tuỳ chọn)

Chỉ khi dự án có design system hoặc nhiều component dùng chung (khoảng ≥ 20):

- Story đặt **cạnh** component: `button.tsx`, `button.stories.tsx`, `button.test.tsx`.
- Mỗi component dùng chung có story cho các trạng thái chính: mặc định, disabled, loading, lỗi, nội dung dài.
- Chạy story như smoke test trong CI (Storybook test-runner hoặc addon Vitest của Storybook): story nào render lỗi thì CI đỏ.
- Có thể dùng thêm Storybook MCP để AI tra component có sẵn ([ai/mcp.md](../../ai/mcp.md)).

## 6. Checklist

- [ ] Component ≤ 150 dòng (tối đa 250)
- [ ] Một component export chính mỗi file
- [ ] Không có khối JSX trong `.map()` dài > ~10 dòng
- [ ] Logic dữ liệu và state phức tạp đã tách ra hook
- [ ] UI lặp ở nơi thứ 2 đã tách thành component
- [ ] Component trong `src/components/` không import từ `features/`, không gọi API
- [ ] Không có màu, khoảng cách, text, route hardcode (dùng token, i18n, `ROUTES`)

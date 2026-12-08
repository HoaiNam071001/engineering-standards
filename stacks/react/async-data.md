# react: Async, race condition & mutation

Lỗi async là nhóm bug phổ biến nhất ở frontend: dữ liệu cũ ghi đè dữ liệu mới, gửi form 2 lần, UI không khớp server.
Phần lớn được xử lý sẵn nếu dùng **TanStack Query** đúng cách ([architecture/frontend.md](../../architecture/frontend.md#gọi-api)).

## 1. Race condition: response về muộn ghi đè response mới

```tsx
// ❌ gõ "ab" rồi "abc": nếu response "ab" về sau, kết quả hiển thị sai
useEffect(() => {
  fetch(`/api/search?q=${q}`).then((r) => r.json()).then(setResults);
}, [q]);
```

| Cách | Khi nào |
|---|---|
| ✅ **TanStack Query** với `queryKey` chứa tham số | Mặc định. Query tự gắn kết quả với đúng key, tự huỷ qua `signal` |
| ✅ `AbortController` | Khi buộc phải tự fetch (thư viện ngoài, effect) |

```ts
// TanStack Query: truyền signal để request cũ bị huỷ
export const useSearch = (q: string) =>
  useQuery({
    queryKey: ['search', q],
    queryFn: ({ signal }) => apiClient.get('/search', { params: { q }, signal }),
    enabled: q.length >= MIN_SEARCH_LENGTH,
    placeholderData: keepPreviousData, // giữ kết quả cũ khi đang tải, tránh nháy UI
  });

// Tự fetch trong effect: phải abort ở cleanup
useEffect(() => {
  const controller = new AbortController();
  load(q, controller.signal).then(setResults).catch(ignoreAbortError);
  return () => controller.abort();
}, [q]);
```

## 2. Debounce / throttle

| Tình huống | Kỹ thuật | Thời gian gợi ý |
|---|---|---|
| Ô tìm kiếm, autocomplete | **Debounce** giá trị trước khi đưa vào query key | 300 ms |
| Lưu nháp tự động | Debounce | 1000 ms |
| Scroll, resize, mousemove | **Throttle** hoặc `requestAnimationFrame` | 100 ms |

```ts
const [keyword, setKeyword] = useState('');
const debouncedKeyword = useDebouncedValue(keyword, SEARCH_DEBOUNCE_MS);
const { data } = useSearch(debouncedKeyword);
```

Thời gian debounce là **constant** (`SEARCH_DEBOUNCE_MS`), không hardcode.

> `useDeferredValue` **không thay được** debounce cho request mạng: nó chỉ hoãn việc render lại, mỗi ký tự vẫn tạo một query key mới và một request. Dùng `useDeferredValue` cho việc lọc/vẽ lại nặng **ở client**; dùng debounce khi giá trị đi vào request.

### Timer: không dùng để "chờ state"

- ❌ `setTimeout(() => doSomething(), 100)` để "đợi state cập nhật xong" hay "đợi DOM render": đây là che lỗi bằng may rủi, chạy chậm trên máy yếu sẽ hỏng. Đọc giá trị mới trực tiếp, dùng `useEffect` theo dependency, hoặc `flushSync` trong trường hợp hiếm cần DOM ngay.
- Timer có chủ đích (polling, delay hiện thông báo, đếm ngược) → dùng **hook có tên** trong `src/hooks/` (`useInterval`, `useTimeout`, `useDebouncedValue`) có dọn dẹp khi unmount, không gọi `setTimeout`/`setInterval` trần trong component.
- Polling dữ liệu server → `refetchInterval` của TanStack Query thay vì tự viết interval.

## 3. Chống gửi 2 lần (double submit)

- Disable nút submit khi `isPending` và hiển thị trạng thái đang xử lý.
- Thao tác quan trọng (thanh toán, tạo đơn) gửi kèm `Idempotency-Key` ([api-design.md](../../architecture/api-design.md#các-quy-tắc-khác)) để server bỏ qua request trùng.

```tsx
const { mutate, isPending } = usePlaceOrder();
<Button type="submit" disabled={isPending} isLoading={isPending}>Đặt hàng</Button>
```

## 4. Mutation: cập nhật UI sau khi ghi

| Chiến lược | Khi nào | Cách làm |
|---|---|---|
| **Invalidate** *(mặc định)* | Đa số trường hợp | `onSuccess: () => queryClient.invalidateQueries({ queryKey: ordersQueryKeys.all })` |
| **Cập nhật cache trực tiếp** | Server trả về object mới đầy đủ | `queryClient.setQueryData(key, updated)` |
| **Optimistic update** | Thao tác nhanh, khả năng lỗi thấp (like, đánh dấu đã đọc, kéo thả) | Cập nhật trước, **rollback khi lỗi** |

```ts
useMutation({
  mutationFn: toggleFavorite,
  onMutate: async (productId) => {
    await queryClient.cancelQueries({ queryKey: favoritesKey });          // 1. huỷ fetch đang chạy
    const previous = queryClient.getQueryData<string[]>(favoritesKey);   // 2. lưu bản cũ
    queryClient.setQueryData<string[]>(favoritesKey, (old = []) => toggle(old, productId)); // 3. cập nhật
    return { previous };
  },
  onError: (_err, _id, context) => {
    queryClient.setQueryData(favoritesKey, context?.previous);           // 4. rollback
    toast.error(t('common.errors.actionFailed'));
  },
  onSettled: () => queryClient.invalidateQueries({ queryKey: favoritesKey }), // 5. đồng bộ lại
});
```

❌ Không dùng optimistic update cho: thanh toán, thao tác không thể hoàn tác, thao tác server có thể từ chối vì quy tắc nghiệp vụ.

## 5. Query key

- Mỗi feature có một **query key factory** ([frontend.md](../../architecture/frontend.md#gọi-api)); không viết tay mảng key rải rác.
- Key chứa **mọi tham số** ảnh hưởng kết quả (filter, page, userId).
- Invalidate theo tiền tố (`ordersQueryKeys.all`) để làm mới mọi danh sách liên quan.

## 6. Các lỗi hay gặp khác

| Lỗi | Cách tránh |
|---|---|
| `setState` sau khi component unmount (dùng async tự viết) | Abort trong cleanup; dùng TanStack Query |
| Chạy `await` tuần tự cho request độc lập | `Promise.all` / nhiều `useQuery` song song / `useQueries` |
| Waterfall: con chỉ fetch sau khi cha fetch xong | Prefetch ở route loader / Server Component; đưa query lên cha |
| Polling không dừng khi tab ẩn | `refetchInterval` + `refetchIntervalInBackground: false` (mặc định) |
| Stale closure trong `setInterval`/callback | Dùng functional update `setX((prev) => ...)` hoặc ref |
| Timer, listener không dọn | Luôn return cleanup trong effect |
